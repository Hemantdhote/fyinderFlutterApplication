import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../core/routes/app_routes.dart';

class VideoResumeController extends GetxController {
  CameraController? cameraController;
  VideoPlayerController? videoPlayerController;

  List<CameraDescription> _cameras = <CameraDescription>[];
  int _selectedCameraIndex = 0;
  Timer? _timer;

  final RxBool isCameraReady = false.obs;
  final RxBool isRecording = false.obs;
  final RxBool isMuted = false.obs;
  final RxInt recordedSeconds = 0.obs;
  final RxString cameraError = ''.obs;

  final Rxn<XFile> recordedVideo = Rxn<XFile>();
  final RxBool isVideoReady = false.obs;
  final RxBool isVideoPlaying = false.obs;

  String get formattedTime {
    final int minutes = recordedSeconds.value ~/ 60;
    final int seconds = recordedSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void skipVideoResume() {
    Get.offAllNamed(AppRoutes.home);
  }

  void goToRecordVideo() {
    Get.toNamed(AppRoutes.recordVideo);
  }

  Future<void> initCamera() async {
    isCameraReady.value = false;
    cameraError.value = '';
    recordedSeconds.value = 0;

    try {
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      if (_cameras.isEmpty) {
        cameraError.value = 'No camera found on this device.';
        return;
      }

      if (_selectedCameraIndex == 0) {
        final int frontIndex = _cameras.indexWhere(
          (cam) => cam.lensDirection == CameraLensDirection.front,
        );
        if (frontIndex != -1) {
          _selectedCameraIndex = frontIndex;
        }
      }

      await _startCameraAt(_selectedCameraIndex);
    } catch (_) {
      cameraError.value = 'Unable to open camera. Please check permissions.';
    }
  }

  Future<void> _startCameraAt(int index) async {
    await cameraController?.dispose();
    final CameraController newController = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: !isMuted.value,
    );
    cameraController = newController;
    await newController.initialize();
    isCameraReady.value = true;
  }

  Future<void> toggleMute() async {
    if (isRecording.value) {
      Get.snackbar(
        'Recording Active',
        'Stop recording before changing microphone settings.',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    isMuted.value = !isMuted.value;
    if (_cameras.isNotEmpty) {
      isCameraReady.value = false;
      await _startCameraAt(_selectedCameraIndex);
    }
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2) {
      return;
    }
    if (isRecording.value) {
      Get.snackbar(
        'Recording Active',
        'Stop recording before switching cameras.',
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    isCameraReady.value = false;
    await _startCameraAt(_selectedCameraIndex);
  }

  Future<void> toggleRecording() async {
    final CameraController? cam = cameraController;
    if (cam == null || !cam.value.isInitialized) {
      return;
    }

    if (isRecording.value) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      await cameraController?.startVideoRecording();
      isRecording.value = true;
      recordedSeconds.value = 0;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        recordedSeconds.value++;
      });
    } catch (_) {
      Get.snackbar(
        'Error',
        'Could not start video recording.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _stopRecording() async {
    try {
      _timer?.cancel();
      final XFile? file = await cameraController?.stopVideoRecording();
      isRecording.value = false;
      if (file == null) {
        return;
      }
      recordedVideo.value = file;
      Get.offNamed(AppRoutes.previewVideo);
    } catch (_) {
      isRecording.value = false;
      Get.snackbar(
        'Error',
        'Could not stop video recording.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> initVideoPreview() async {
    final XFile? file = recordedVideo.value;
    if (file == null) {
      return;
    }

    isVideoReady.value = false;
    isVideoPlaying.value = false;
    await videoPlayerController?.dispose();

    final VideoPlayerController player = kIsWeb
        ? VideoPlayerController.networkUrl(Uri.parse(file.path))
        : VideoPlayerController.file(File(file.path));

    videoPlayerController = player;
    await player.initialize();
    player.addListener(_onVideoTick);
    isVideoReady.value = true;
  }

  void _onVideoTick() {
    final VideoPlayerController? player = videoPlayerController;
    if (player == null || !player.value.isInitialized) {
      return;
    }
    final bool playing = player.value.isPlaying;
    if (isVideoPlaying.value != playing) {
      isVideoPlaying.value = playing;
    }
    if (player.value.position >= player.value.duration &&
        player.value.duration > Duration.zero) {
      isVideoPlaying.value = false;
    }
  }

  Future<void> togglePlayPause() async {
    final VideoPlayerController? player = videoPlayerController;
    if (player == null || !player.value.isInitialized) {
      return;
    }
    if (player.value.isPlaying) {
      await player.pause();
    } else {
      if (player.value.position >= player.value.duration) {
        await player.seekTo(Duration.zero);
      }
      await player.play();
    }
  }

  void retakeVideo() {
    disposeVideoPreview();
    recordedVideo.value = null;
    Get.offNamed(AppRoutes.recordVideo);
  }

  void submitVideoResume() {
    Get.snackbar(
      'Success',
      'Video resume submitted successfully.',
      snackPosition: SnackPosition.BOTTOM,
    );
    Get.offAllNamed(AppRoutes.home);
  }

  void disposeCamera() {
    _timer?.cancel();
    _timer = null;
    isRecording.value = false;
    isCameraReady.value = false;
    cameraController?.dispose();
    cameraController = null;
  }

  void disposeVideoPreview() {
    isVideoReady.value = false;
    isVideoPlaying.value = false;
    videoPlayerController?.removeListener(_onVideoTick);
    videoPlayerController?.dispose();
    videoPlayerController = null;
  }

  @override
  void onClose() {
    disposeCamera();
    disposeVideoPreview();
    super.onClose();
  }
}
