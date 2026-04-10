import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screen_recording/flutter_screen_recording.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../db_romance_fireworks/data.dart';
import '../../db_romance_fireworks/db_romance_fireworks_entity.dart';
import '../../utils/index.dart';

enum RealSceneTab { filter, sparkler, firework, color }

class RomanceFireworksRealSceneLogic extends GetxController {
  final selectedTab = RealSceneTab.firework.obs;
  final isRecording = false.obs;
  final resetSignal = 0.obs;
  final selectedFilterIndex = 0.obs;
  final selectedColorIndex = (-1).obs;
  final selectedStyleIndex = 0.obs;
  final selectedRocketIndex = 0.obs;
  final isFrontCamera = false.obs;
  final isCameraReady = false.obs;
  final isFlashOn = false.obs;
  final backgroundImagePath = ''.obs;
  final fireworkColor = Rxn<Color>();
  final recordingDuration = 0.obs;
  final hideUIForRecording = false.obs;
  CameraController? cameraController;
  AppSettings? _settings;
  List<CameraDescription> _cameras = [];
  bool _isSwitchingCamera = false;
  Timer? _recordingTimer;
  final captureKey = GlobalKey();
  static const List<String> filters = [
    'Normal',
    'Recall',
    'Noir',
    'Retro',
    'Chrome',
    'Fade',
    'Instant',
  ];
  static const List<Color> colorPalette = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.cyan,
    Colors.blue,
    Colors.purple,
    Color(0xFFFF4D94),
    Color(0xFFFFD700),
    Color(0xFF00F0FF),
    Color(0xFFC026D3),
    Colors.white,
  ];
  static const List<String> rocketImages = [
    'assets/firework/firework_1.png',
    'assets/firework/firework_2.png',
    'assets/firework/firework_3.png',
  ];
  List<double> getFilterColorMatrix() {
    return getFilterColorMatrixByIndex(selectedFilterIndex.value);
  }

  List<double> getFilterColorMatrixByIndex(int index) {
    switch (index) {
      case 0:
        return [
          1.0,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      case 1:
        return [
          0.75,
          0.0,
          0.0,
          0.0,
          -10.0,
          0.0,
          0.75,
          0.0,
          0.0,
          -10.0,
          0.0,
          0.0,
          0.85,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      case 2:
        return [
          0.33,
          0.59,
          0.11,
          0.0,
          0.0,
          0.33,
          0.59,
          0.11,
          0.0,
          0.0,
          0.33,
          0.59,
          0.11,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      case 3:
        return [
          1.15,
          0.0,
          0.0,
          0.0,
          15.0,
          0.0,
          1.05,
          0.0,
          0.0,
          10.0,
          0.0,
          0.0,
          0.90,
          0.0,
          -10.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      case 4:
        return [
          1.25,
          0.0,
          0.0,
          0.0,
          20.0,
          0.0,
          1.25,
          0.0,
          0.0,
          20.0,
          0.0,
          0.0,
          1.25,
          0.0,
          20.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      case 5:
        return [
          0.85,
          0.0,
          0.0,
          0.0,
          15.0,
          0.0,
          0.85,
          0.0,
          0.0,
          15.0,
          0.0,
          0.0,
          0.85,
          0.0,
          15.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      case 6:
        return [
          1.1,
          0.0,
          0.0,
          0.0,
          5.0,
          0.0,
          1.0,
          0.0,
          0.0,
          -5.0,
          0.0,
          0.0,
          0.85,
          0.0,
          -15.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
      default:
        return [
          1.0,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
          0.0,
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
        ];
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _initCamera();
  }

  @override
  void onClose() {
    _recordingTimer?.cancel();
    if (isFlashOn.value && cameraController != null) {
      cameraController!.setFlashMode(FlashMode.off);
    }
    cameraController?.dispose();
    super.onClose();
  }

  Future<void> _loadSettings() async {
    try {
      _settings = await RomanceFireworksDB.to.getSettings();
      final s = _settings!;
      isFrontCamera.value = s.cameraDirection == 'front';
      selectedFilterIndex.value = filters
          .indexOf(s.realSceneFilter)
          .clamp(0, filters.length - 1);
      final tabName = s.realSceneCategory;
      selectedTab.value = RealSceneTab.values.firstWhere(
        (t) => t.name == tabName,
        orElse: () => RealSceneTab.firework,
      );
    } catch (_) {}
  }

  Future<void> _saveSettings() async {
    try {
      if (_settings == null) return;
      _settings = _settings!.copyWith(
        cameraDirection: isFrontCamera.value ? 'front' : 'back',
        realSceneFilter: filters[selectedFilterIndex.value],
        realSceneCategory: selectedTab.value.name,
      );
      await RomanceFireworksDB.to.updateSettings(_settings!);
    } catch (_) {
      errorToast('Failed to save settings');
    }
  }

  Future<void> _initCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        errorToast('Camera permission denied');
        return;
      }
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      await _startCamera(isFrontCamera.value);
    } catch (e) {
      errorToast('Camera initialization failed');
    }
  }

  Future<void> _startCamera(bool useFront) async {
    if (_cameras.isEmpty) return;
    final targetDirection = useFront
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    final targetCamera = _cameras.firstWhere(
      (cam) => cam.lensDirection == targetDirection,
      orElse: () => _cameras.first,
    );
    try {
      isCameraReady.value = false;
      if (cameraController != null) {
        await cameraController!.dispose();
        cameraController = null;
      }
      final ctrl = CameraController(
        targetCamera,
        ResolutionPreset.high,
        enableAudio: true,
      );
      await ctrl.initialize();
      cameraController = ctrl;
      isCameraReady.value = true;
    } catch (e) {
      isCameraReady.value = false;
      errorToast('Failed to start camera');
      rethrow;
    }
  }

  Future<void> onCameraSwitch() async {
    if (_cameras.length < 2 || !isCameraReady.value) return;
    if (_isSwitchingCamera) return;
    _isSwitchingCamera = true;
    try {
      if (isFlashOn.value && cameraController != null) {
        await cameraController!.setFlashMode(FlashMode.off);
        isFlashOn.value = false;
      }
      isFrontCamera.toggle();
      await _startCamera(isFrontCamera.value);
      await _saveSettings();
    } catch (e) {
      errorToast('Failed to switch camera');
      isFrontCamera.toggle();
    } finally {
      _isSwitchingCamera = false;
    }
  }

  void onFlashToggle() async {
    final ctrl = cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (isFrontCamera.value) {
      errorToast('Flash not available for front camera');
      return;
    }
    try {
      isFlashOn.value = !isFlashOn.value;
      await ctrl.setFlashMode(
        isFlashOn.value ? FlashMode.torch : FlashMode.off,
      );
    } catch (_) {
      errorToast('Failed to toggle flash');
      isFlashOn.value = !isFlashOn.value;
    }
  }

  void onRecordTap() async {
    if (isRecording.value) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      print('=== START RECORDING ===');
      print('Requesting microphone permission...');
      final micStatus = await Permission.microphone.request();
      print('Microphone permission: $micStatus');

      if (!micStatus.isGranted) {
        errorToast('Microphone permission denied');
        return;
      }

      hideUIForRecording.value = true;
      await Future.delayed(const Duration(milliseconds: 300));

      final fileName = 'firework_${DateTime.now().millisecondsSinceEpoch}';
      print('Starting screen recording with filename: $fileName');

      final started = await FlutterScreenRecording.startRecordScreenAndAudio(
        fileName,
        titleNotification: 'Recording Fireworks',
        messageNotification: 'Recording in progress',
      );

      print('Recording started: $started');

      if (started) {
        isRecording.value = true;
        recordingDuration.value = 0;
        print('Recording timer started');
        _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          recordingDuration.value++;
          print('Recording duration: ${recordingDuration.value}s');
          if (recordingDuration.value >= 180) {
            print('Max recording duration reached, stopping...');
            _stopRecording();
          }
        });
      } else {
        print(
          'Failed to start recording - startRecordScreenAndAudio returned false',
        );
        errorToast('Failed to start recording');
        hideUIForRecording.value = false;
      }
    } catch (e, stackTrace) {
      print('=== RECORDING START ERROR ===');
      print('Error: $e');
      print('Stack trace: $stackTrace');
      errorToast('Failed to start recording: $e');
      hideUIForRecording.value = false;
    }
  }

  Future<void> _stopRecording() async {
    try {
      print('=== STOP RECORDING ===');
      _recordingTimer?.cancel();
      print('Stopping screen recording...');

      final path = await FlutterScreenRecording.stopRecordScreen;
      print('Recording stopped, path: $path');

      isRecording.value = false;
      recordingDuration.value = 0;
      hideUIForRecording.value = false;

      if (path.isNotEmpty) {
        await _saveAndShareVideo(path);
      } else {
        errorToast('Recording failed - no video file');
      }
    } catch (e) {
      errorToast('Failed to stop recording: $e');
      isRecording.value = false;
      recordingDuration.value = 0;
      hideUIForRecording.value = false;
      _recordingTimer?.cancel();
    }
  }

  Future<void> _saveAndShareVideo(String path) async {
    try {
      if (path.isEmpty) {
        errorToast('Video file path is empty');
        return;
      }

      final originalFile = File(path);
      final exists = await originalFile.exists();

      if (!exists) {
        errorToast('Video file not found at: $path');
        return;
      }

      final originalSize = await originalFile.length();

      final hasAccess = await Gal.hasAccess();

      if (!hasAccess) {
        final granted = await Gal.requestAccess();

        if (!granted) {
          errorToast('Storage permission denied');
          return;
        }
      }

      await Gal.putVideo(path, album: 'RomanceFireworks');
      successToast('Video saved to RomanceFireworks album');
    } catch (e, stackTrace) {
      errorToast('Save failed: ${e.toString()}');
    }
  }

  void onPhotoTap() async {
    try {
      final boundary =
          captureKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        errorToast('Failed to capture screen');
        return;
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        errorToast('Failed to capture screen');
        return;
      }
      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/firework_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(pngBytes);
      await _saveAndSharePhoto(file.path);
    } catch (e) {
      errorToast('Failed to take photo');
    }
  }

  Future<void> _saveAndSharePhoto(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) {
        errorToast('Photo file not found');
        return;
      }

      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          errorToast('Storage permission denied');
          return;
        }
      }

      await Gal.putImage(path, album: 'RomanceFireworks');
      successToast('Photo saved to gallery');
    } catch (e) {
      errorToast('Failed to save photo: ${e.toString()}');
    }
  }

  void onBackgroundTap() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        backgroundImagePath.value = file.path;
      }
    } catch (_) {
      errorToast('Failed to pick image');
    }
  }

  void clearBackground() {
    backgroundImagePath.value = '';
  }

  void onTabTap(RealSceneTab tab) {
    selectedTab.value = tab;
    _saveSettings();
  }

  void onFilterTap(int index) {
    selectedFilterIndex.value = index;
    _saveSettings();
  }

  void onColorTap(int index) {
    selectedColorIndex.value = index;
    fireworkColor.value = index == -1 ? null : colorPalette[index];
  }

  void onStyleTap(int index) {
    selectedStyleIndex.value = index;
  }

  void onRocketTap(int index) {
    selectedRocketIndex.value = index;
  }

  void onRandomTap() {
    final r = Random();
    switch (selectedTab.value) {
      case RealSceneTab.firework:
        selectedStyleIndex.value = r.nextInt(18);
      case RealSceneTab.color:
        onFilterTap(r.nextInt(filters.length));
      case RealSceneTab.sparkler:
        selectedRocketIndex.value = r.nextInt(rocketImages.length);
      case RealSceneTab.filter:
        onColorTap(r.nextInt(colorPalette.length));
    }
  }

  void onXTap() {
    if (backgroundImagePath.value.isNotEmpty) {
      clearBackground();
      resetSignal.value++;
    } else {
      resetSignal.value++;
    }
  }
}
