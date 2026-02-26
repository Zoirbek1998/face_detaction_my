import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Jilmayishni tekshiradi
// smilingProbability threshold dan yuqori = jilmayapti
class SmileValidator extends FaceValidator {
  final double threshold;

  SmileValidator({this.threshold = 0.3});

  @override
  FaceValidationResult validate(Face face) {
    final smilingProb = face.smilingProbability ?? 0.0;

    if (smilingProb > threshold) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Iltimos, jilmaymasdan turing",
      );
    }

    return FaceValidationResult.valid;
  }
}