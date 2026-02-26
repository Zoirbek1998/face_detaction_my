import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Bosh burchagini tekshiradi:
// Y = chapga/o'ngga burish
// X = yuqoriga/pastga egilish
// Z = yon tomonga qiyalik
class HeadAngleValidator extends FaceValidator {
  final double threshold;

  HeadAngleValidator({this.threshold = 10.0});

  @override
  FaceValidationResult validate(Face face) {
    final angleY = face.headEulerAngleY ?? 0;
    final angleX = face.headEulerAngleX ?? 0;
    final angleZ = face.headEulerAngleZ ?? 0;

    final isValid =
        angleY.abs() < threshold &&
            angleX.abs() < threshold &&
            angleZ.abs() < threshold;

    if (!isValid) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Kameraga to'g'ri qarang",
      );
    }

    return FaceValidationResult.valid;
  }
}