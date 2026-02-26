


import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../validations/face_center_validator.dart';
import '../validations/face_validation_pipeline.dart';
import '../validations/face_size_validator.dart';


class FaceDetectionController {
  final FaceValidationPipeline pipeline;
  final FaceSizeValidator faceSizeValidator;

  late CameraController cameraController;
  Timer? _validationTimer;
  bool _isDetecting = false;

  final ValueNotifier<bool>    isReady     = ValueNotifier(false);
  final ValueNotifier<bool>    isFaceValid = ValueNotifier(false);
  final ValueNotifier<bool>    isVerified  = ValueNotifier(false);
  final ValueNotifier<String?> warning     = ValueNotifier(null);

  Completer<String> _resultCompleter = Completer<String>();
  Future<String> get result => _resultCompleter.future;

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableContours: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  FaceDetectionController({
    required this.pipeline,
    FaceSizeValidator? faceSizeValidator,
  }) : faceSizeValidator = faceSizeValidator ?? FaceSizeValidator(
    imageWidth: 480,
    imageHeight: 640,
    minFaceRatio: 0.35,
  );

  Future<void> initialize() async {

    final cameras = await availableCameras();
    final front = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
    );

    cameraController = CameraController(
      front,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );

    await cameraController.initialize();
    isReady.value = true;
    _startStream();
  }

  void _startStream() {
    cameraController.startImageStream((image) {
      if (!_isDetecting) {
        _isDetecting = true;
        _processImage(image).then((_) => _isDetecting = false);
      }
    });
  }

  Future<void> _processImage(CameraImage image) async {
    try {
      final rotation = Platform.isIOS
          ? (InputImageRotationValue.fromRawValue(
          cameraController.description.sensorOrientation) ??
          InputImageRotation.rotation0deg)
          : InputImageRotation.rotation270deg;

      final format = Platform.isIOS
          ? (InputImageFormatValue.fromRawValue(image.format.raw) ??
          InputImageFormat.bgra8888)
          : InputImageFormat.nv21;

      final allBytes = WriteBuffer();
      for (final plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }

      final metadata = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      );

      final inputImage = InputImage.fromBytes(
        bytes: allBytes.done().buffer.asUint8List(),
        metadata: metadata,
      );

      final faces = await _faceDetector.processImage(inputImage);

      // Android da kamera image 270° aylantirilgan holda keladi.
      // image.width / image.height — bu RAW (aylantirilmagan) o'lchamlar.
      // MLKit esa face.boundingBox ni AYLANTIRILGAN koordinatalarda qaytaradi,
      // ya'ni MLKit uchun:
      //   effectiveW = image.height (RAW balandlik → aylantirilgandan keyin kenglik)
      //   effectiveH = image.width  (RAW kenglik   → aylantirilgandan keyin balandlik)
      // iOS da aylantirilmaydi — to'g'ridan ishlatiladi.
      final double effectiveW = Platform.isAndroid
          ? image.height.toDouble()
          : image.width.toDouble();
      final double effectiveH = Platform.isAndroid
          ? image.width.toDouble()
          : image.height.toDouble();

      await _handleFaces(
        faces,
        image,
        imageWidth:  effectiveW,
        imageHeight: effectiveH,
      );
    } catch (e) {
      debugPrint('>>> FaceDetectionController xato: $e');
    }
  }

  Future<void> _handleFaces(
      List<Face> faces,
      CameraImage rawImage, {
        required double imageWidth,
        required double imageHeight,
      }) async {
    if (faces.isEmpty) {
      _reset(warningMsg: "Yuzingizni ko'rsating");
      return;
    }

    final face = faces.first;

    // ── 1. Yuz o'lchami ──
    final sizeCheck = FaceSizeValidator(
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      minFaceRatio: faceSizeValidator.minFaceRatio,
    ).validate(face);

    if (!sizeCheck.isValid) {
      _reset(warningMsg: sizeCheck.warningMessage);
      return;
    }

    // ── 2. Yuz markazi ──
    final centerCheck = FaceCenterValidator(
      imageWidth: imageWidth,
      imageHeight: imageHeight,
    ).validate(face);

    if (!centerCheck.isValid) {
      _reset(warningMsg: centerCheck.warningMessage);
      return;
    }



    // ── 4. Pipeline (HeadAngle, Smile, EyeBlink, Mask, Glasses) ──
    final result = pipeline.run(face);
    if (!result.isValid) {
      _reset(warningMsg: result.warningMessage);
      return;
    }

    // Barcha validatorlar o'tdi
    warning.value = null;
    isFaceValid.value = true;

    _validationTimer ??= Timer(const Duration(seconds: 2), _capturePhoto);
  }

  Future<void> _capturePhoto() async {
    await cameraController.stopImageStream();

    isVerified.value = true;
    await Future.delayed(const Duration(milliseconds: 500));

    if (Platform.isIOS) await cameraController.pausePreview();
    final photo = await cameraController.takePicture();
    if (Platform.isIOS) await cameraController.resumePreview();

    _resultCompleter.complete(photo.path);
  }

  Future<void> restart() async {
    _validationTimer?.cancel();
    _validationTimer = null;
    _isDetecting = false;

    _resultCompleter = Completer<String>();
    isVerified.value = false;
    isFaceValid.value = false;
    warning.value = null;


    await cameraController.startImageStream((image) {
      if (!_isDetecting) {
        _isDetecting = true;
        _processImage(image).then((_) => _isDetecting = false);
      }
    });
  }

  void _reset({String? warningMsg}) {
    isFaceValid.value = false;
    _validationTimer?.cancel();
    _validationTimer = null;
    warning.value = warningMsg;
  }

  void dispose() {
    _validationTimer?.cancel();
    cameraController.stopImageStream();
    cameraController.dispose();
    _faceDetector.close();
    isReady.dispose();
    isFaceValid.dispose();
    isVerified.dispose();
    warning.dispose();
  }
}
