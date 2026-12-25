import 'package:accountee/core/utils/validators.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sms/flutter_sms.dart' as sms;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// A prepared message shared by email, SMS, and the system share sheet.
class AccountShareMessage {
  const AccountShareMessage({required this.subject, required this.body});
  final String subject;
  final String body;
}

enum ComposerResult { opened, cancelled, unavailable, failed }

class ShareServices {
  ShareServices(
    this.shareService, {
    Future<ShareResult> Function(ShareParams)? share,
    Future<bool> Function(Uri)? launchEmail,
    Future<bool> Function()? canComposeSms,
    Future<String> Function(String, List<String>)? composeSms,
    bool? smsSupported,
  }) : _share = share ?? shareService.share,
       _launchEmail = launchEmail ?? _openEmail,
       _canComposeSms = canComposeSms ?? sms.canSendSMS,
       _composeSms = composeSms ?? _openSms,
       supportsSms =
           smsSupported ??
           (!kIsWeb &&
               (defaultTargetPlatform == TargetPlatform.android ||
                   defaultTargetPlatform == TargetPlatform.iOS));

  final SharePlus shareService;
  final Future<ShareResult> Function(ShareParams) _share;
  final Future<bool> Function(Uri) _launchEmail;
  final Future<bool> Function() _canComposeSms;
  final Future<String> Function(String, List<String>) _composeSms;
  final bool supportsSms;

  static Future<bool> _openEmail(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  static Future<String> _openSms(String body, List<String> recipients) =>
      sms.sendSMS(message: body, recipients: recipients);

  AccountShareMessage prepareAccountDetails({
    required String platformName,
    required String email,
    required String username,
    String? password,
    String? notes,
  }) => AccountShareMessage(
    subject: '${platformName.trim()} Account Details',
    body: [
      'Platform: ${platformName.trim()}',
      if (email.trim().isNotEmpty) 'Email: ${email.trim()}',
      if (username.trim().isNotEmpty) 'Username: ${username.trim()}',
      if (notes != null && notes.trim().isNotEmpty) 'Notes: $notes',
      if (password != null && password.isNotEmpty) 'Password: $password',
    ].join('\n'),
  );

  Future<ShareResult> shareAccountDetails({
    required String platformName,
    required String email,
    required String username,
    String? password,
    String? notes,
    Rect? sharePositionOrigin,
  }) => shareMessage(
    prepareAccountDetails(
      platformName: platformName,
      email: email,
      username: username,
      password: password,
      notes: notes,
    ),
    sharePositionOrigin: sharePositionOrigin,
  );

  Future<ShareResult> shareMessage(
    AccountShareMessage message, {
    Rect? sharePositionOrigin,
  }) => _share(
    ShareParams(
      subject: message.subject,
      text: message.body,
      sharePositionOrigin: sharePositionOrigin,
    ),
  );

  Future<ComposerResult> composeEmail({
    required String recipient,
    required AccountShareMessage message,
  }) async {
    final address = recipient.trim();
    if (Validators.required(address) != null ||
        Validators.email(address) != null) {
      throw ArgumentError('A valid recipient email is required.');
    }
    final query = {'subject': message.subject, 'body': message.body}.entries
        .map(
          (entry) =>
              '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}',
        )
        .join('&');
    final opened = await _launchEmail(
      Uri(scheme: 'mailto', path: address, query: query),
    );
    return opened ? ComposerResult.opened : ComposerResult.unavailable;
  }

  Future<ComposerResult> composeSms({
    required String recipient,
    required AccountShareMessage message,
  }) async {
    final number = recipient.trim().replaceAll(RegExp(r'[\s()-]'), '');
    if (Validators.required(number) != null ||
        Validators.phone(number) != null) {
      throw ArgumentError('A valid recipient phone number is required.');
    }
    if (!supportsSms) return ComposerResult.unavailable;
    try {
      if (!await _canComposeSms()) return ComposerResult.unavailable;
      final result = (await _composeSms(message.body, [number])).toLowerCase();
      if (result.contains('cancel')) return ComposerResult.cancelled;
      if (result.contains('fail')) return ComposerResult.failed;
      // Android reports a launch; even an iOS send result is not delivery proof.
      return ComposerResult.opened;
    } on MissingPluginException {
      return ComposerResult.unavailable;
    }
  }
}
