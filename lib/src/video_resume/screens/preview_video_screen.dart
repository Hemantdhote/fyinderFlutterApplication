import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../core/global_widgets/custom_button.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/video_resume_controller.dart';

class PreviewVideoScreen extends StatefulWidget {
  const PreviewVideoScreen({super.key});

  @override
  State<PreviewVideoScreen> createState() => _PreviewVideoScreenState();
}

class _PreviewVideoScreenState extends State<PreviewVideoScreen> {
  final VideoResumeController controller = Get.find<VideoResumeController>();

  @override
  void initState() {
    super.initState();
    controller.initVideoPreview();
  }

  @override
  void dispose() {
    controller.disposeVideoPreview();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: Get.back,
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Looks good? Save your video resume or\nrecord again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    color: Colors.black,
                    child: Obx(() {
                      final VideoPlayerController? player =
                          controller.videoPlayerController;
                      if (!controller.isVideoReady.value ||
                          player == null ||
                          !player.value.isInitialized) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.accent,
                          ),
                        );
                      }

                      return GestureDetector(
                        onTap: controller.togglePlayPause,
                        child: Stack(
                          fit: StackFit.expand,
                          alignment: Alignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: player.value.size.width,
                                height: player.value.size.height,
                                child: VideoPlayer(player),
                              ),
                            ),
                            Center(
                              child: Container(
                                width: 58,
                                height: 58,
                                decoration: const BoxDecoration(
                                  color: AppColors.surface,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  controller.isVideoPlaying.value
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 32,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Retake',
                      isOutlined: true,
                      height: 50,
                      borderColor: AppColors.accent,
                      foregroundColor: AppColors.textPrimary,
                      icon: const Icon(
                        Icons.camera_alt_outlined,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: controller.retakeVideo,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: CustomButton(
                      text: 'Submit',
                      height: 50,
                      onPressed: controller.submitVideoResume,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
