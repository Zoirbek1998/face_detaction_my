import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Ko'z yumishni tekshiradi
// eyeOpenProbability threshold dan past = ko'z yumiq
// ikki ko'zdan biri yumiq bo'lsa ham rad etiladi
class EyeBlinkValidator extends FaceValidator {
  final double threshold;

  EyeBlinkValidator({this.threshold = 0.4});

  @override
  FaceValidationResult validate(Face face) {
    final leftEye  = face.leftEyeOpenProbability  ?? 1.0;
    final rightEye = face.rightEyeOpenProbability ?? 1.0;

    if (leftEye < threshold || rightEye < threshold) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Ko'zingizni ochiq ushlab turing",
      );
    }

    return FaceValidationResult.valid;
  }
}