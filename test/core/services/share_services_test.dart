import 'package:accountee/core/services/share_services.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  test(
    'all channels use the same message and email encodes special characters',
    () async {
      Uri? email;
      String? smsBody;
      List<String>? numbers;
      ShareParams? shared;
      final service = ShareServices(
        SharePlus.instance,
        smsSupported: true,
        share: (params) async {
          shared = params;
          return const ShareResult('', ShareResultStatus.success);
        },
        launchEmail: (uri) async {
          email = uri;
          return true;
        },
        canComposeSms: () async => true,
        composeSms: (body, recipients) async {
          smsBody = body;
          numbers = recipients;
          return 'SMS Sent!';
        },
      );
      final message = service.prepareAccountDetails(
        platformName: 'GitHub & work',
        username: 'name+tag',
        email: 'login@example.com',
        notes: 'Line one & + ? # %\nLine two: caf\u00e9',
        password: '  p&+?#%  ',
      );
      expect(
        await service.composeEmail(
          recipient: ' holder+tag@example.com ',
          message: message,
        ),
        ComposerResult.opened,
      );
      expect(
        await service.composeSms(
          recipient: '+63 (917) 123-4567',
          message: message,
        ),
        ComposerResult.opened,
      );
      await service.shareMessage(message);
      expect(email!.scheme, 'mailto');
      expect(email!.path, 'holder+tag@example.com');
      expect(email!.queryParameters['subject'], message.subject);
      expect(email!.queryParameters['body'], message.body);
      expect(email!.query, contains('%20'));
      expect(smsBody, message.body);
      expect(numbers, ['+639171234567']);
      expect(shared!.text, message.body);
      expect(shared!.subject, message.subject);
      expect(message.body, endsWith('Password:   p&+?#%  '));
    },
  );

  test(
    'optional fields are omitted and the original share API remains usable',
    () async {
      ShareParams? params;
      final service = ShareServices(
        SharePlus.instance,
        share: (value) async {
          params = value;
          return const ShareResult('', ShareResultStatus.dismissed);
        },
      );
      final result = await service.shareAccountDetails(
        platformName: 'GitHub',
        email: ' ',
        username: '',
        notes: '  ',
      );
      expect(result.status, ShareResultStatus.dismissed);
      expect(params!.text, 'Platform: GitHub');
      expect(params!.text, isNot(contains('Password:')));
      expect(params!.text, isNot(contains('Recovery')));
    },
  );

  test('invalid recipients never launch applications', () async {
    var launches = 0;
    final service = ShareServices(
      SharePlus.instance,
      smsSupported: true,
      launchEmail: (_) async {
        launches++;
        return true;
      },
      canComposeSms: () async {
        launches++;
        return true;
      },
    );
    const message = AccountShareMessage(subject: 'Subject', body: 'Body');
    for (final address in ['', 'bad-email', 'a@example.com,b@example.com']) {
      await expectLater(
        service.composeEmail(recipient: address, message: message),
        throwsArgumentError,
      );
    }
    for (final number in ['', 'abc', '1234', '1234567;9876543']) {
      await expectLater(
        service.composeSms(recipient: number, message: message),
        throwsArgumentError,
      );
    }
    expect(launches, 0);
  });

  test(
    'SMS cancellation, failure and unsupported devices have distinct results',
    () async {
      const message = AccountShareMessage(subject: 'Subject', body: 'Body');
      for (final entry in {
        'cancelled': ComposerResult.cancelled,
        'failed': ComposerResult.failed,
        'sent': ComposerResult.opened,
      }.entries) {
        final service = ShareServices(
          SharePlus.instance,
          smsSupported: true,
          canComposeSms: () async => true,
          composeSms: (_, _) async => entry.key,
        );
        expect(
          await service.composeSms(recipient: '09171234567', message: message),
          entry.value,
        );
      }
      var nativeCalls = 0;
      final unsupported = ShareServices(
        SharePlus.instance,
        smsSupported: false,
        canComposeSms: () async {
          nativeCalls++;
          return true;
        },
      );
      expect(
        await unsupported.composeSms(
          recipient: '09171234567',
          message: message,
        ),
        ComposerResult.unavailable,
      );
      expect(nativeCalls, 0);
      final unavailable = ShareServices(
        SharePlus.instance,
        smsSupported: true,
        canComposeSms: () async => false,
      );
      expect(
        await unavailable.composeSms(
          recipient: '09171234567',
          message: message,
        ),
        ComposerResult.unavailable,
      );
      final missing = ShareServices(
        SharePlus.instance,
        smsSupported: true,
        canComposeSms: () async => throw MissingPluginException(),
      );
      expect(
        await missing.composeSms(recipient: '09171234567', message: message),
        ComposerResult.unavailable,
      );
    },
  );

  test('missing email app reports unavailable', () async {
    final service = ShareServices(
      SharePlus.instance,
      launchEmail: (_) async => false,
    );
    expect(
      await service.composeEmail(
        recipient: 'a@example.com',
        message: const AccountShareMessage(subject: 'Subject', body: 'Body'),
      ),
      ComposerResult.unavailable,
    );
  });
}
