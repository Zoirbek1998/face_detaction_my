// Har bir validatsiya natijasini ifodalaydi
class FaceValidationResult {
  final bool isValid;
  final String? warningMessage;

  const FaceValidationResult({
    required this.isValid,
    this.warningMessage,
  });

  static const valid = FaceValidationResult(isValid: true);
}