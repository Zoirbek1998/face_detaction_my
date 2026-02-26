import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Yuz o'lchamini ikki tomondan tekshiradi:
//
//   minFaceRatio — yuz kamera kengligining kamida X% ini egallashi kerak
//                  (uzoqroqdan kelgan kichik yuzni rad etadi)
//
//   maxFaceRatio — yuz kamera kengligining ko'pi bilan X% ini egallashi kerak
//                  (juda yaqin kelganda olingan yuzni rad etadi)
//
// Misol:
//   minFaceRatio = 0.35  →  yuz kenglikdan kamida 35% bo'lsin
//   maxFaceRatio = 0.80  →  yuz kenglikdan ko'pi bilan 80% bo'lsin
class FaceSizeValidator extends FaceValidator {
  final double minFaceRatio;
  final double maxFaceRatio;
  final double imageWidth;
  final double imageHeight;

  FaceSizeValidator({
    this.minFaceRatio = 0.35,
    this.maxFaceRatio = 0.70,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  FaceValidationResult validate(Face face) {
    final faceWidth  = face.boundingBox.width;
    final faceHeight = face.boundingBox.height;

    final widthRatio  = faceWidth  / imageWidth;
    final heightRatio = faceHeight / imageHeight;

    // Juda uzoq — kichik
    if (widthRatio < minFaceRatio || heightRatio < minFaceRatio) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Kameraga yaqinroq keling",
      );
    }

    // Juda yaqin — katta
    if (widthRatio > maxFaceRatio || heightRatio > maxFaceRatio) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Kameradan uzoqroq turing",
      );
    }

    return FaceValidationResult.valid;
  }
}