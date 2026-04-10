import 'dart:math';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
enum _ParticleShape { circle, star, spark, ring, cross }
class _ExplosionFlash {
  final Offset position;
  final Color color;
  double life;
  _ExplosionFlash({required this.position, required this.color}) : life = 1.0;
}
class FireworkCanvas extends StatefulWidget {
  final bool showRocket;
  final Color? fireworkColor;
  final RxInt resetSignal;
  final HitTestBehavior behavior;
  final List<String>? rocketImagePaths;
  final VoidCallback? onExplosion;
  final int explosionStyle;
  final String? explosionCharacter;
  const FireworkCanvas({
    super.key,
    required this.showRocket,
    required this.resetSignal,
    this.fireworkColor,
    this.behavior = HitTestBehavior.deferToChild,
    this.rocketImagePaths,
    this.onExplosion,
    this.explosionStyle = 0,
    this.explosionCharacter,
  });
  @override
  State<FireworkCanvas> createState() => _FireworkCanvasState();
}
class _FireworkCanvasState extends State<FireworkCanvas>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  DateTime _lastTick = DateTime.now();
  final List<_Rocket> _rockets = [];
  final List<_Particle> _particles = [];
  final List<_ExplosionFlash> _flashes = [];
  final _random = Random();
  final List<ui.Image> _rocketImages = [];
  final List<AudioPlayer> _audioPlayers = [];
  int _currentPlayerIndex = 0;
  final Map<String, List<Offset>> _characterCache = {};
  static const _maxRockets = 25;
  static const _palette = [
    Color(0xFFFF4D4D),
    Color(0xFFFFD700),
    Color(0xFF00E5CC),
    Color(0xFF4D94FF),
    Color(0xFFC026D3),
    Color(0xFF00F0FF),
    Color(0xFFFF4D94),
    Color(0xFF7FFF00),
    Color(0xFFFF8C00),
  ];
  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    ever(widget.resetSignal, (_) {
      _rockets.clear();
      _particles.clear();
      _flashes.clear();
    });
    _loadRocketImages();
    _initAudioPlayers();
    _preloadCharacters();
  }
  void _initAudioPlayers() {
    for (int i = 0; i < 5; i++) {
      final player = AudioPlayer();
      player.setReleaseMode(ReleaseMode.stop);
      _audioPlayers.add(player);
    }
  }
  void _preloadCharacters() async {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    for (int i = 0; i < chars.length; i++) {
      final char = chars[i];
      if (!_characterCache.containsKey(char)) {
        final points = await _extractCharacterPixels(char);
        if (mounted) {
          _characterCache[char] = points;
        }
      }
    }
  }
  Future<void> _loadRocketImages() async {
    final paths = widget.rocketImagePaths;
    if (paths == null || paths.isEmpty) return;
    for (final path in paths) {
      try {
        final data = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(),
          targetWidth: 32,
          targetHeight: 56,
        );
        final frame = await codec.getNextFrame();
        if (mounted) _rocketImages.add(frame.image);
      } catch (_) {}
    }
  }
  void _onTick(Duration _) {
    final now = DateTime.now();
    final dt = (now.difference(_lastTick).inMilliseconds / 1000.0).clamp(
      0.0,
      0.05,
    );
    _lastTick = now;
    _update(dt);
  }
  void _update(double dt) {
    for (final r in _rockets) {
      if (r.exploded) continue;
      final d = (r.target - r.start).distance;
      if (d < 1) {
        r.exploded = true;
        _explode(r);
        continue;
      }
      r.progress += (580.0 * dt) / d;
      r.trail.add(r.current);
      if (r.trail.length > 18) r.trail.removeAt(0);
      if (r.progress >= 1.0) {
        r.exploded = true;
        _explode(r);
      }
    }
    _rockets.removeWhere((r) => r.exploded);
    for (final p in _particles) {
      p.age += dt;
      final formationDuration = p.isCharacter ? 0.4 : 0.4;
      final holdDuration = p.isCharacter ? 0.8 : 0.0;
      final totalStaticTime = formationDuration + holdDuration;
      if (p.age < formationDuration) {
        final progress = p.age / formationDuration;
        final eased = progress * progress;
        p.position = Offset.lerp(p.explosionCenter, p.targetPosition, eased)!;
      } else if (p.age < totalStaticTime) {
        p.position = p.targetPosition;
      } else {
        if (!p.hasInitializedScatter) {
          final diff = p.targetPosition - p.explosionCenter;
          final baseAngle = atan2(diff.dy, diff.dx);
          final angle = baseAngle + (_random.nextDouble() - 0.5) * 0.2;
          p.velocity = Offset(cos(angle), sin(angle)) * 30.0;
          p.hasInitializedScatter = true;
        }
        p.velocity = Offset(
          p.velocity.dx * 0.97,
          p.velocity.dy * 0.97 + 80 * dt,
        );
        p.position += p.velocity * dt;
      }
      p.life -= dt / p.maxLife;
    }
    _particles.removeWhere((p) => p.life <= 0);
    for (final f in _flashes) {
      f.life -= dt * 3.0;
    }
    _flashes.removeWhere((f) => f.life <= 0);
    setState(() {});
  }
  void _explode(_Rocket r) {
    _playExplosionSound();
    _flashes.add(_ExplosionFlash(position: r.target, color: r.color));
    final isCharacterMode = widget.explosionCharacter != null;
    final shapePoints = isCharacterMode
        ? _generateCharacterShape(widget.explosionCharacter!, 0)
        : _getShapePoints(widget.explosionStyle, 80 + _random.nextInt(20));
    for (int i = 0; i < shapePoints.length; i++) {
      final targetOffset = shapePoints[i];
      final shape = isCharacterMode
          ? _ParticleShape.circle
          : _getShape(widget.explosionStyle, i);
      _particles.add(
        _Particle(
          explosionCenter: r.target,
          position: r.target,
          velocity: Offset.zero,
          targetPosition: r.target + targetOffset,
          color: r.color,
          maxLife: isCharacterMode
              ? 3.0 + _random.nextDouble() * 0.4
              : 2.5 + _random.nextDouble() * 0.5,
          size: isCharacterMode
              ? 3.5 + _random.nextDouble() * 0.5
              : 2.0 + _random.nextDouble() * 1.5,
          shape: shape,
          isCharacter: isCharacterMode,
        ),
      );
    }
    widget.onExplosion?.call();
  }
  void _playExplosionSound() async {
    if (_audioPlayers.isEmpty) return;
    try {
      final player = _audioPlayers[_currentPlayerIndex];
      _currentPlayerIndex = (_currentPlayerIndex + 1) % _audioPlayers.length;
      await player.stop();
      await player.play(AssetSource('audio/explosion.mp3'), volume: 0.5);
    } catch (_) {}
  }
  List<Offset> _generateCharacterShape(String character, int count) {
    final cached = _characterCache[character];
    if (cached == null || cached.isEmpty) {
      return _generateRandomCircle(count);
    }
    return List.from(cached);
  }
  Future<List<Offset>> _extractCharacterPixels(String character) async {
    final edgePoints = <Offset>[];
    const fontSize = 500.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final textPainter = TextPainter(
      text: TextSpan(
        text: character,
        style: const TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    final width = textPainter.width.ceil();
    final height = textPainter.height.ceil();
    if (width == 0 || height == 0) return [];
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = const Color(0xFF000000),
    );
    textPainter.paint(canvas, Offset.zero);
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (bytes == null) return [];
    const targetSize = 220.0;
    final scale = targetSize / max(width, height);
    const step = 3;
    for (int y = 0; y < height; y += step) {
      for (int x = 0; x < width; x += step) {
        if (x >= 0 && x < width && y >= 0 && y < height) {
          final pixelOffset = (y * width + x) * 4;
          final alpha = bytes.getUint8(pixelOffset + 3);
          if (alpha > 200) {
            final hasEmptyNeighbor = _hasEmptyNeighbor(
              x,
              y,
              width,
              height,
              bytes,
            );
            final shouldInclude = hasEmptyNeighbor || _random.nextDouble() < 0.15;
            if (shouldInclude) {
              final centered = Offset(
                (x - width / 2) * scale,
                (y - height / 2) * scale,
              );
              edgePoints.add(centered);
            }
          }
        }
      }
    }
    return edgePoints;
  }
  bool _hasEmptyNeighbor(int x, int y, int width, int height, ByteData bytes) {
    const margin = 10;
    if (x < margin || x >= width - margin || y < margin || y >= height - margin) {
      return false;
    }
    const directions = [
      [-1, 0], [1, 0], [0, -1], [0, 1],
      [-2, 0], [2, 0], [0, -2], [0, 2],
    ];
    for (final dir in directions) {
      final nx = x + dir[0];
      final ny = y + dir[1];
      if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
        final offset = (ny * width + nx) * 4;
        final alpha = bytes.getUint8(offset + 3);
        if (alpha < 100) {
          return true;
        }
      }
    }
    return false;
  }
  List<Offset> _getShapePoints(int style, int count) {
    switch (style) {
      case 0:
        return _generateRandomCircle(count);
      case 1:
        return _generateSunRays(count);
      case 2:
        return _generateFourPointStar(count);
      case 3:
        return _generateStarOutline(count);
      case 4:
        return _generateFlameShape(count);
      case 5:
        return _generateSunWithRays(count);
      case 6:
        return _generatePerfectCircle(count);
      case 7:
        return _generateTriangleScatter(count);
      case 8:
        return _generateDenseCircle(count);
      case 9:
        return _generateCrossRays(count);
      case 10:
        return _generateDoubleRing(count);
      case 11:
        return _generateRingOutline(count);
      case 12:
        return _generateHeartShape(count);
      case 13:
        return _generateDiamondShape(count);
      case 14:
        return _generateHexagonShape(count);
      case 15:
        return _generateTriangleShape(count);
      case 16:
        return _generateSquareShape(count);
      case 17:
        return _generatePentagonShape(count);
      default:
        return _generateRandomCircle(count);
    }
  }
  List<Offset> _generateRandomCircle(int count) {
    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      final a = _random.nextDouble() * 2 * pi;
      final r = 40.0 + _random.nextDouble() * 100.0;
      points.add(Offset(cos(a) * r, sin(a) * r));
    }
    return points;
  }
  List<Offset> _generateSunRays(int count) {
    final points = <Offset>[];
    const rays = 16;
    for (int i = 0; i < count; i++) {
      final rayIndex = (i * rays / count).floor();
      final angle = (rayIndex / rays) * 2 * pi;
      final progress = (i % (count / rays)) / (count / rays);
      final distance = 20.0 + progress * 100.0;
      final spread = (_random.nextDouble() - 0.5) * 0.15;
      points.add(
        Offset(cos(angle + spread) * distance, sin(angle + spread) * distance),
      );
    }
    return points;
  }
  List<Offset> _generateFourPointStar(int count) {
    final points = <Offset>[];
    const arms = 8;
    for (int i = 0; i < count; i++) {
      final armIndex = (i * arms / count).floor();
      final angle = (armIndex / arms) * 2 * pi;
      final progress = (i % (count / arms)) / (count / arms);
      final isMainArm = armIndex % 2 == 0;
      final distance = isMainArm
          ? 30.0 + progress * 70.0
          : 20.0 + progress * 50.0;
      points.add(Offset(cos(angle) * distance, sin(angle) * distance));
    }
    return points;
  }
  List<Offset> _generateStarOutline(int count) {
    final points = <Offset>[];
    const starPoints = 5;
    const outerRadius = 90.0;
    const innerRadius = 40.0;
    final outlineCount = (count * 0.5).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final t = i / outlineCount;
      final segmentIndex = (t * starPoints * 2).floor();
      final segmentProgress = (t * starPoints * 2) - segmentIndex;
      final angle1 = (segmentIndex * pi / starPoints) - pi / 2;
      final angle2 = ((segmentIndex + 1) * pi / starPoints) - pi / 2;
      final isOuter1 = segmentIndex.isEven;
      final r1 = isOuter1 ? outerRadius : innerRadius;
      final r2 = !isOuter1 ? outerRadius : innerRadius;
      final x =
          cos(angle1) * r1 +
          (cos(angle2) * r2 - cos(angle1) * r1) * segmentProgress;
      final y =
          sin(angle1) * r1 +
          (sin(angle2) * r2 - sin(angle1) * r1) * segmentProgress;
      points.add(Offset(x, y));
    }
    for (int i = 0; i < fillCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = _random.nextDouble() * innerRadius * 0.8;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    return points;
  }
  List<Offset> _generateFlameShape(int count) {
    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      final t = i / count;
      final angle = -pi * 0.7 + t * pi * 1.4;
      final heightFactor = 1.0 - (angle / pi).abs();
      final distance = 30.0 + heightFactor * 80.0;
      final y = -distance * (0.5 + heightFactor * 0.5);
      final x = sin(angle) * distance * 0.6;
      points.add(Offset(x, y));
    }
    return points;
  }
  List<Offset> _generateSunWithRays(int count) {
    final points = <Offset>[];
    final circleCount = (count * 0.3).floor();
    final fillCount = (count * 0.2).floor();
    final rayCount = count - circleCount - fillCount;
    for (int i = 0; i < circleCount; i++) {
      final angle = (i / circleCount) * 2 * pi;
      final radius = 35.0 + _random.nextDouble() * 5.0;
      points.add(Offset(cos(angle) * radius, sin(angle) * radius));
    }
    for (int i = 0; i < fillCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = _random.nextDouble() * 30.0;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    const rays = 12;
    for (int i = 0; i < rayCount; i++) {
      final rayIndex = i % rays;
      final angle = (rayIndex / rays) * 2 * pi;
      final distance = 45.0 + _random.nextDouble() * 40.0;
      points.add(Offset(cos(angle) * distance, sin(angle) * distance));
    }
    return points;
  }
  List<Offset> _generatePerfectCircle(int count) {
    final points = <Offset>[];
    const radius = 75.0;
    final outlineCount = (count * 0.4).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final angle = (i / outlineCount) * 2 * pi;
      final r = radius + _random.nextDouble() * 8.0;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    for (int i = 0; i < fillCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = _random.nextDouble() * radius;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    return points;
  }
  List<Offset> _generateTriangleScatter(int count) {
    final points = <Offset>[];
    const corners = 3;
    for (int i = 0; i < count; i++) {
      final corner = i % corners;
      final angle = (corner / corners) * 2 * pi - pi / 2;
      final radius = 50.0 + _random.nextDouble() * 50.0;
      final spread = (_random.nextDouble() - 0.5) * 30.0;
      points.add(
        Offset(cos(angle) * radius + spread, sin(angle) * radius + spread),
      );
    }
    return points;
  }
  List<Offset> _generateDenseCircle(int count) {
    final points = <Offset>[];
    const maxRadius = 65.0;
    for (int i = 0; i < count; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = sqrt(_random.nextDouble()) * maxRadius;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    return points;
  }
  List<Offset> _generateCrossRays(int count) {
    final points = <Offset>[];
    const arms = 4;
    for (int i = 0; i < count; i++) {
      final armIndex = (i * arms / count).floor();
      final angle = (armIndex / arms) * 2 * pi;
      final progress = (i % (count / arms)) / (count / arms);
      final distance = 15.0 + progress * 90.0;
      final spread = (_random.nextDouble() - 0.5) * 8.0;
      points.add(
        Offset(
          cos(angle) * distance + spread * cos(angle + pi / 2),
          sin(angle) * distance + spread * sin(angle + pi / 2),
        ),
      );
    }
    return points;
  }
  List<Offset> _generateDoubleRing(int count) {
    final points = <Offset>[];
    final ring1Count = count ~/ 2;
    final ring2Count = count - ring1Count;
    for (int i = 0; i < ring1Count; i++) {
      final angle = (i / ring1Count) * 2 * pi;
      final radius = 50.0 + _random.nextDouble() * 8.0;
      points.add(Offset(cos(angle) * radius, sin(angle) * radius));
    }
    for (int i = 0; i < ring2Count; i++) {
      final angle = (i / ring2Count) * 2 * pi;
      final radius = 85.0 + _random.nextDouble() * 8.0;
      points.add(Offset(cos(angle) * radius, sin(angle) * radius));
    }
    return points;
  }
  List<Offset> _generateRingOutline(int count) {
    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      final angle = (i / count) * 2 * pi;
      final radius = 75.0 + _random.nextDouble() * 8.0;
      points.add(Offset(cos(angle) * radius, sin(angle) * radius));
    }
    return points;
  }
  List<Offset> _generateHeartShape(int count) {
    final points = <Offset>[];
    final outlineCount = (count * 0.5).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final t = i / outlineCount;
      final angle = t * 2 * pi;
      final x = 16 * pow(sin(angle), 3);
      final y =
          -(13 * cos(angle) -
              5 * cos(2 * angle) -
              2 * cos(3 * angle) -
              cos(4 * angle));
      points.add(Offset(x * 5.0, y * 5.0));
    }
    for (int i = 0; i < fillCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = _random.nextDouble();
      final scale = sqrt(r);
      final x = 16 * pow(sin(angle), 3) * scale;
      final y =
          -(13 * cos(angle) -
              5 * cos(2 * angle) -
              2 * cos(3 * angle) -
              cos(4 * angle)) *
          scale;
      points.add(Offset(x * 5.0, y * 5.0));
    }
    return points;
  }
  List<Offset> _generateDiamondShape(int count) {
    final points = <Offset>[];
    const size = 90.0;
    final outlineCount = (count * 0.4).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final t = (i / outlineCount) * 4;
      final segment = t.floor();
      final progress = t - segment;
      Offset start, end;
      switch (segment) {
        case 0:
          start = const Offset(0, -1);
          end = const Offset(1, 0);
        case 1:
          start = const Offset(1, 0);
          end = const Offset(0, 1);
        case 2:
          start = const Offset(0, 1);
          end = const Offset(-1, 0);
        default:
          start = const Offset(-1, 0);
          end = const Offset(0, -1);
      }
      final pos = Offset.lerp(start, end, progress)! * size;
      points.add(pos);
    }
    for (int i = 0; i < fillCount; i++) {
      final x = (_random.nextDouble() - 0.5) * 2;
      final y = (_random.nextDouble() - 0.5) * 2;
      if ((x.abs() + y.abs()) <= 1.0) {
        points.add(Offset(x * size, y * size));
      } else {
        i--;
      }
    }
    return points;
  }
  List<Offset> _generateHexagonShape(int count) {
    final points = <Offset>[];
    const sides = 6;
    const size = 80.0;
    final outlineCount = (count * 0.4).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final t = (i / outlineCount) * sides;
      final segment = t.floor();
      final progress = t - segment;
      final angle1 = (segment / sides) * 2 * pi - pi / 2;
      final angle2 = ((segment + 1) / sides) * 2 * pi - pi / 2;
      final start = Offset(cos(angle1) * size, sin(angle1) * size);
      final end = Offset(cos(angle2) * size, sin(angle2) * size);
      points.add(Offset.lerp(start, end, progress)!);
    }
    for (int i = 0; i < fillCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = _random.nextDouble() * size;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    return points;
  }
  List<Offset> _generateTriangleShape(int count) {
    final points = <Offset>[];
    const sides = 3;
    const size = 95.0;
    final outlineCount = (count * 0.4).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final t = (i / outlineCount) * sides;
      final segment = t.floor();
      final progress = t - segment;
      final angle1 = (segment / sides) * 2 * pi - pi / 2;
      final angle2 = ((segment + 1) / sides) * 2 * pi - pi / 2;
      final start = Offset(cos(angle1) * size, sin(angle1) * size);
      final end = Offset(cos(angle2) * size, sin(angle2) * size);
      points.add(Offset.lerp(start, end, progress)!);
    }
    for (int i = 0; i < fillCount; i++) {
      final r1 = sqrt(_random.nextDouble());
      final r2 = _random.nextDouble();
      final a = 1 - r1;
      final b = r1 * (1 - r2);
      final c = r1 * r2;
      final p1 = Offset(0, -size);
      final p2 = Offset(cos(pi / 6) * size, sin(pi / 6) * size);
      final p3 = Offset(cos(5 * pi / 6) * size, sin(5 * pi / 6) * size);
      final x = a * p1.dx + b * p2.dx + c * p3.dx;
      final y = a * p1.dy + b * p2.dy + c * p3.dy;
      points.add(Offset(x, y));
    }
    return points;
  }
  List<Offset> _generateSquareShape(int count) {
    final points = <Offset>[];
    const size = 75.0;
    final outlineCount = (count * 0.4).floor();
    final fillCount = count - outlineCount;
    final perSide = outlineCount ~/ 4;
    for (int i = 0; i < outlineCount; i++) {
      final side = i ~/ perSide;
      final progress = (i % perSide) / perSide;
      Offset pos;
      switch (side) {
        case 0:
          pos = Offset(-size + progress * size * 2, -size);
        case 1:
          pos = Offset(size, -size + progress * size * 2);
        case 2:
          pos = Offset(size - progress * size * 2, size);
        default:
          pos = Offset(-size, size - progress * size * 2);
      }
      points.add(pos);
    }
    for (int i = 0; i < fillCount; i++) {
      final x = (_random.nextDouble() - 0.5) * 2 * size;
      final y = (_random.nextDouble() - 0.5) * 2 * size;
      points.add(Offset(x, y));
    }
    return points;
  }
  List<Offset> _generatePentagonShape(int count) {
    final points = <Offset>[];
    const sides = 5;
    const size = 85.0;
    final outlineCount = (count * 0.4).floor();
    final fillCount = count - outlineCount;
    for (int i = 0; i < outlineCount; i++) {
      final t = (i / outlineCount) * sides;
      final segment = t.floor();
      final progress = t - segment;
      final angle1 = (segment / sides) * 2 * pi - pi / 2;
      final angle2 = ((segment + 1) / sides) * 2 * pi - pi / 2;
      final start = Offset(cos(angle1) * size, sin(angle1) * size);
      final end = Offset(cos(angle2) * size, sin(angle2) * size);
      points.add(Offset.lerp(start, end, progress)!);
    }
    for (int i = 0; i < fillCount; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final r = _random.nextDouble() * size;
      points.add(Offset(cos(angle) * r, sin(angle) * r));
    }
    return points;
  }
  _ParticleShape _getShape(int style, int index) {
    switch (style) {
      case 0:
        return _ParticleShape.circle;
      case 1:
      case 2:
      case 3:
        return _ParticleShape.star;
      case 4:
        return _ParticleShape.spark;
      case 5:
      case 6:
        return index % 2 == 0 ? _ParticleShape.spark : _ParticleShape.circle;
      case 7:
        return _ParticleShape.cross;
      case 8:
        return _ParticleShape.circle;
      case 9:
      case 10:
        return _ParticleShape.ring;
      case 11:
        return index % 3 == 0 ? _ParticleShape.star : _ParticleShape.ring;
      case 12:
        return _ParticleShape.circle;
      case 13:
        return _ParticleShape.star;
      case 14:
        return _ParticleShape.circle;
      case 15:
        return _ParticleShape.spark;
      case 16:
        return _ParticleShape.circle;
      case 17:
        return _ParticleShape.circle;
      default:
        return _ParticleShape.values[_random.nextInt(
          _ParticleShape.values.length,
        )];
    }
  }
  void launch(Offset target) {
    if (_rockets.length >= _maxRockets) _rockets.removeAt(0);
    final size = MediaQuery.of(context).size;
    final sx = target.dx + (_random.nextDouble() - 0.5) * 60;
    final color =
        widget.fireworkColor ?? _palette[_random.nextInt(_palette.length)];
    final imgIdx = _rocketImages.isEmpty
        ? -1
        : _random.nextInt(_rocketImages.length);
    _rockets.add(
      _Rocket(
        start: Offset(sx, size.height + 10),
        target: target,
        color: color,
        imageIndex: imgIdx,
      ),
    );
  }
  @override
  void dispose() {
    _ticker.dispose();
    for (final player in _audioPlayers) {
      player.dispose();
    }
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: widget.behavior,
      onPointerDown: (e) => launch(e.localPosition),
      child: CustomPaint(
        painter: _FireworksPainter(
          rockets: List.of(_rockets),
          particles: List.of(_particles),
          flashes: List.of(_flashes),
          showRocket: widget.showRocket,
          rocketImages: List.of(_rocketImages),
          explosionStyle: widget.explosionStyle,
        ),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}
class _Rocket {
  final Offset start;
  final Offset target;
  final Color color;
  final int imageIndex;
  double progress = 0.0;
  bool exploded = false;
  final List<Offset> trail = [];
  _Rocket({
    required this.start,
    required this.target,
    required this.color,
    this.imageIndex = -1,
  });
  Offset get current => Offset(
    start.dx + (target.dx - start.dx) * progress,
    start.dy + (target.dy - start.dy) * progress,
  );
}
class _Particle {
  final Offset explosionCenter;
  Offset position;
  Offset velocity;
  final Offset targetPosition;
  final Color color;
  double life;
  final double maxLife;
  final double size;
  final _ParticleShape shape;
  double age;
  bool hasInitializedScatter;
  final bool isCharacter;
  _Particle({
    required this.explosionCenter,
    required this.position,
    required this.velocity,
    required this.targetPosition,
    required this.color,
    required this.maxLife,
    required this.size,
    this.shape = _ParticleShape.circle,
    this.isCharacter = false,
  }) : life = 1.0,
       age = 0.0,
       hasInitializedScatter = false;
}
class _FireworksPainter extends CustomPainter {
  final List<_Rocket> rockets;
  final List<_Particle> particles;
  final List<_ExplosionFlash> flashes;
  final bool showRocket;
  final List<ui.Image> rocketImages;
  final int explosionStyle;
  const _FireworksPainter({
    required this.rockets,
    required this.particles,
    required this.flashes,
    required this.showRocket,
    required this.rocketImages,
    required this.explosionStyle,
  });
  @override
  void paint(Canvas canvas, Size size) {
    _drawFlashes(canvas);
    _drawRockets(canvas);
    _drawParticles(canvas);
  }
  void _drawFlashes(Canvas canvas) {
    for (final f in flashes) {
      final expand = (1.0 - f.life) * 50 + 8;
      final aura = Paint()
        ..color = f.color.withValues(alpha: f.life * 0.25)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(f.position, expand * 1.6, aura);
      final mid = Paint()
        ..color = f.color.withValues(alpha: f.life * 0.5)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(f.position, expand * 0.8, mid);
      final core = Paint()
        ..color = Colors.white.withValues(alpha: f.life * 0.9)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(f.position, expand * 0.3, core);
    }
  }
  void _drawRockets(Canvas canvas) {
    final trailPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    for (final r in rockets) {
      for (int i = 1; i < r.trail.length; i++) {
        trailPaint.color = r.color.withValues(
          alpha: (i / r.trail.length) * 0.6,
        );
        canvas.drawLine(r.trail[i - 1], r.trail[i], trailPaint);
      }
      if (showRocket && r.trail.isNotEmpty) {
        if (rocketImages.isNotEmpty && r.imageIndex >= 0) {
          _drawRocketImage(canvas, r, rocketImages[r.imageIndex]);
        } else {
          canvas.drawCircle(r.current, 4, Paint()..color = r.color);
        }
      }
    }
  }
  void _drawParticles(Canvas canvas) {
    for (final p in particles) {
      final alpha = p.life.clamp(0.0, 1.0);
      double sizeFactor;
      double glowSize;
      final formationDuration = p.isCharacter ? 0.4 : 0.4;
      final holdDuration = p.isCharacter ? 0.8 : 0.0;
      final totalStaticTime = formationDuration + holdDuration;
      if (p.age < formationDuration) {
        final formProgress = (p.age / formationDuration).clamp(0.0, 1.0);
        sizeFactor = 0.5 + formProgress * 0.5;
        glowSize = p.isCharacter ? 2.0 : 1.6;
      } else if (p.age < totalStaticTime) {
        sizeFactor = 1.0;
        glowSize = p.isCharacter ? 2.0 : 1.6;
      } else {
        final scatterTime = p.age - totalStaticTime;
        final remainingLife = p.maxLife - totalStaticTime;
        final fadeProgress = (scatterTime / remainingLife).clamp(0.0, 1.0);
        sizeFactor = 1.0 - fadeProgress * fadeProgress;
        glowSize = 1.3 - fadeProgress * 0.3;
      }
      final effectiveSize = p.size * sizeFactor;
      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: alpha * 0.2)
        ..style = PaintingStyle.fill;
      switch (p.shape) {
        case _ParticleShape.circle:
          canvas.drawCircle(p.position, effectiveSize * glowSize, glowPaint);
          canvas.drawCircle(p.position, effectiveSize, paint);
        case _ParticleShape.star:
          canvas.drawCircle(
            p.position,
            effectiveSize * (glowSize + 0.3),
            glowPaint,
          );
          _drawStar(canvas, p.position, effectiveSize * 1.6, paint);
        case _ParticleShape.spark:
          _drawSpark(canvas, p, effectiveSize, paint);
        case _ParticleShape.ring:
          _drawRing(
            canvas,
            p.position,
            effectiveSize * glowSize,
            alpha,
            p.color,
          );
        case _ParticleShape.cross:
          canvas.drawCircle(
            p.position,
            effectiveSize * glowSize * 0.7,
            glowPaint,
          );
          _drawCross(canvas, p.position, effectiveSize * 1.8, alpha, p.color);
      }
    }
  }
  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    const n = 5;
    final innerRadius = radius * 0.42;
    for (int i = 0; i < n * 2; i++) {
      final angle = (i * pi / n) - pi / 2;
      final r = i.isEven ? radius : innerRadius;
      final x = center.dx + cos(angle) * r;
      final y = center.dy + sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }
  void _drawSpark(Canvas canvas, _Particle p, double size, Paint paint) {
    final mag = p.velocity.distance;
    if (mag < 0.01) {
      canvas.drawCircle(p.position, size, paint);
      return;
    }
    final angle = atan2(p.velocity.dy, p.velocity.dx);
    final length = size * 3.5 * p.life.clamp(0.2, 1.0);
    canvas.save();
    canvas.translate(p.position.dx, p.position.dy);
    canvas.rotate(angle);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: length, height: size * 0.35),
      Radius.circular(size * 0.18),
    );
    canvas.drawRRect(rrect, paint);
    canvas.restore();
  }
  void _drawRing(
    Canvas canvas,
    Offset center,
    double radius,
    double alpha,
    Color color,
  ) {
    final ringPaint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.18;
    canvas.drawCircle(center, radius, ringPaint);
    final innerPaint = Paint()
      ..color = color.withValues(alpha: alpha * 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.35;
    canvas.drawCircle(center, radius * 0.8, innerPaint);
  }
  void _drawCross(
    Canvas canvas,
    Offset center,
    double size,
    double alpha,
    Color color,
  ) {
    final linePaint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.28
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - size, center.dy),
      Offset(center.dx + size, center.dy),
      linePaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - size),
      Offset(center.dx, center.dy + size),
      linePaint,
    );
    final diagSize = size * 0.7;
    final diagPaint = Paint()
      ..color = color.withValues(alpha: alpha * 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.18
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - diagSize, center.dy - diagSize),
      Offset(center.dx + diagSize, center.dy + diagSize),
      diagPaint,
    );
    canvas.drawLine(
      Offset(center.dx + diagSize, center.dy - diagSize),
      Offset(center.dx - diagSize, center.dy + diagSize),
      diagPaint,
    );
  }
  void _drawRocketImage(Canvas canvas, _Rocket r, ui.Image image) {
    final direction = r.target - r.current;
    final angle = atan2(direction.dy, direction.dx) + pi / 2;
    const w = 24.0;
    const h = 42.0;
    final srcRect = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final dstRect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    canvas.save();
    canvas.translate(r.current.dx, r.current.dy);
    canvas.rotate(angle);
    canvas.drawImageRect(image, srcRect, dstRect, Paint());
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _FireworksPainter old) => true;
}
