import 'package:accountee/core/error/local_error_mapper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/common.dart';

void main() {
  test('maps SQLite codes without exposing SQL or parameters', () {
    final cases = <int, String>{
      SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE: 'already exists',
      SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY: 'already exists',
      SqlExtendedError.SQLITE_CONSTRAINT_FOREIGNKEY: 'related records',
      SqlExtendedError.SQLITE_CONSTRAINT_NOTNULL: 'invalid or incomplete',
      SqlExtendedError.SQLITE_CONSTRAINT_CHECK: 'invalid or incomplete',
      SqlExtendedError.SQLITE_CONSTRAINT_TRIGGER: 'conflicts',
      SqlError.SQLITE_BUSY: 'busy',
      SqlError.SQLITE_LOCKED: 'busy',
      SqlError.SQLITE_FULL: 'storage space',
      SqlError.SQLITE_READONLY: 'access permissions',
      SqlError.SQLITE_CANTOPEN: 'could not be accessed',
      SqlError.SQLITE_IOERR: 'could not be accessed',
      SqlError.SQLITE_CORRUPT: 'could not be read',
      SqlError.SQLITE_NOTADB: 'could not be read',
      SqlError.SQLITE_ERROR: 'Something went wrong',
    };

    for (final entry in cases.entries) {
      final cause = SqliteException(
        extendedResultCode: entry.key,
        message: 'private database detail',
        causingStatement: 'INSERT INTO accounts VALUES (?)',
        parametersToStatement: ['secret-password'],
      );
      final mapped = LocalErrorMapper.map(cause);
      expect(mapped.message, contains(entry.value));
      expect(mapped.cause, same(cause));
      expect(mapped.toString(), mapped.message);
      expect(mapped.toString(), isNot(contains('private database detail')));
      expect(mapped.toString(), isNot(contains('INSERT')));
      expect(mapped.toString(), isNot(contains('secret-password')));
    }
  });

  test('handles invalid values, unknown failures, and mapped exceptions', () {
    expect(
      LocalErrorMapper.map(const FormatException('private value')).message,
      contains('invalid or incomplete'),
    );
    final unknown = StateError('private implementation detail');
    final mapped = LocalErrorMapper.map(unknown);
    expect(mapped.message, contains('Something went wrong'));
    expect(mapped.cause, same(unknown));
    expect(LocalErrorMapper.map(mapped), same(mapped));
  });

  test('guard preserves the original stack trace and cause', () async {
    final cause = Exception('original failure');
    final stack = StackTrace.fromString('original database stack');

    try {
      await LocalErrorMapper.guard<void>(
        () => Future<void>.error(cause, stack),
      );
      fail('Expected a mapped failure.');
    } on LocalDataException catch (error, actualStack) {
      expect(error.cause, same(cause));
      expect(actualStack.toString(), stack.toString());
    }
  });
}
