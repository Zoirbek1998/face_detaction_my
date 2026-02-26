import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';
import 'face_validator.dart';

// Barcha validatorlarni ketma-ket ishga tushiradi
// Yangi shart qo'shmoqchi bo'lsang — faqat validators listga qo'shasan
// Birinchi muvaffaqiyatsiz validator o'z xabarini qaytaradi
class FaceValidationPipeline {
  final List<FaceValidator> validators;

  const FaceValidationPipeline({required this.validators});

  FaceValidationResult run(Face face) {
    for (final validator in validators) {
      final result = validator.validate(face);
      if (!result.isValid) return result;
    }
    return FaceValidationResult.valid;
  }
}