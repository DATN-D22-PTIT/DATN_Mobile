import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/material.dart';

import '../model/forecast_model.dart';

class WeatherScene extends StatefulWidget {
  final HourlyItemModel? current;
  final Widget child;

  const WeatherScene({super.key, this.current, required this.child});

  @override
  State<WeatherScene> createState() => _WeatherSceneState();
}

class _WeatherSceneState extends State<WeatherScene>
    with SingleTickerProviderStateMixin {
  static const Duration _period = Duration(seconds: 30);

  late final AnimationController _controller;
  late final _SceneData _data;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _period);
    _data = _SceneData.generate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0.15;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final HourlyItemModel? current = widget.current;
    final WeatherFamily family = weatherFamilyOf(current?.condition.code ?? '');
    final bool isDay = current?.isDay ?? true;
    // Trời ít mây: nền trời quang + mặt trời + mây mềm (giống Figma Dự báo).
    final bool partly = current?.condition.code == 'PARTLY_CLOUDY';
    final List<Color> gradient = partly
        ? weatherGradientOf(weatherPhaseOf(current))
        : weatherGradientFor(current);

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: gradient,
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _ScenePainter(
                  family: family,
                  isDay: isDay,
                  partly: partly,
                  data: _data,
                  animation: _controller,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Blob {
  final double dx, dy, r;
  const _Blob(this.dx, this.dy, this.r);
}

class _Cloud {
  final double x, y, scale, speed, alpha;
  final List<_Blob> blobs;
  const _Cloud(this.x, this.y, this.scale, this.speed, this.alpha, this.blobs);
}

class _Drop {
  final double x, phase, speed, length, alpha;
  const _Drop(this.x, this.phase, this.speed, this.length, this.alpha);
}

class _Flake {
  final double x, phase, speed, radius, sway, freq;
  const _Flake(
    this.x,
    this.phase,
    this.speed,
    this.radius,
    this.sway,
    this.freq,
  );
}

class _Star {
  final double x, y, phase, radius, freq;
  const _Star(this.x, this.y, this.phase, this.radius, this.freq);
}

class _FogBand {
  final double y, phase, speed, height, alpha;
  const _FogBand(this.y, this.phase, this.speed, this.height, this.alpha);
}

class _SceneData {
  final List<_Cloud> clouds;
  final List<_Cloud> stormClouds;
  final List<_Drop> drops;
  final List<_Flake> flakes;
  final List<_Star> stars;
  final List<_FogBand> fog;
  final List<Offset> bolt;

  const _SceneData({
    required this.clouds,
    required this.stormClouds,
    required this.drops,
    required this.flakes,
    required this.stars,
    required this.fog,
    required this.bolt,
  });

  factory _SceneData.generate() {
    final math.Random rnd = math.Random(20240824);
    double r() => rnd.nextDouble();
    int cycles(int max) => 1 + rnd.nextInt(max);

    const List<_Blob> shape = [
      _Blob(-1.15, 0.06, 0.6),
      _Blob(-0.42, -0.08, 0.9),
      _Blob(0.4, -0.05, 0.8),
      _Blob(1.15, 0.09, 0.55),
    ];

    final List<_Cloud> clouds = <_Cloud>[];
    for (int i = 0; i < 3; i++) {
      final bool back = i == 0;
      clouds.add(
        _Cloud(
          r(),
          back ? (0.14 + r() * 0.10) : (0.22 + r() * 0.22),
          back ? (0.7 + r() * 0.3) : (0.62 + r() * 0.3),
          1.0,
          back ? (0.10 + r() * 0.06) : (0.16 + r() * 0.10),
          shape,
        ),
      );
    }

    final List<_Cloud> stormClouds = <_Cloud>[];
    for (int i = 0; i < 8; i++) {
      final bool back = i < 4;
      stormClouds.add(
        _Cloud(
          r(),
          back ? (0.05 + r() * 0.20) : (0.14 + r() * 0.34),
          back ? (1.0 + r() * 0.7) : (0.62 + r() * 0.45),
          back ? 1.0 : cycles(2) * 1.0,
          back ? (0.40 + r() * 0.18) : (0.6 + r() * 0.22),
          shape,
        ),
      );
    }

    final List<Offset> bolt = <Offset>[];
    double bx = 0.62, by = 0.05;
    while (by < 0.42) {
      bolt.add(Offset(bx, by));
      bx += (r() - 0.5) * 0.07;
      by += 0.045 + r() * 0.02;
    }

    return _SceneData(
      clouds: clouds,
      stormClouds: stormClouds,
      drops: List.generate(
        90,
        (_) => _Drop(r(), r(), 24 + r() * 10, 12 + r() * 16, 0.16 + r() * 0.24),
      ),
      flakes: List.generate(
        70,
        (_) => _Flake(r(), r(), 4 + r() * 3, 1.2 + r() * 2.2, 6 + r() * 14,
            cycles(6) * 1.0),
      ),
      stars: List.generate(
        80,
        (_) => _Star(r(), r() * 0.72, r() * 2 * math.pi, 0.5 + r() * 1.7,
            (2 + rnd.nextInt(5)) * 1.0),
      ),
      fog: List.generate(
        7,
        (_) => _FogBand(0.1 + r() * 0.85, r(), cycles(2) * 1.0, 110 + r() * 150,
            0.10 + r() * 0.16),
      ),
      bolt: bolt,
    );
  }
}

class _ScenePainter extends CustomPainter {
  final WeatherFamily family;
  final bool isDay;
  final bool partly;
  final _SceneData data;
  final Animation<double> animation;

  _ScenePainter({
    required this.family,
    required this.isDay,
    required this.partly,
    required this.data,
    required this.animation,
  }) : super(repaint: animation);

  /// Mây dày ban ngày nhạt bớt để chữ trắng phía trên vẫn đọc rõ.
  double get _stormBoost => isDay ? 0.55 : 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = animation.value;
    if (isDay) _paintDecor(canvas, size);
    switch (family) {
      case WeatherFamily.clear:
        if (isDay) {
          // Mặt trời phía sau, mây mềm trôi phía trước (thứ tự lớp như Figma).
          _paintSun(canvas, size, t);
          _paintClouds(canvas, size, t, data.clouds, thin: 0.45, boost: 2.6);
        } else {
          _paintStars(canvas, size, t);
          _paintShootingStars(canvas, size, t);
          _paintMoon(canvas, size);
          _paintClouds(canvas, size, t, data.clouds, faint: true, thin: 0.3);
        }
        break;
      case WeatherFamily.cloudy:
        if (partly && isDay) {
          _paintSun(canvas, size, t, strength: 0.85);
          _paintClouds(canvas, size, t, data.clouds, thin: 0.45, boost: 2.4);
        } else {
          _paintClouds(canvas, size, t, data.stormClouds, boost: _stormBoost);
        }
        break;
      case WeatherFamily.rain:
        _paintClouds(canvas, size, t, data.stormClouds, boost: _stormBoost);
        _paintRain(canvas, size, t);
        break;
      case WeatherFamily.thunder:
        _paintClouds(canvas, size, t, data.stormClouds, boost: _stormBoost);
        _paintRain(canvas, size, t);
        _paintLightning(canvas, size, t);
        break;
      case WeatherFamily.fog:
        _paintFog(canvas, size, t);
        _paintClouds(canvas, size, t, data.stormClouds, faint: true);
        break;
      case WeatherFamily.snow:
        _paintClouds(canvas, size, t, data.stormClouds, boost: _stormBoost);
        _paintSnow(canvas, size, t);
        break;
    }
    // Ban ngày không tối góc (Figma); ban đêm giữ để sao / trăng nổi hơn.
    if (!isDay) _paintVignette(canvas, size);
  }

  /// Ba vòng sáng mờ trang trí (trắng 5-8%), vị trí theo khung Figma 393x852.
  void _paintDecor(Canvas canvas, Size size) {
    const List<List<double>> rings = [
      [0.903, 0.059, 0.356, 0.08],
      [0.076, 0.775, 0.254, 0.06],
      [0.840, 0.722, 0.191, 0.05],
    ];
    final Paint paint = Paint();
    for (final List<double> r in rings) {
      paint.color = ColorApp.weatherStar.withValues(alpha: r[3]);
      canvas.drawCircle(Offset(r[0] * size.width, r[1] * size.height),
          r[2] * size.width, paint);
    }
  }

  void _paintSun(Canvas canvas, Size size, double t, {double strength = 1}) {
    final Offset center = Offset(size.width * 0.80, size.height * 0.146);
    final double pulse = 0.98 + 0.02 * math.sin(t * 2 * math.pi);

    final double glowR = size.width * 0.62 * pulse;
    canvas.drawCircle(
      center,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            ColorApp.weatherSun.withValues(alpha: 0.5 * strength),
            ColorApp.weatherSun.withValues(alpha: 0.26 * strength),
            ColorApp.weatherSun.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.38, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: glowR)),
    );

    canvas.drawCircle(
      center,
      size.width * 0.1 * pulse,
      Paint()
        ..color = ColorApp.weatherSunCore.withValues(alpha: 0.95 * strength)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  void _paintStars(Canvas canvas, Size size, double t) {
    final Paint paint = Paint()..color = ColorApp.weatherStar;
    for (final _Star star in data.stars) {
      final double wave =
          0.5 + 0.5 * math.sin(t * 2 * math.pi * star.freq + star.phase);
      final Offset center = Offset(star.x * size.width, star.y * size.height);
      paint.color = ColorApp.weatherStar.withValues(alpha: 0.3 + 0.7 * wave);
      canvas.drawCircle(center, star.radius, paint);
      if (star.radius > 1.7) {
        canvas.drawCircle(
          center,
          star.radius * 3,
          Paint()
            ..color = ColorApp.weatherStar
                .withValues(alpha: 0.10 * (0.4 + 0.6 * wave)),
        );
      }
    }
  }

  void _paintShootingStars(Canvas canvas, Size size, double t) {
    const List<List<double>> shots = [
      [0.18, 0.14, 0.85],
      [0.66, 0.30, 0.7],
    ];
    const double dur = 0.06;
    for (final List<double> shot in shots) {
      final double local = t - shot[0];
      if (local < 0 || local > dur) continue;
      final double p = local / dur;
      final double x = shot[2] * size.width + p * size.width * 0.32;
      final double y = shot[1] * size.height + p * size.height * 0.11;
      final double tail = 70 * (1 - p) + 16;
      final double dx = tail * 0.32;
      final Paint paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            ColorApp.weatherStar.withValues(alpha: 0.8 * (1 - p)),
            ColorApp.weatherStar.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(x - tail, y - dx, tail, dx * 2))
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, y), Offset(x - tail, y - dx), paint);
    }
  }

  void _paintMoon(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.78, size.height * 0.14);
    final double radius = size.width * 0.1;
    canvas.drawCircle(
      center,
      radius * 2.4,
      Paint()
        ..shader = RadialGradient(
          colors: [
            ColorApp.weatherMoon.withValues(alpha: 0.16),
            ColorApp.weatherMoon.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 2.4)),
    );
    canvas.saveLayer(
      Rect.fromCircle(center: center, radius: radius * 1.9),
      Paint(),
    );
    canvas.drawCircle(center, radius,
        Paint()..color = ColorApp.weatherMoon.withValues(alpha: 0.96));
    canvas.drawCircle(
      center.translate(radius * 0.52, -radius * 0.16),
      radius * 0.94,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();
  }

  void _paintClouds(
    Canvas canvas,
    Size size,
    double t,
    List<_Cloud> clouds, {
    bool faint = false,
    double thin = 0.7,
    double boost = 1,
  }) {
    final Color base =
        isDay ? ColorApp.weatherCloud : ColorApp.weatherCloudNight;
    const double wrap = 1.2;
    for (final _Cloud cloud in clouds) {
      final double cx = ((cloud.x + t * cloud.speed) % wrap - 0.1) * size.width;
      final double cy = cloud.y * size.height;
      final double unit = 58 * cloud.scale;
      final double alpha =
          (cloud.alpha * boost * (faint ? 0.6 : 1.0)).clamp(0.0, 1.0);
      // Ban ngày: mây mềm như Figma (layer blur 18 ~ sigma 9); đêm giữ nét hơn.
      final MaskFilter soft = MaskFilter.blur(
        BlurStyle.normal,
        isDay ? 9.0 : 6.0 * cloud.scale,
      );

      final Paint paint = Paint()
        ..color = base.withValues(alpha: alpha)
        ..maskFilter = soft;
      for (final _Blob blob in cloud.blobs) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(
              cx + blob.dx * unit,
              cy + blob.dy * unit * thin,
            ),
            width: 2 * blob.r * unit,
            height: 2 * blob.r * unit * thin,
          ),
          paint,
        );
      }

      if (isDay) continue;
      final _Blob top = cloud.blobs[1];
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            cx + top.dx * unit,
            cy + (top.dy * thin - 0.14) * unit,
          ),
          width: 2 * top.r * unit * 0.9,
          height: 2 * top.r * unit * thin * 0.9,
        ),
        Paint()
          ..color = ColorApp.weatherStar
              .withValues(alpha: (alpha + 0.22).clamp(0.0, 1.0))
          ..maskFilter = soft,
      );
    }
  }

  void _paintRain(Canvas canvas, Size size, double t) {
    final Paint paint = Paint()
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final _Drop drop in data.drops) {
      final double y =
          ((t * drop.speed + drop.phase) % 1.0) * (size.height + 44) - 22;
      final double x = drop.x * size.width;
      paint.color = ColorApp.weatherStar.withValues(alpha: drop.alpha);
      canvas.drawLine(Offset(x, y), Offset(x - 2.6, y + drop.length), paint);
    }
  }

  void _paintSnow(Canvas canvas, Size size, double t) {
    final Paint paint = Paint();
    for (final _Flake flake in data.flakes) {
      final double y =
          ((t * flake.speed + flake.phase) % 1.0) * (size.height + 20) - 10;
      final double x = flake.x * size.width +
          math.sin(t * 2 * math.pi * flake.freq + flake.phase * 6.28) *
              flake.sway;
      paint.color = ColorApp.weatherStar.withValues(alpha: 0.9);
      canvas.drawCircle(Offset(x, y), flake.radius, paint);
    }
  }

  void _paintFog(Canvas canvas, Size size, double t) {
    final Paint paint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    for (final _FogBand band in data.fog) {
      final double x = ((band.phase + t * band.speed) % 1.2 - 0.1) * size.width;
      paint.color = ColorApp.weatherStar.withValues(alpha: band.alpha);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, band.y * size.height),
          width: size.width * 1.15,
          height: band.height,
        ),
        paint,
      );
    }
  }

  void _paintLightning(Canvas canvas, Size size, double t) {
    double flash = 0;
    for (final double spike in const [0.02, 0.3, 0.34, 0.66]) {
      final double d = (t - spike) / 0.018;
      flash = math.max(flash, math.exp(-d * d));
    }
    if (flash <= 0.01) return;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = ColorApp.weatherStar.withValues(alpha: 0.34 * flash),
    );

    final double d = (t - 0.3) / 0.025;
    final double boltGlow = math.exp(-d * d);
    if (boltGlow > 0.2) {
      final Path path = Path();
      for (int i = 0; i < data.bolt.length; i++) {
        final Offset p = data.bolt[i];
        final Offset point = Offset(p.dx * size.width, p.dy * size.height);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      final Paint boltPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = ColorApp.weatherStar.withValues(alpha: 0.95 * boltGlow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawPath(path, boltPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    final double alpha = isDay ? 0.16 : 0.34;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.92,
          colors: [
            ColorApp.weatherVignette.withValues(alpha: 0.0),
            ColorApp.weatherVignette.withValues(alpha: alpha),
          ],
          stops: const [0.55, 1.0],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) {
    return oldDelegate.family != family ||
        oldDelegate.isDay != isDay ||
        oldDelegate.partly != partly;
  }
}
