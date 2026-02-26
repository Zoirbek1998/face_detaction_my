import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Niqob (mask) kiyganligini tekshiradi
// MLKit niqobni to'g'ridan-to'g'ri aniqlay olmaydi,
// lekin niqob kiyilganda burun va og'iz contourlari
// aniqlanmaydi — shuning uchun contour yo'qligini tekshiramiz.
//
// MUHIM: FaceDetectorOptions da enableContours: true bo'lishi shart!
class MaskValidator extends FaceValidator {
  @override
  FaceValidationResult validate(Face face) {
    // Burun uchi va og'iz contourlari niqobda ko'rinmaydi
    final noseTip    = face.contours[FaceContourType.noseBridge];
    final upperLip   = face.contours[FaceContourType.upperLipTop];
    final lowerLip   = face.contours[FaceContourType.lowerLipBottom];

    final hasMask =
        (noseTip   == null || noseTip.points.isEmpty)   &&
            (upperLip  == null || upperLip.points.isEmpty)  &&
            (lowerLip  == null || lowerLip.points.isEmpty);

    if (hasMask) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Iltimos, niqobni yechib turing",
      );
    }

    return FaceValidationResult.valid;
  }
}