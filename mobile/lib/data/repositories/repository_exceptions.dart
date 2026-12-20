/// Base exception for repository validation and integrity errors.
sealed class RepositoryException implements Exception {
  const RepositoryException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when caller-supplied input violates domain rules.
final class ValidationException extends RepositoryException {
  const ValidationException(super.message);
}

/// Thrown when a target record does not exist or has been soft-deleted.
final class EntityNotFoundException extends RepositoryException {
  const EntityNotFoundException(super.message);
}

/// Thrown when attempting to soft-delete a person or event that still has
/// active (non-deleted) entries.
final class ActiveEntriesExistException extends RepositoryException {
  const ActiveEntriesExistException(
    super.message, {
    required this.activeEntryCount,
  });

  final int activeEntryCount;
}
