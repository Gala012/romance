class AppSettings {
  final int? id;
  final int soundEnabled;
  final int rocketVisible;
  final int rocketType;
  final int selectedBgMusic;
  final String realSceneCategory;
  final String realSceneStyle;
  final String realSceneColor;
  final String realSceneFilter;
  final String cameraDirection;
  final String updatedAt;
  const AppSettings({
    this.id,
    required this.soundEnabled,
    required this.rocketVisible,
    required this.rocketType,
    required this.selectedBgMusic,
    required this.realSceneCategory,
    required this.realSceneStyle,
    required this.realSceneColor,
    required this.realSceneFilter,
    required this.cameraDirection,
    required this.updatedAt,
  });
  factory AppSettings.defaults() {
    return AppSettings(
      soundEnabled: 1,
      rocketVisible: 1,
      rocketType: 0,
      selectedBgMusic: 0,
      realSceneCategory: 'fireworks',
      realSceneStyle: 'random',
      realSceneColor: 'multicolor',
      realSceneFilter: 'Normal',
      cameraDirection: 'back',
      updatedAt: DateTime.now().toIso8601String(),
    );
  }
  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'] as int?,
      soundEnabled: map['sound_enabled'] as int,
      rocketVisible: map['rocket_visible'] as int,
      rocketType: (map['rocket_type'] as int?) ?? 0,
      selectedBgMusic: (map['selected_bg_music'] as int?) ?? 0,
      realSceneCategory: map['real_scene_category'] as String,
      realSceneStyle: map['real_scene_style'] as String,
      realSceneColor: map['real_scene_color'] as String,
      realSceneFilter: map['real_scene_filter'] as String,
      cameraDirection: map['camera_direction'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'sound_enabled': soundEnabled,
      'rocket_visible': rocketVisible,
      'rocket_type': rocketType,
      'selected_bg_music': selectedBgMusic,
      'real_scene_category': realSceneCategory,
      'real_scene_style': realSceneStyle,
      'real_scene_color': realSceneColor,
      'real_scene_filter': realSceneFilter,
      'camera_direction': cameraDirection,
      'updated_at': updatedAt,
    };
  }
  AppSettings copyWith({
    int? soundEnabled,
    int? rocketVisible,
    int? rocketType,
    int? selectedBgMusic,
    String? realSceneCategory,
    String? realSceneStyle,
    String? realSceneColor,
    String? realSceneFilter,
    String? cameraDirection,
  }) {
    return AppSettings(
      id: id,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      rocketVisible: rocketVisible ?? this.rocketVisible,
      rocketType: rocketType ?? this.rocketType,
      selectedBgMusic: selectedBgMusic ?? this.selectedBgMusic,
      realSceneCategory: realSceneCategory ?? this.realSceneCategory,
      realSceneStyle: realSceneStyle ?? this.realSceneStyle,
      realSceneColor: realSceneColor ?? this.realSceneColor,
      realSceneFilter: realSceneFilter ?? this.realSceneFilter,
      cameraDirection: cameraDirection ?? this.cameraDirection,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }
}
