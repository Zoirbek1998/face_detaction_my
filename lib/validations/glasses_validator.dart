import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'face_validation_result.dart';
import 'face_validator.dart';

// Qora (quyosh) ko'zoynak kiyganligini tekshiradi
// MLKit ko'zoynak turini to'g'ridan-to'g'ri aniqlamaydi,
// lekin qora ko'zoynak kiyilganda ko'z ochiqlik ehtimoli
// juda past bo'ladi (shisha qora bo'lgani uchun).
// Oddiy ko'zoynak bu qiymatga ta'sir qilmaydi.
//
// eyeOpenProbability qora ko'zoynakda odatda 0.1-0.2 ga tushadi,
// lekin ko'z yumishda ham shu qiymat chiqadi.
// Farqi: ko'z yumishda biri yoki ikkisi ham yumiladi,
//        qora ko'zoynakda IKKALASI ham bir vaqtda past bo'ladi
//        va bu holat uzoq davom etadi.
class GlassesValidator extends FaceValidator {
  // Ikki ko'z bir vaqtda shu qiymatdan past bo'lsa = qora ko'zoynak
  final double threshold;

  GlassesValidator({this.threshold = 0.3});

  @override
  FaceValidationResult validate(Face face) {
    final leftEye  = face.leftEyeOpenProbability  ?? 1.0;
    final rightEye = face.rightEyeOpenProbability ?? 1.0;

    // Ikkalasi ham past = qora ko'zoynak
    // Bittasi past = ko'z yumish (EyeBlinkValidator hal qiladi)
    final hasDarkGlasses = leftEye < threshold && rightEye < threshold;

    if (hasDarkGlasses) {
      return const FaceValidationResult(
        isValid: false,
        warningMessage: "Iltimos, qora ko'zoynagingizni yechib turing",
      );
    }

    return FaceValidationResult.valid;
  }
}