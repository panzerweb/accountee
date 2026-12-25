import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart';

/// A safe message for presentation, with the original failure for diagnostics.
class LocalDataException implements Exception {
  final String message;
  final Object? cause;

  const LocalDataException(this.message, {this.cause});

  @override
  String toString() => message;
}

class LocalErrorMapper {
  const LocalErrorMapper._();

  static LocalDataException map(Object error) {
    if (error is LocalDataException) return error;

    var message =
        'Something went wrong while accessing local data. Please try again.';

    if (error is InvalidDataException || error is FormatException) {
      message =
          'Some data is invalid or incomplete. Please check your entries.';
    } else if (error is SqliteException) {
      // Classify by codes, never by SQL or bound parameters in the exception.
      message = switch (error.extendedResultCode) {
        SqlExtendedError.SQLITE_CONSTRAINT_UNIQUE ||
        SqlExtendedError.SQLITE_CONSTRAINT_PRIMARYKEY =>
          'A record with these details already exists.',
        SqlExtendedError.SQLITE_CONSTRAINT_FOREIGNKEY =>
          'This change conflicts with related records. Check the selected platform and owner, and remove linked accounts before deleting them.',
        SqlExtendedError.SQLITE_CONSTRAINT_NOTNULL ||
        SqlExtendedError.SQLITE_CONSTRAINT_CHECK =>
          'Some data is invalid or incomplete. Please check your entries.',
        _ => switch (error.resultCode) {
          SqlError.SQLITE_CONSTRAINT =>
            'This change conflicts with existing or related records.',
          SqlError.SQLITE_BUSY || SqlError.SQLITE_LOCKED =>
            'The local database is busy. Please try again.',
          SqlError.SQLITE_FULL =>
            'There is not enough storage space to save your changes.',
          SqlError.SQLITE_READONLY ||
          SqlError.SQLITE_PERM ||
          SqlError.SQLITE_AUTH =>
            'The local database cannot be modified. Please check access permissions.',
          SqlError.SQLITE_CANTOPEN || SqlError.SQLITE_IOERR =>
            'The local database could not be accessed. Please try again.',
          SqlError.SQLITE_CORRUPT ||
          SqlError.SQLITE_NOTADB => 'The local database could not be read.',
          _ => message,
        },
      };
    }

    return LocalDataException(message, cause: error);
  }

  /// Maps failures at repository boundaries without losing their stack traces.
  static Future<T> guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(map(error), stackTrace);
    }
  }
}
