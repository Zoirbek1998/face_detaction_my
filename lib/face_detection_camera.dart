import 'package:camera/camera.dart';
import 'package:face_detaction_my/validations/face_validation_pipeline.dart';
import 'package:flutter/material.dart';
import 'controller/FaceVerificationService.dart';
import 'controller/face_detection_controller.dart';
import 'validations/eye_blink_validator.dart';
import 'validations/glasses_validator.dart';
import 'validations/head_angle_validator.dart';
import 'validations/mask_validator.dart';
import 'validations/smile_validator.dart';

class FaceDetectionCamera extends StatefulWidget {
  const FaceDetectionCamera({super.key});

  @override
  State<FaceDetectionCamera> createState() => _FaceDetectionCameraState();
}

class _FaceDetectionCameraState extends State<FaceDetectionCamera> {
  final TextEditingController _tokenController = TextEditingController();

  late final FaceDetectionController _controller = FaceDetectionController(
    pipeline: FaceValidationPipeline(
      validators: [
        HeadAngleValidator(threshold: 8.0),
        SmileValidator(threshold: 0.3),
        EyeBlinkValidator(threshold: 0.4),
        MaskValidator(),
        GlassesValidator(threshold: 0.3),
      ],
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.initialize();
    _listenResult();
  }

  void _listenResult() {
    _controller.result.then((path) async {
      if (!mounted) return;

      final token = _tokenController.text.trim();

      if (token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Iltimos, tokenni kiriting'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
        _controller.restart().then((_) => _listenResult());
        return;
      }

      try {
        final response = await FaceVerificationService().uploadFaceImage(
          filePath: path,
          token: token,
        );

        if (!mounted) return;

        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Yuz muvaffaqiyatli tasdiqlandi ✓'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          final data = response.data;
          final message = (data is Map ? data['message'] : null)
              ?? 'Xatolik yuz berdi';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message.toString()),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ulanish xatosi: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      _controller.restart().then((_) => _listenResult());

    });
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double circleSize = size.width * 0.9;

    return Scaffold(
      backgroundColor: Colors.white,
      // Klaviatura ochilganda resize bo'lmasin
      resizeToAvoidBottomInset: false,
      body: ValueListenableBuilder<bool>(
        valueListenable: _controller.isReady,
        builder: (_, isReady, __) {
          if (!isReady) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          return Stack(
            children: [
              // ─── KAMERA: doira ichida ───
              Center(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _controller.isFaceValid,
                  builder: (_, isValid, __) {
                    return Container(
                      width: circleSize,
                      height: circleSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isValid ? Colors.green : Colors.orange,
                          width: 3,
                        ),
                      ),
                      child: ClipOval(
                        child: OverflowBox(
                          alignment: Alignment.center,
                          maxWidth: double.infinity,
                          maxHeight: double.infinity,
                          child: SizedBox(
                            width: circleSize,
                            height: circleSize *
                                _controller.cameraController.value.aspectRatio,
                            child: CameraPreview(_controller.cameraController),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ─── HEADER ───
              Positioned(
                top: 60,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.purple,
                                size: 30,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: _controller.isVerified,
                            builder: (_, verified, __) => Text(
                              verified ? "Tasdiqlandi ✓" : "Face Circle",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // ─── OGOHLANTIRISH MATNI ───
                    ValueListenableBuilder<String?>(
                      valueListenable: _controller.warning,
                      builder: (_, text, __) => Text(
                        text ?? "",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: text != null ? Colors.red : Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ─── LOADING ───
                    ValueListenableBuilder<bool>(
                      valueListenable: _controller.isVerified,
                      builder: (_, verified, __) {
                        if (!verified) return const SizedBox.shrink();
                        return const CircularProgressIndicator.adaptive();
                      },
                    ),
                  ],
                ),
              ),

              // ─── TOKEN INPUT (pastda) ───
              Positioned(
                bottom: 40,
                left: 24,
                right: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _tokenController,
                    decoration: const InputDecoration(
                      hintText: 'Bearer token kiriting...',
                      prefixIcon: Icon(Icons.key, color: Colors.purple),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    style: const TextStyle(fontSize: 13),
                    maxLines: 1,
                    // Token ko'rinmasin
                    obscureText: true,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
