/// Base class for typed domain and persistence failures.
sealed class DomainException implements Exception {
  final String message;

  const DomainException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

final class InvalidDurationException extends DomainException {
  const InvalidDurationException(super.message);
}

final class InvalidRatioException extends DomainException {
  const InvalidRatioException(super.message);
}

final class InvalidMultiplierException extends DomainException {
  const InvalidMultiplierException(super.message);
}

final class InvalidHabitInputException extends DomainException {
  const InvalidHabitInputException(super.message);
}

final class HabitNotFoundException extends DomainException {
  const HabitNotFoundException(super.message);
}

final class TransactionNotFoundException extends DomainException {
  const TransactionNotFoundException(super.message);
}

final class TransactionAlreadyUndoneException extends DomainException {
  const TransactionAlreadyUndoneException(super.message);
}

final class ActiveTimerConflictException extends DomainException {
  const ActiveTimerConflictException(super.message);
}

final class NoActiveTimerException extends DomainException {
  const NoActiveTimerException(super.message);
}

final class InvalidBackupFormatException extends DomainException {
  const InvalidBackupFormatException(super.message);
}

final class UnsupportedBackupVersionException extends DomainException {
  final int foundVersion;
  final int maxSupportedVersion;

  const UnsupportedBackupVersionException({
    required this.foundVersion,
    required this.maxSupportedVersion,
  }) : super(
          'Backup schema version $foundVersion is unsupported '
          '(max supported: $maxSupportedVersion).',
        );
}

final class BackupIntegrityException extends DomainException {
  const BackupIntegrityException(super.message);
}
