
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Yuz markazda va to'liq ko'rinishda ekanligini tekshiradi.
//
// 2 ta shart:
//
// 1) MARKAZ — yuz markazi kamera markazidan ko'p og'ib ketmasin
//    maxOffsetRatio: 0.20 = 20% dan ko'p og'ish rad etiladi
//
// 2) TO'LIQ KO'RINISH — boundingBox ning barcha 4 tomoni
//    kamera chegarasi ichida bo'lishi kerak.
//    Agar yuz tepaga, pastga, chapga yoki o'ngga burilib
//    qisman tashqariga chiqsa — rad etiladi.
//    Bu holat: bosh tepaga burilganda peshona doiradan chiqib ketadi,
//    boundingBox.top < 0 bo'ladi — shu bilan aniqlanadi.
class FaceCenterValidator extends FaceValidator {
  final double imageWidth;
  final double imageHeight;
  final double maxOffsetRatio;

  // boundingBox chegaralarida qancha "margin" qo'shish (px)
  // 0 = aniq chegara, 20 = biroz bo'sh joy qoldirish
  final double edgeMargin;

  FaceCenterValidator({
    required this.imageWidth,
    required this.imageHeight,
    this.maxOffsetRatio = 0.30,
    this.edgeMargin = 100,
  });

  @override
  FaceValidationResult validate(Face face) {
    final box = face.boundingBox;

    // ── 1. To'liq ko'rinish tekshiruvi ──
    // BoundingBox ning biror tomoni kamera tashqarisiga chiqsa — rad
    final isCutOff =
        box.left   < edgeMargin ||
            box.top    < edgeMargin ||
            box.right  > imageWidth  - edgeMargin ||
            box.bottom > imageHeight - edgeMargin;

    if (isCutOff) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Yuzingizni to'liq ko'rsating",
      );
    }

    // ── 2. Markaz tekshiruvi ──
    final faceCenterX = box.left + box.width  / 2;
    final faceCenterY = box.top  + box.height / 2;

    final imageCenterX = imageWidth  / 2;
    final imageCenterY = imageHeight / 2;

    final offsetX = (faceCenterX - imageCenterX).abs() / imageWidth;
    final offsetY = (faceCenterY - imageCenterY).abs() / imageHeight;

    if (offsetX > maxOffsetRatio || offsetY > maxOffsetRatio) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Yuzingizni markazga olib keling",
      );
    }

    return FaceValidationResult.valid;
  }
}