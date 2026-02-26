import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_validation_result.dart';


// Barcha validator shu interfeys orqali ishlaydi
// Yangi shart qo'shmoqchi bo'lsang — faqat shu klassdan extend qilasan
abstract class FaceValidator {
  FaceValidationResult validate(Face face);
}