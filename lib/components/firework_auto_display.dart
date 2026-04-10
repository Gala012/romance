import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
class FireworkAutoDisplay extends StatefulWidget {
  const FireworkAutoDisplay({super.key});
  @override
  State<FireworkAutoDisplay> createState() => _FireworkAutoDisplayState();
}
class _FireworkAutoDisplayState extends State<FireworkAutoDisplay>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  DateTime _lastTick = DateTime.now();
  double _timeSinceLastLaunch = 0;
  double _nextLaunchInterval = 0.8;
  final List<_AutoRocket> _rockets = [];
  final List<_AutoParticle> _particles = [];
  final _random = Random();
  static const _maxRockets = 12;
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
  }
  void _onTick(Duration _) {
    final now = DateTime.now();
    final dt =
        (now.difference(_lastTick).inMilliseconds / 1000.0).clamp(0.0, 0.05);
    _lastTick = now;
    _timeSinceLastLaunch += dt;
    if (_timeSinceLastLaunch >= _nextLaunchInterval) {
      _timeSinceLastLaunch = 0;
      _nextLaunchInterval = 0.5 + _random.nextDouble() * 1.2;
      _autoLaunch();
    }
    _update(dt);
  }
  void _autoLaunch() {
    final size = context.size;
    if (size == null || !mounted) return;
    if (_rockets.length >= _maxRockets) _rockets.removeAt(0);
    final tx = size.width * 0.1 + _random.nextDouble() * size.width * 0.8;
    final ty = size.height * 0.08 + _random.nextDouble() * size.height * 0.45;
    final sx = size.width * 0.15 + _random.nextDouble() * size.width * 0.7;
    final color = _palette[_random.nextInt(_palette.length)];
    _rockets.add(_AutoRocket(
      start: Offset(sx, size.height),
      target: Offset(tx, ty),
      color: color,
    ));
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
      r.progress += (520.0 * dt) / d;
      r.trail.add(r.current);
      if (r.trail.length > 16) r.trail.removeAt(0);
      if (r.progress >= 1.0) {
        r.exploded = true;
        _explode(r);
      }
    }
    _rockets.removeWhere((r) => r.exploded);
    for (final p in _particles) {
      p.velocity =
          Offset(p.velocity.dx * 0.97, p.velocity.dy * 0.97 + 180 * dt);
      p.position += p.velocity * dt;
      p.life -= dt / p.maxLife;
    }
    _particles.removeWhere((p) => p.life <= 0);
    setState(() {});
  }
  void _explode(_AutoRocket r) {
    final n = 65 + _random.nextInt(55);
    for (int i = 0; i < n; i++) {
      final a = _random.nextDouble() * 2 * pi;
      final sp = 80.0 + _random.nextDouble() * 270.0;
      _particles.add(_AutoParticle(
        position: r.target,
        velocity: Offset(cos(a) * sp, sin(a) * sp),
        color: r.color,
        maxLife: 1.0 + _random.nextDouble() * 1.2,
        size: 1.5 + _random.nextDouble() * 3.5,
      ));
    }
    for (int i = 0; i < 20; i++) {
      final a = _random.nextDouble() * 2 * pi;
      final sp = 20.0 + _random.nextDouble() * 80.0;
      _particles.add(_AutoParticle(
        position: r.target,
        velocity: Offset(cos(a) * sp, sin(a) * sp),
        color: Colors.white,
        maxLife: 0.4 + _random.nextDouble() * 0.4,
        size: 1.0 + _random.nextDouble() * 2.0,
      ));
    }
  }
  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AutoFireworkPainter(
        rockets: List.of(_rockets),
        particles: List.of(_particles),
      ),
      child: const SizedBox.expand(),
    );
  }
}
class _AutoRocket {
  final Offset start;
  final Offset target;
  final Color color;
  double progress = 0.0;
  bool exploded = false;
  final List<Offset> trail = [];
  _AutoRocket({
    required this.start,
    required this.target,
    required this.color,
  });
  Offset get current => Offset(
        start.dx + (target.dx - start.dx) * progress,
        start.dy + (target.dy - start.dy) * progress,
      );
}
class _AutoParticle {
  Offset position;
  Offset velocity;
  final Color color;
  double life;
  final double maxLife;
  final double size;
  _AutoParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.maxLife,
    required this.size,
  }) : life = 1.0;
}
class _AutoFireworkPainter extends CustomPainter {
  final List<_AutoRocket> rockets;
  final List<_AutoParticle> particles;
  const _AutoFireworkPainter({
    required this.rockets,
    required this.particles,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final trailPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8;
    for (final r in rockets) {
      for (int i = 1; i < r.trail.length; i++) {
        trailPaint.color =
            r.color.withValues(alpha: (i / r.trail.length) * 0.65);
        canvas.drawLine(r.trail[i - 1], r.trail[i], trailPaint);
      }
      if (r.trail.isNotEmpty) {
        canvas.drawCircle(r.current, 2.5, Paint()..color = r.color);
      }
    }
    final pp = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      pp.color = p.color.withValues(alpha: p.life.clamp(0.0, 1.0));
      canvas.drawCircle(p.position, p.size * p.life.clamp(0.3, 1.0), pp);
    }
  }
  @override
  bool shouldRepaint(covariant _AutoFireworkPainter old) => true;
}
