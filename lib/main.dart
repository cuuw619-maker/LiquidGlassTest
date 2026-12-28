import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

const _ink = Color(0xFF10131D);
const _muted = Color(0xFFB8C0D2);
const _glassChannel = MethodChannel('liquid_glass/controls');

const _scenePalettes = <List<Color>>[
  [Color(0xFF1A2541), Color(0xFF171B2B), Color(0xFF10131D)],
  [Color(0xFF48263D), Color(0xFF302137), Color(0xFF17131D)],
  [Color(0xFF123B52), Color(0xFF172C42), Color(0xFF101923)],
  [Color(0xFF34234F), Color(0xFF251E3B), Color(0xFF12131F)],
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LiquidGlassApp());
}

class LiquidGlassApp extends StatelessWidget {
  const LiquidGlassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Liquid Glass Lab',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _ink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9AABFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const GlassLabScreen(),
    );
  }
}

class GlassLabScreen extends StatefulWidget {
  const GlassLabScreen({super.key});

  @override
  State<GlassLabScreen> createState() => _GlassLabScreenState();
}

class _GlassLabScreenState extends State<GlassLabScreen> {
  final Set<int> _nativeViews = <int>{};
  double _refraction = 160;
  double _dispersion = 0.16;
  double _bevel = 48;
  double _blur = 0.045;
  double _saturation = 145;
  bool _sensor = true;
  bool _adaptive = true;
  bool _clearMaterial = false;
  int _scene = 0;

  Map<String, Object> get _parameters => {
        'refraction': _refraction,
        'dispersion': _dispersion,
        'bevel': _bevel,
        'blur': _blur,
        'saturation': _saturation,
        'sensor': _sensor,
        'adaptive': _adaptive,
        'material': _clearMaterial ? 'clear' : 'regular',
      };

  Future<void> _syncNativeViews() async {
    final ids = _nativeViews.toList(growable: false);
    for (final id in ids) {
      try {
        await _glassChannel.invokeMethod<bool>('update', {
          'viewId': id,
          ..._parameters,
        });
      } on PlatformException {
        // A platform view can be disposed while a slider is moving.
      }
    }
  }

  void _change(VoidCallback update) {
    setState(update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncNativeViews());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: _Backdrop(scene: _scene)),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _topBar(),
                      const SizedBox(height: 28),
                      _heading(),
                      const SizedBox(height: 22),
                      _heroCard(),
                      const SizedBox(height: 18),
                      _quickStats(),
                      const SizedBox(height: 24),
                      _sectionTitle('Оптическая лаборатория', 'LIVE CONTROLS'),
                      const SizedBox(height: 12),
                      _controlsCard(),
                      const SizedBox(height: 22),
                      _sectionTitle('Сцены', 'BACKDROP PRESETS'),
                      const SizedBox(height: 12),
                      _scenePicker(),
                      const SizedBox(height: 18),
                      _sectionTitle('Проверка материала', 'REAL ENGINE'),
                      const SizedBox(height: 12),
                      _materialCard(),
                      const SizedBox(height: 24),
                      const Center(
                        child: Text(
                          'POWERED BY QWEA0  ·  LIQUID GLASS 2.0',
                          style: TextStyle(
                            color: Color(0x88FFFFFF),
                            fontSize: 9,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: .13)),
          ),
          child: const Icon(Icons.blur_on_rounded, color: Colors.white),
        ),
        const SizedBox(width: 11),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LIQUID GLASS', style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5,
            )),
            Text('INTERACTIVE PLAYGROUND', style: TextStyle(
              fontSize: 9, color: _muted, letterSpacing: 1.1,
            )),
          ],
        ),
        const Spacer(),
        _glassPill(
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 7, color: Color(0xFF82F2C0)),
              SizedBox(width: 7),
              Text('ENGINE ON', style: TextStyle(
                fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: .8,
              )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Стекло, которое\nведёт себя как свет.',
          style: TextStyle(
            height: 1.08, fontSize: 31, fontWeight: FontWeight.w700,
            letterSpacing: -1.1,
          )),
        const SizedBox(height: 10),
        Text(
          'Исследуй преломление, цветовые края и отражения в настоящем времени.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: .68),
            fontSize: 13, height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _heroCard() {
    return SizedBox(
      height: 224,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _nativeGlass(radius: 30, keyName: 'hero'),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _tag('SDF REFRACTION'),
                    const Spacer(),
                    const Icon(Icons.open_in_full_rounded,
                      color: Colors.white70, size: 17),
                  ],
                ),
                const Spacer(),
                const Text('Pure optics.',
                  style: TextStyle(
                    fontSize: 29, fontWeight: FontWeight.w700,
                    letterSpacing: -.8,
                  )),
                const SizedBox(height: 5),
                Text('Сдвиг изображения по форме линзы',
                  style: TextStyle(
                    fontSize: 12, color: Colors.white.withValues(alpha: .75),
                  )),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _metric('REFRACTION', _refraction.toStringAsFixed(0)),
                    const SizedBox(width: 18),
                    _metric('DISPERSION', _dispersion.toStringAsFixed(2)),
                    const Spacer(),
                    const Icon(Icons.touch_app_rounded,
                      size: 19, color: Colors.white70),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStats() {
    return Row(
      children: [
        Expanded(child: _statCard(Icons.waves_rounded, 'SDF', 'Lens pipeline')),
        const SizedBox(width: 9),
        Expanded(child: _statCard(Icons.color_lens_outlined, 'RGB', 'Dispersion')),
        const SizedBox(width: 9),
        Expanded(child: _statCard(Icons.wb_twilight_rounded, 'GYRO', 'Specular')),
      ],
    );
  }

  Widget _statCard(IconData icon, String title, String subtitle) {
    return _glassContainer(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: const Color(0xFFD9E0FF)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w800,
          )),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(
            fontSize: 9, color: _muted,
          )),
        ],
      ),
    );
  }

  Widget _controlsCard() {
    return _glassContainer(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 13),
      child: Column(
        children: [
          _slider(
            title: 'Высота преломления',
            value: _refraction,
            min: 0, max: 300, display: _refraction.toStringAsFixed(0),
            onChanged: (v) => _change(() => _refraction = v),
          ),
          _slider(
            title: 'Цветовая дисперсия',
            value: _dispersion,
            min: 0, max: .5, display: _dispersion.toStringAsFixed(2),
            onChanged: (v) => _change(() => _dispersion = v),
          ),
          _slider(
            title: 'Толщина края',
            value: _bevel,
            min: 2, max: 100, display: _bevel.toStringAsFixed(0),
            onChanged: (v) => _change(() => _bevel = v),
          ),
          _slider(
            title: 'Размытие фона',
            value: _blur,
            min: 0, max: .12, display: _blur.toStringAsFixed(3),
            onChanged: (v) => _change(() => _blur = v),
          ),
          _slider(
            title: 'Насыщенность',
            value: _saturation,
            min: 50, max: 220, display: _saturation.toStringAsFixed(0),
            onChanged: (v) => _change(() => _saturation = v),
          ),
          const Divider(color: Color(0x22FFFFFF), height: 22),
          _switchRow(
            'Свет от гироскопа',
            'Блик меняется при наклоне устройства',
            _sensor,
            (v) => _change(() => _sensor = v),
          ),
          _switchRow(
            'Адаптивный оттенок',
            'Подстраивается под яркость фона',
            _adaptive,
            (v) => _change(() => _adaptive = v),
          ),
          _switchRow(
            'Clear material',
            'Более прозрачный материал',
            _clearMaterial,
            (v) => _change(() => _clearMaterial = v),
          ),
        ],
      ),
    );
  }

  Widget _scenePicker() {
    const scenes = [
      ('Aurora', Color(0xFF516FAE), Color(0xFFB47DAD)),
      ('Sunset', Color(0xFFB45C75), Color(0xFFE7A66C)),
      ('Ocean', Color(0xFF176F8A), Color(0xFF4C91C6)),
      ('Violet', Color(0xFF563C9A), Color(0xFFB07DCE)),
    ];
    return Row(
      children: List.generate(scenes.length, (i) {
        final selected = _scene == i;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == scenes.length - 1 ? 0 : 8),
            child: GestureDetector(
              onTap: () => setState(() => _scene = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                height: 74,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [scenes[i].$2, scenes[i].$3],
                  ),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: selected ? Colors.white : Colors.white24,
                    width: selected ? 2 : 1,
                  ),
                  boxShadow: selected
                      ? [BoxShadow(color: scenes[i].$2.withValues(alpha: .35), blurRadius: 14)]
                      : null,
                ),
                child: Center(
                  child: Text(scenes[i].$1, style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w700,
                  )),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _materialCard() {
    return SizedBox(
      height: 124,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _nativeGlass(radius: 24, keyName: 'material'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.diamond_outlined, size: 27),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Liquid surface', style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15,
                      )),
                      SizedBox(height: 5),
                      Text('Native Android lens · API 33+',
                        style: TextStyle(color: _muted, fontSize: 10)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: Colors.white70),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nativeGlass({required double radius, required String keyName}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AndroidView(
        key: ValueKey(keyName),
        viewType: 'liquid_glass/native_view',
        creationParams: {
          ..._parameters,
          'radius': radius,
        },
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: (id) {
          _nativeViews.add(id);
          _syncNativeViews();
        },
      ),
    );
  }

  Widget _slider({
    required String title,
    required double value,
    required double min,
    required double max,
    required String display,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: const TextStyle(fontSize: 12))),
              Text(display, style: const TextStyle(
                fontSize: 11, color: Color(0xFFDDE3FF),
                fontFeatures: [ui.FontFeature.tabularFigures()],
              )),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2.5,
              activeTrackColor: const Color(0xFFDDE3FF),
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
              overlayColor: Colors.white.withValues(alpha: .08),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min, max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(
                  color: _muted, fontSize: 9,
                )),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String caption) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: Text(title, style: const TextStyle(
          fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -.3,
        ))),
        Text(caption, style: const TextStyle(
          fontSize: 8, color: _muted, letterSpacing: 1.1,
        )),
      ],
    );
  }

  Widget _tag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .13),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withValues(alpha: .17)),
    ),
    child: Text(text, style: const TextStyle(
      fontSize: 8, letterSpacing: 1, fontWeight: FontWeight.w700,
    )),
  );

  Widget _metric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(
        fontSize: 7, color: Colors.white60, letterSpacing: .8,
      )),
      const SizedBox(height: 3),
      Text(value, style: const TextStyle(
        fontSize: 12, fontWeight: FontWeight.w700,
      )),
    ],
  );

  Widget _glassPill({required Widget child}) => _glassContainer(
    radius: 30,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: child,
  );

  Widget _glassContainer({
    required Widget child,
    required double radius,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .075),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: .13)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.scene});

  final int scene;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 450),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _scenePalettes[scene],
            ),
          ),
        ),
        Positioned(
          top: -100, right: -90,
          child: _orb(270, const Color(0xFF647FD1).withValues(alpha: .40)),
        ),
        Positioned(
          top: 260, left: -120,
          child: _orb(260, const Color(0xFF9C65B9).withValues(alpha: .30)),
        ),
        Positioned(
          bottom: 100, right: -100,
          child: _orb(300, const Color(0xFF3C91A8).withValues(alpha: .22)),
        ),
        const Positioned.fill(child: CustomPaint(painter: _BackdropPattern())),
      ],
    );
  }

  Widget _orb(double size, Color color) => ImageFiltered(
    imageFilter: ui.ImageFilter.blur(sigmaX: 55, sigmaY: 55),
    child: Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ),
  );
}

class _BackdropPattern extends CustomPainter {
  const _BackdropPattern();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    const gap = 34.0;
    for (var x = 12.0; x < size.width; x += gap) {
      for (var y = 90.0; y < size.height; y += gap) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 17, 17),
            const Radius.circular(5),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
