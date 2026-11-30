import 'dart:math' as math;

import 'package:datn_utilities/index.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../model/forecast_model.dart';
import '../model/weather_scene_spec.dart';

/// Nền trời động, dựng lại từ `WeatherSky` ở web: gradient + ba lớp mây PNG
/// trôi chậm (xa / giữa / gần), mặt trời hoặc mặt trăng, sương, mưa, sấm chớp.
class WeatherScene extends StatefulWidget {
  final HourlyItemModel? current;

  /// Ghi đè kiểu nền (xem thử); mặc định suy ra từ [current].
  final WeatherSceneSpec? spec;

  /// Tắt để nền đứng yên (không chạy animation nào).
  final bool animate;
  final Widget child;

  const WeatherScene({
    super.key,
    this.current,
    this.spec,
    this.animate = true,
    required this.child,
  });

  @override
  State<WeatherScene> createState() => _WeatherSceneState();
}

class _WeatherSceneState extends State<WeatherScene>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _clock = ValueNotifier<double>(0);
  late final Ticker _ticker;
  late final _Extras _extras;
  double _last = 0;
  double _frame = 1 / 10;

  @override
  void initState() {
    super.initState();
    _extras = _Extras.generate();
    _ticker = createTicker((Duration d) {
      final double secs = d.inMicroseconds / 1e6;
      if (secs - _last < _frame) return;
      _last = secs;
      _clock.value = secs;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || MediaQuery.of(context).disableAnimations) {
      _ticker.stop();
      _clock.value = 20;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(covariant WeatherScene old) {
    super.didUpdateWidget(old);
    if (old.animate != widget.animate) didChangeDependencies();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PersonalPreferences.watch(context);
    final WeatherSceneSpec spec = widget.spec ?? sceneSpecOf(widget.current);
    final _Look look = _Look.of(spec);
    // Chỉ mưa / tuyết cần mượt; mây trôi rất chậm nên 15 khung/giây là đủ và nhẹ máy hơn.
    _frame = (look.rain != null || look.snow) ? 1 / 24 : 1 / 10;

    return SizedBox.expand(
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(child: _Backdrop(look: look)),
            if (look.sun) Positioned.fill(child: _SunLayer(look: look)),
            for (final _CloudSpec c in look.cloudLayers)
              Positioned.fill(
                child: _CloudLayer(look: look, layer: c, clock: _clock),
              ),
            if (look.mist)
              Positioned.fill(child: _MistLayer(look: look, clock: _clock)),
            if (look.lightning != 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _LightningPainter(
                      strong: look.lightning == 2,
                      clock: _clock,
                    ),
                  ),
                ),
              ),
            if (look.rain != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _RainPainter(rain: look.rain!, clock: _clock),
                    ),
                  ),
                ),
              ),
            if (look.stars || look.snow)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _ExtrasPainter(
                        extras: _extras,
                        stars: look.stars,
                        snow: look.snow,
                        clock: _clock,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned.fill(child: _Haze(look: look)),
            // Tách nội dung khỏi nền động: nền vẽ lại không kéo theo cả danh sách.
            RepaintBoundary(child: widget.child),
          ],
        ),
      ),
    );
  }
}

Color _alpha(Color c, int a) => c.withValues(alpha: a / 255);

class _Rain {
  final double density, speed, length, alpha;
  final int min, max;
  const _Rain(
      this.density, this.min, this.max, this.speed, this.length, this.alpha);
}

const _Rain _lightRain = _Rain(0.00004, 14, 36, 380, 11, 0.38);
const _Rain _stormRain = _Rain(0.0005, 120, 380, 920, 28, 0.42);
const _Rain _heavyRain = _Rain(0.0003, 80, 260, 740, 24, 0.3);

class _CloudSpec {
  final double top;
  final double opacityFactor;
  final double? opacityFixed;
  final double scale;
  final double delay;
  final int drift;
  const _CloudSpec({
    required this.top,
    required this.drift,
    required this.delay,
    this.opacityFactor = 1,
    this.opacityFixed,
    this.scale = 1,
  });
}

/// Toàn bộ thông số hiển thị của một kiểu nền (tương ứng CSS `weather-sky--*`).
class _Look {
  final WeatherSceneSpec spec;
  final List<Color> colors;
  final List<double> stops;
  final List<Color>? glow;
  final Offset glowAt;
  final List<double> glowStops;
  final String clouds;
  final bool sun, mist, snow, stars, night;
  final _Rain? rain;
  final int lightning;
  final double cloudOpacity, brightness, mistOpacity;
  final List<_CloudSpec> cloudLayers;

  const _Look({
    required this.spec,
    required this.colors,
    required this.stops,
    required this.glow,
    required this.glowAt,
    required this.glowStops,
    required this.clouds,
    required this.sun,
    required this.mist,
    required this.snow,
    required this.stars,
    required this.night,
    required this.rain,
    required this.lightning,
    required this.cloudOpacity,
    required this.brightness,
    required this.mistOpacity,
    required this.cloudLayers,
  });

  static const String _dir = 'assets/weather';

  /// Trời quang chỉ còn dải mây xa mờ; ít mây bỏ lớp gần nên thưa hơn.
  static List<_CloudSpec> _layers(
      CloudCover cover, List<int> drift, bool storm) {
    final _CloudSpec far = _CloudSpec(
      top: -0.22,
      drift: drift[0],
      delay: 75,
      opacityFactor: cover == CloudCover.clear ? 0.5 : 0.42,
      opacityFixed: storm ? 0.85 : null,
      scale: 0.72,
    );
    final _CloudSpec middle = _CloudSpec(
        top: -0.02,
        drift: drift[1],
        delay: 45,
        opacityFactor: cover == CloudCover.few ? 0.8 : 1);
    final _CloudSpec near =
        _CloudSpec(top: 0.35, drift: drift[2], delay: 18, opacityFactor: 0.85);
    switch (cover) {
      case CloudCover.clear:
        return [far];
      case CloudCover.few:
        return [far, middle];
      case CloudCover.many:
        return [far, middle, near];
    }
  }

  factory _Look.of(WeatherSceneSpec spec) {
    final bool night = spec.night;
    List<Color> colors;
    List<double> stops = const [0, 0.5, 1];
    List<Color>? glow;
    Offset glowAt = Offset.zero;
    List<double> glowStops = const [0, 0.23, 0.6];
    String clouds = 'cloud-bank-realistic';
    bool sun = false, mist = false, snow = false;
    _Rain? rain;
    int lightning = 0;
    double opacity = 0.78, brightness = 1, mistOpacity = 0.35;
    List<int> drift = const [240, 150, 100];

    switch (spec.kind) {
      case WeatherSceneKind.sky:
        sun = true;
        if (spec.cloudy) {
          colors = [
            ColorApp.skyCloudyTop,
            ColorApp.skyCloudyMid,
            ColorApp.skyCloudyBottom
          ];
          stops = const [0, 0.52, 1];
          opacity = 1;
        } else {
          colors = [
            ColorApp.skyDayTop,
            ColorApp.skyDayA,
            ColorApp.skyDayB,
            ColorApp.skyDayBottom
          ];
          stops = const [0, 0.36, 0.72, 1];
        }
        break;
      case WeatherSceneKind.sunrise:
        sun = true;
        clouds = 'sunrise-clouds';
        colors = [
          ColorApp.skySunriseTop,
          ColorApp.skySunriseMid,
          ColorApp.skySunriseBottom
        ];
        stops = const [0, 0.55, 1];
        glow = [
          ColorApp.skySunriseGlowA,
          ColorApp.skySunriseGlowB,
          _alpha(ColorApp.skySunriseGlowB, 0)
        ];
        glowAt = const Offset(0.78, 0.92);
        glowStops = const [0, 0.23, 0.6];
        opacity = 0.95;
        break;
      case WeatherSceneKind.sunset:
        sun = true;
        clouds = 'sunset-clouds';
        colors = [
          ColorApp.skySunsetTop,
          ColorApp.skySunsetMid,
          ColorApp.skySunsetBottom
        ];
        stops = const [0, 0.52, 1];
        glow = [
          ColorApp.skySunsetGlowA,
          ColorApp.skySunsetGlowB,
          _alpha(ColorApp.skySunsetGlowB, 0)
        ];
        glowAt = const Offset(0.78, 0.96);
        glowStops = const [0, 0.27, 0.64];
        opacity = 1;
        break;
      case WeatherSceneKind.fog:
        clouds = 'fog-bank';
        mist = true;
        mistOpacity = 0.95;
        colors = [
          ColorApp.skyFogTop,
          ColorApp.skyFogMid,
          ColorApp.skyFogBottom
        ];
        stops = const [0, 0.55, 1];
        opacity = 0.9;
        drift = const [150, 90, 60];
        break;
      case WeatherSceneKind.lightRain:
        clouds = 'rain-clouds';
        rain = _lightRain;
        colors = [
          ColorApp.skyLightRainTop,
          ColorApp.skyLightRainMid,
          ColorApp.skyLightRainBottom
        ];
        stops = const [0, 0.62, 1];
        opacity = 1;
        drift = const [180, 110, 75];
        break;
      case WeatherSceneKind.heavyRain:
        clouds = 'rain-clouds';
        rain = _heavyRain;
        mist = true;
        colors = [
          ColorApp.skyHeavyRainTop,
          ColorApp.skyHeavyRainMid,
          ColorApp.skyHeavyRainBottom
        ];
        stops = const [0, 0.6, 1];
        opacity = 1;
        brightness = 0.75;
        drift = const [145, 90, 60];
        break;
      case WeatherSceneKind.thunderStorms:
      case WeatherSceneKind.lightningStorms:
        clouds = 'storm-clouds';
        final bool severe = spec.kind == WeatherSceneKind.lightningStorms;
        rain = severe ? _stormRain : _heavyRain;
        mist = true;
        brightness = severe ? 0.8 : 1;
        lightning = severe ? 2 : 1;
        colors = [
          ColorApp.skyStormTop,
          ColorApp.skyStormMid,
          ColorApp.skyStormBottom
        ];
        stops = const [0, 0.55, 1];
        opacity = 1;
        drift = const [125, 80, 55];
        break;
      case WeatherSceneKind.snow:
        clouds = 'rain-clouds';
        snow = true;
        colors = [
          ColorApp.skyCloudyTop,
          ColorApp.skyCloudyMid,
          ColorApp.skyCloudyBottom
        ];
        stops = const [0, 0.52, 1];
        opacity = 1;
        drift = const [180, 110, 75];
        break;
    }

    if (night) {
      colors = [
        ColorApp.skyNightTop,
        ColorApp.skyNightMid,
        ColorApp.skyNightBottom
      ];
      stops = const [0, 0.55, 1];
      glow = null;
      opacity = 0.45;
      brightness = 0.55;
      mistOpacity *= 0.35;
    }

    final bool storm = spec.kind == WeatherSceneKind.heavyRain ||
        spec.kind == WeatherSceneKind.thunderStorms ||
        spec.kind == WeatherSceneKind.lightningStorms;

    return _Look(
      spec: spec,
      colors: colors,
      stops: stops,
      glow: glow,
      glowAt: glowAt,
      glowStops: glowStops,
      clouds: '$_dir/$clouds.webp',
      sun: sun,
      mist: mist,
      snow: snow,
      stars: night && spec.kind == WeatherSceneKind.sky && !spec.cloudy,
      night: night,
      rain: rain,
      lightning: lightning,
      cloudOpacity: opacity,
      brightness: brightness,
      mistOpacity: mistOpacity,
      cloudLayers: _layers(spec.cover, drift, storm),
    );
  }
}

class _Backdrop extends StatelessWidget {
  final _Look look;
  const _Backdrop({required this.look});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: look.colors,
                stops: look.stops,
              ),
            ),
          ),
          if (look.glow != null)
            CustomPaint(
              painter: _EllipsePainter(
                at: look.glowAt,
                colors: look.glow!,
                stops: look.glowStops,
              ),
            ),
        ],
      ),
    );
  }
}

/// Gradient elip kiểu CSS `radial-gradient(ellipse at X Y, ...)` (farthest-corner).
class _EllipsePainter extends CustomPainter {
  final Offset at;
  final List<Color> colors;
  final List<double> stops;
  final ValueListenable<double>? clock;
  final double Function(double t)? alphaAt;

  _EllipsePainter({
    required this.at,
    required this.colors,
    required this.stops,
    this.clock,
    this.alphaAt,
  }) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final double k = alphaAt == null ? 1 : alphaAt!(clock!.value);
    if (k <= 0.003) return;
    final Offset c = Offset(at.dx * size.width, at.dy * size.height);
    final double rx = math.max(c.dx, size.width - c.dx) * math.sqrt2;
    // Tỉ lệ elip cố định (màn rộng của web ~0,66): màn dọc không bị kéo thành dải đứng.
    final double ry = rx * 0.66;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(1, ry / rx);
    final Rect box = Rect.fromCircle(center: Offset.zero, radius: rx);
    canvas.drawRect(
      box,
      Paint()
        ..shader = RadialGradient(
          colors: [for (final Color e in colors) e.withValues(alpha: e.a * k)],
          stops: stops,
        ).createShader(box),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EllipsePainter old) =>
      old.at != at || old.colors != colors || old.stops != stops;
}

class _SunLayer extends StatelessWidget {
  final _Look look;
  const _SunLayer({required this.look});

  @override
  Widget build(BuildContext context) {
    final WeatherSceneSpec s = look.spec;
    final bool horizon =
        s.kind == WeatherSceneKind.sunrise || s.kind == WeatherSceneKind.sunset;
    final bool night = look.night;

    final Widget light = Opacity(
      opacity: night ? 0.12 : 1,
      child: CustomPaint(
        painter: horizon
            ? _EllipsePainter(
                at: const Offset(0.78, 0.87),
                colors: [
                  _alpha(ColorApp.skyHorizonOrb, 0x73),
                  _alpha(ColorApp.skyHorizonGlow2, 0x1a),
                  _alpha(ColorApp.skyHorizonGlow2, 0),
                ],
                stops: const [0, 0.30, 0.65],
              )
            : _EllipsePainter(
                at: const Offset(0.78, 0.12),
                colors: [
                  _alpha(ColorApp.skySunLight, 0xc4),
                  _alpha(ColorApp.skySunLight, 0x24),
                  _alpha(ColorApp.skySunLight, 0),
                ],
                stops: const [0, 0.24, 0.56],
              ),
      ),
    );

    final double size = night ? 40 : 30;
    final Color orbColor = night
        ? ColorApp.skyMoonOrb
        : horizon
            ? ColorApp.skyHorizonOrb
            : ColorApp.skySunOrb;
    final List<BoxShadow> shadows = night
        ? [
            BoxShadow(
                color: _alpha(ColorApp.skyMoonGlow, 0x33),
                blurRadius: 28,
                spreadRadius: 8),
          ]
        : horizon
            ? [
                BoxShadow(
                    color: _alpha(ColorApp.skyHorizonGlow, 0xa6),
                    blurRadius: 30,
                    spreadRadius: 18),
                BoxShadow(
                    color: _alpha(ColorApp.skyHorizonGlow2, 0x55),
                    blurRadius: 100,
                    spreadRadius: 55),
              ]
            : [
                BoxShadow(
                    color: _alpha(ColorApp.skySunLight, 0xc4),
                    blurRadius: 25,
                    spreadRadius: 12),
                BoxShadow(
                    color: _alpha(ColorApp.skySunLight, 0x66),
                    blurRadius: 75,
                    spreadRadius: 36),
                BoxShadow(
                    color: _alpha(ColorApp.skySunLight, 0x26),
                    blurRadius: 160,
                    spreadRadius: 85),
              ];
    final double orbOpacity =
        (!night && s.cloudy && s.kind == WeatherSceneKind.sky) ? 0.18 : 1;

    return LayoutBuilder(
      builder: (_, c) {
        final double top = horizon
            ? c.maxHeight *
                    (1 - (s.kind == WeatherSceneKind.sunset ? 0.08 : 0.14)) -
                size
            : c.maxHeight * 0.10;
        return RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              light,
              Positioned(
                top: top - 170,
                right: c.maxWidth * (horizon ? 0.20 : 0.21) - 170,
                child: Opacity(
                  opacity: orbOpacity,
                  child: CustomPaint(
                    size: Size(size + 340, size + 340),
                    painter: _OrbPainter(
                      core: orbColor,
                      radius: size / 2,
                      glows: shadows,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Mặt trời / trăng: lõi + các vầng sáng bằng gradient xuyên tâm (thay cho
/// box-shadow blur lớn của web vốn rất nặng khi dựng lại).
class _OrbPainter extends CustomPainter {
  final Color core;
  final double radius;
  final List<BoxShadow> glows;

  const _OrbPainter({
    required this.core,
    required this.radius,
    required this.glows,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    for (final BoxShadow g in glows.reversed) {
      final double inner = radius + g.spreadRadius;
      final double outer = inner + g.blurRadius;
      canvas.drawCircle(
        c,
        outer,
        Paint()
          ..shader = RadialGradient(
            colors: [g.color, g.color, g.color.withValues(alpha: 0)],
            stops: [0, (inner / outer) * 0.7, 1],
          ).createShader(Rect.fromCircle(center: c, radius: outer)),
      );
    }
    canvas.drawCircle(c, radius, Paint()..color = core);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) =>
      old.core != core || old.radius != radius || old.glows != glows;
}

/// Một dải mây gồm hai bản ảnh nối tiếp, trôi liền mạch (như `weather-sky-drift`).
class _CloudLayer extends StatelessWidget {
  final _Look look;
  final _CloudSpec layer;
  final ValueListenable<double> clock;

  const _CloudLayer({
    required this.look,
    required this.layer,
    required this.clock,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final double w = math.max(c.maxWidth * 2, 1600);
        final double h = c.maxHeight;
        final double span = w / 2;
        final double opacity =
            (layer.opacityFixed ?? look.cloudOpacity * layer.opacityFactor)
                .clamp(0.0, 1.0);
        final double b = look.brightness;

        // Mép mỗi bản ảnh đã được làm mờ sẵn trong file, nên chỉ cần vẽ ảnh:
        // không mask / blur / layer đệm (nặng GPU) mỗi khung hình.
        Widget image() => SizedBox(
              width: span,
              height: h,
              child: Center(
                child: SizedBox(
                  width: span * layer.scale,
                  child: Image.asset(
                    look.clouds,
                    package: AppSvgs.package,
                    fit: BoxFit.fitWidth,
                    opacity: AlwaysStoppedAnimation<double>(opacity),
                    color: b < 1
                        ? ColorApp.weatherVignette.withValues(alpha: 1 - b)
                        : null,
                    colorBlendMode: BlendMode.srcATop,
                    filterQuality: FilterQuality.low,
                    gaplessPlayback: true,
                  ),
                ),
              ),
            );

        final Widget strip = Row(children: [image(), image()]);

        return AnimatedBuilder(
          animation: clock,
          child: strip,
          builder: (_, child) {
            final double p = ((clock.value + layer.delay) / layer.drift) % 1.0;
            return Transform.translate(
              offset: Offset(-0.5 * w * (1 - p), layer.top * h),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: w,
                maxWidth: w,
                minHeight: h,
                maxHeight: h,
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}

class _MistLayer extends StatelessWidget {
  final _Look look;
  final ValueListenable<double> clock;
  const _MistLayer({required this.look, required this.clock});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, c) {
        final double w = c.maxWidth, h = c.maxHeight;
        Widget band({
          required Rect rect,
          required double opacity,
          required double period,
          required double delay,
          required bool reverse,
        }) {
          return AnimatedBuilder(
            animation: clock,
            child: Image.asset(
              'assets/weather/fog-bank.webp',
              package: AppSvgs.package,
              fit: BoxFit.cover,
              width: rect.width,
              height: rect.height,
              opacity: AlwaysStoppedAnimation<double>(opacity.clamp(0.0, 1.0)),
              filterQuality: FilterQuality.low,
            ),
            builder: (_, child) {
              double u = ((clock.value + delay) / period) % 2.0;
              if (u > 1) u = 2 - u;
              if (reverse) u = 1 - u;
              final double e = Curves.easeInOut.transform(u);
              final double dx = (-0.07 + 0.14 * e) * rect.width;
              final double dy = (0.02 - 0.04 * e) * rect.height;
              return Positioned(
                left: rect.left + dx,
                top: rect.top + dy,
                width: rect.width,
                height: rect.height,
                child: child!,
              );
            },
          );
        }

        return IgnorePointer(
          child: Opacity(
            opacity: look.night ? 0.35 : 1,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                band(
                  rect: Rect.fromLTWH(-0.25 * w, 0.15 * h, 1.5 * w, 1.1 * h),
                  opacity: look.mistOpacity / (look.night ? 0.35 : 1),
                  period: 32,
                  delay: 0,
                  reverse: false,
                ),
                band(
                  rect: Rect.fromLTWH(-0.3 * w, -0.1 * h, 1.6 * w, 1.1 * h),
                  opacity: look.mistOpacity == 0.95 ? 0.95 : 0.2,
                  period: 47,
                  delay: 23,
                  reverse: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LightningPainter extends CustomPainter {
  final bool strong;
  final ValueListenable<double> clock;

  _LightningPainter({required this.strong, required this.clock})
      : super(repaint: clock);

  static const List<List<double>> _keys = [
    [0, 0],
    [0.70, 0],
    [0.71, 0.5],
    [0.72, 0.12],
    [0.73, 0.65],
    [0.76, 0],
    [1, 0],
  ];

  // Dông thường: vài lần chớp xa, mờ (19 s/lần). Dông sét mạnh: chớp dồn dập
  // (6 s/lần), sáng cả bầu trời và có tia sét rõ.
  double _level(double t) {
    final double period = strong ? 6 : 19;
    final double p = (t % period) / period;
    for (int i = 1; i < _keys.length; i++) {
      if (p <= _keys[i][0]) {
        final List<double> a = _keys[i - 1], b = _keys[i];
        final double f = (p - a[0]) / (b[0] - a[0]);
        return a[1] + (b[1] - a[1]) * f;
      }
    }
    return 0;
  }

  void _paintBolt(Canvas canvas, Size size, int seed, double k) {
    final math.Random r = math.Random(seed);
    double x = size.width * (0.25 + r.nextDouble() * 0.55);
    double y = size.height * 0.04;
    final Path path = Path()..moveTo(x, y);
    final Path branch = Path();
    int step = 0;
    while (y < size.height * 0.5) {
      x += (r.nextDouble() - 0.5) * size.width * 0.12;
      y += size.height * (0.03 + r.nextDouble() * 0.025);
      path.lineTo(x, y);
      if (++step == 4) {
        branch.moveTo(x, y);
        branch.lineTo(x + size.width * 0.1, y + size.height * 0.07);
        branch.lineTo(x + size.width * 0.07, y + size.height * 0.12);
      }
    }
    final Paint glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..color = ColorApp.skyLightningSoft.withValues(alpha: 0.55 * k)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final Paint core = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = ColorApp.weatherStar.withValues(alpha: 0.95 * k);
    for (final Path pa in [path, branch]) {
      canvas.drawPath(pa, glow);
      canvas.drawPath(pa, core);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double t = clock.value;
    final double k = _level(t);
    if (k <= 0.003) return;
    if (strong) {
      // Chớp sáng toàn bầu trời.
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = ColorApp.skyLightningStrong.withValues(alpha: 0.38 * k),
      );
      if (k > 0.3) _paintBolt(canvas, size, (t / 6).floor(), k);
    }
    _EllipsePainter(
      at: strong ? const Offset(0.70, 0.24) : const Offset(0.74, 0.27),
      colors: strong
          ? [
              _alpha(ColorApp.skyLightningStrong, 0xd9),
              _alpha(ColorApp.skyLightningSoft, 0x66),
              _alpha(ColorApp.skyLightningSoft, 0),
            ]
          : [
              _alpha(ColorApp.skyLightning, 0xb3),
              _alpha(ColorApp.skyLightningSoft, 0x4d),
              _alpha(ColorApp.skyLightningSoft, 0),
            ],
      stops: strong ? const [0, 0.24, 0.72] : const [0, 0.18, 0.58],
      clock: clock,
      alphaAt: (_) => k,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _LightningPainter old) => old.strong != strong;
}

class _RainPainter extends CustomPainter {
  final _Rain rain;
  final ValueListenable<double> clock;
  Size? _size;
  List<List<double>> _drops = const [];

  _RainPainter({required this.rain, required this.clock})
      : super(repaint: clock);

  void _seed(Size size) {
    if (_size == size) return;
    _size = size;
    final int count = (size.width * size.height * rain.density)
        .round()
        .clamp(rain.min, rain.max);
    final math.Random r = math.Random(7);
    _drops = List.generate(
      count,
      (_) => [
        r.nextDouble() * (size.width + 180),
        r.nextDouble() * size.height,
        0.35 + r.nextDouble() * 0.65,
      ],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    _seed(size);
    final double t = clock.value;
    final double spanX = size.width + 220, spanY = size.height + 140;
    // Gom thành 2 đường vẽ (hạt gần dày, hạt xa mỏng) thay vì vẽ từng hạt riêng.
    final Path near = Path(), far = Path();
    for (final List<double> d in _drops) {
      final double depth = d[2];
      final double v = rain.speed * depth;
      final double x = ((d[0] - v * 0.16 * t) % spanX) - 40;
      final double y = ((d[1] + v * t) % spanY) - 100;
      final double len = rain.length * depth;
      (depth > 0.8 ? near : far)
        ..moveTo(x, y)
        ..lineTo(x - len * 0.16, y + len);
    }
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        far,
        paint
          ..strokeWidth = 0.65
          ..color = ColorApp.skyRain.withValues(alpha: rain.alpha * 0.6));
    canvas.drawPath(
        near,
        paint
          ..strokeWidth = 1.2
          ..color = ColorApp.skyRain.withValues(alpha: rain.alpha * 0.92));
  }

  @override
  bool shouldRepaint(covariant _RainPainter old) => old.rain != rain;
}

class _Haze extends StatelessWidget {
  final _Look look;
  const _Haze({required this.look});

  @override
  Widget build(BuildContext context) {
    final WeatherSceneKind k = look.spec.kind;
    final bool horizon =
        k == WeatherSceneKind.sunrise || k == WeatherSceneKind.sunset;
    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (horizon && !look.night)
              CustomPaint(
                painter: _EllipsePainter(
                  at: const Offset(0.76, 0.85),
                  colors: [
                    _alpha(ColorApp.skyHazeWarm, 0x1a),
                    _alpha(ColorApp.skyHazeWarm, 0),
                  ],
                  stops: const [0, 0.65],
                ),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: look.night
                        ? [
                            _alpha(ColorApp.skyHazeNight, 0),
                            _alpha(ColorApp.skyHazeNight, 0x55)
                          ]
                        : [
                            _alpha(ColorApp.skyHaze, 0),
                            _alpha(ColorApp.skyHaze, 0x4d)
                          ],
                    stops: [look.night ? 0.55 : 0.6, 1],
                  ),
                ),
              ),
            // Làm đậm nhẹ phần đáy để chữ trắng trên thẻ kính vẫn đọc rõ.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _alpha(ColorApp.skyScrim, 0),
                    _alpha(ColorApp.skyScrim, look.night ? 0x20 : 0x47),
                  ],
                  stops: const [0.3, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Star {
  final double x, y, phase, radius, freq;
  const _Star(this.x, this.y, this.phase, this.radius, this.freq);
}

class _Flake {
  final double x, phase, speed, radius, sway, freq;
  const _Flake(
      this.x, this.phase, this.speed, this.radius, this.sway, this.freq);
}

class _Extras {
  final List<_Star> stars;
  final List<_Flake> flakes;
  const _Extras(this.stars, this.flakes);

  factory _Extras.generate() {
    final math.Random rnd = math.Random(20240824);
    double r() => rnd.nextDouble();
    return _Extras(
      List.generate(
        80,
        (_) => _Star(r(), r() * 0.72, r() * 2 * math.pi, 0.5 + r() * 1.7,
            (2 + rnd.nextInt(5)) * 1.0),
      ),
      List.generate(
        70,
        (_) => _Flake(r(), r(), 4 + r() * 3, 1.2 + r() * 2.2, 6 + r() * 14,
            (1 + rnd.nextInt(6)) * 1.0),
      ),
    );
  }
}

/// Sao nhấp nháy (đêm quang) và tuyết rơi: hai hiệu ứng web không có.
class _ExtrasPainter extends CustomPainter {
  final _Extras extras;
  final bool stars, snow;
  final ValueListenable<double> clock;

  _ExtrasPainter({
    required this.extras,
    required this.stars,
    required this.snow,
    required this.clock,
  }) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final double t = clock.value / 30;
    final Paint paint = Paint();
    if (stars) {
      for (final _Star s in extras.stars) {
        final double wave =
            0.5 + 0.5 * math.sin(t * 2 * math.pi * s.freq + s.phase);
        paint.color = ColorApp.weatherStar.withValues(alpha: 0.3 + 0.7 * wave);
        canvas.drawCircle(
            Offset(s.x * size.width, s.y * size.height), s.radius, paint);
      }
    }
    if (snow) {
      paint.color = ColorApp.weatherStar.withValues(alpha: 0.9);
      for (final _Flake f in extras.flakes) {
        final double y =
            ((t * f.speed + f.phase) % 1.0) * (size.height + 20) - 10;
        final double x = f.x * size.width +
            math.sin(t * 2 * math.pi * f.freq + f.phase * 6.28) * f.sway;
        canvas.drawCircle(Offset(x, y), f.radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ExtrasPainter old) =>
      old.stars != stars || old.snow != snow;
}
