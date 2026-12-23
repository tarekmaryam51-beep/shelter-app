/// An error with a message that can be shown to the user as it is.
/// The repository throws it, and screens show [message] in a snack bar.
class ShelterException implements Exception {
  const ShelterException(this.message);

  final String message;

  @override
  String toString() => message;
}
