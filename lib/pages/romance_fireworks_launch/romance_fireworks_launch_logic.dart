import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import '../../db_romance_fireworks/data.dart';
import '../../db_romance_fireworks/db_romance_fireworks_entity.dart';
import '../../utils/index.dart';
class RomanceFireworksLaunchLogic extends GetxController {
  final isSoundOn = true.obs;
  final showRocket = true.obs;
  final resetSignal = 0.obs;
  final selectedRocketType = 0.obs;
  final selectedBgMusic = 0.obs;
  AppSettings? _settings;
  final _ambiencePlayer = AudioPlayer();
  final _explosionPlayer = AudioPlayer();
  static const _bgMusicPaths = [
    'audio/audio_1.mp3',
    'audio/audio_2.mp3',
    'audio/audio_3.mp3',
  ];
  static const _explosionCooldownMs = 250;
  DateTime _lastExplosionTime = DateTime(2000);
  @override
  void onInit() {
    super.onInit();
    _initAudio();
    _loadSettings();
  }
  Future<void> _initAudio() async {
    try {
      await _ambiencePlayer.setReleaseMode(ReleaseMode.loop);
      await _explosionPlayer.setReleaseMode(ReleaseMode.stop);
    } catch (_) {}
  }
  Future<void> _loadSettings() async {
    try {
      _settings = await RomanceFireworksDB.to.getSettings();
      isSoundOn.value = _settings!.soundEnabled == 1;
      showRocket.value = _settings!.rocketVisible == 1;
      selectedRocketType.value = _settings!.rocketType;
      selectedBgMusic.value = _settings!.selectedBgMusic;
      if (isSoundOn.value) _startAmbience();
    } catch (_) {}
  }
  Future<void> _startAmbience() async {
    try {
      final path = _bgMusicPaths[selectedBgMusic.value];
      await _ambiencePlayer.play(AssetSource(path));
    } catch (_) {}
  }
  Future<void> _stopAmbience() async {
    try {
      await _ambiencePlayer.stop();
    } catch (_) {}
  }
  void onSoundTap() {
    isSoundOn.value = !isSoundOn.value;
    if (isSoundOn.value) {
      _startAmbience();
    } else {
      _stopAmbience();
    }
    _saveSettings();
  }
  void onResetTap() {
    resetSignal.value++;
  }
  void onEyeTap() {
    showRocket.value = !showRocket.value;
    _saveSettings();
  }
  void onSelectRocketType(int type) {
    if (selectedRocketType.value == type) return;
    selectedRocketType.value = type;
    _saveSettings();
  }
  Future<void> onSelectBgMusic(int musicIndex) async {
    if (selectedBgMusic.value == musicIndex) return;
    selectedBgMusic.value = musicIndex;
    await _saveSettings();
    if (isSoundOn.value) {
      await _stopAmbience();
      await _startAmbience();
    }
  }
  void onExplosion() {
    if (!isSoundOn.value) return;
    final now = DateTime.now();
    if (now.difference(_lastExplosionTime).inMilliseconds < _explosionCooldownMs) {
      return;
    }
    _lastExplosionTime = now;
    _playExplosion();
  }
  Future<void> _playExplosion() async {
    try {
      await _explosionPlayer.stop();
      await _explosionPlayer.play(AssetSource('audio/explosion.mp3'));
    } catch (_) {}
  }
  Future<void> _saveSettings() async {
    try {
      if (_settings == null) return;
      _settings = _settings!.copyWith(
        soundEnabled: isSoundOn.value ? 1 : 0,
        rocketVisible: showRocket.value ? 1 : 0,
        rocketType: selectedRocketType.value,
        selectedBgMusic: selectedBgMusic.value,
      );
      await RomanceFireworksDB.to.updateSettings(_settings!);
    } catch (_) {
      errorToast('Failed to save settings');
    }
  }
  @override
  void onClose() {
    _ambiencePlayer.dispose();
    _explosionPlayer.dispose();
    super.onClose();
  }
}
