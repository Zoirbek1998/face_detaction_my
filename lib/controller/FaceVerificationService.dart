import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:dio/dio.dart';

class FaceVerificationService {
  final Dio _dio = Dio();

  // Yuz rasimini BE ga yuboradi
  // [filePath] — FaceDetectionController.result dan kelgan rasm yo'li
  // [token]    — Bearer token
  Future<Response> uploadFaceImage({
    required String filePath,
    required String token,
  }) async {
    final file = File(filePath);

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });

    final response = await _dio.post(
      'https://test.hmh.uz:4212/auth/v1/api/mobile/guest-to-tface-user',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
        validateStatus: (status) => true, // barcha statuslarni xato deb hisoblamaslik
      ),
    );

    // Server qaytargan xabarni ko'rish uchun
    debugPrint('>>> Status: ${response.statusCode}');
    debugPrint('>>> Response body: ${response.data}');

    return response;
  }
}