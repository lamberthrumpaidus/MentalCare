import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';

/// Gerakan napas otomatis: 4 detik tarik, 4 detik tahan, 4 detik hembus,
/// dan 4 detik istirahat. Tidak membutuhkan tap untuk menambah detik.
/// Animasi otomatis dimulai ketika tab Napas dibuka.
class BreathingTab extends StatefulWidget {
  const BreathingTab({super.key, required this.active});
  final bool active;

  @override
  State<BreathingTab> createState() => _BreathingTabState();
}

class _BreathingTabState extends State<BreathingTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _idPhases = ['Tarik napas', 'Tahan', 'Hembuskan', 'Istirahat'];
  static const _enPhases = ['Breathe in', 'Hold', 'Breathe out', 'Rest'];
  static const _idShort = ['Tarik', 'Tahan', 'Hembus', 'Jeda'];
  static const _enShort = ['Inhale', 'Hold', 'Exhale', 'Rest'];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    if (widget.active) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant BreathingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      // Saat berpindah ke Napas, satu putaran baru dimulai otomatis.
      _controller.forward(from: 0);
    } else if (!widget.active && oldWidget.active) {
      // Jangan membiarkan timer berjalan ketika layar lain dibuka.
      _controller.reset();
    }
  }

  void _restart() => _controller.forward(from: 0);

  void _togglePause() {
    if (_controller.isAnimating) {
      _controller.stop();
    } else if (_controller.isCompleted) {
      _restart();
    } else {
      _controller.forward();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _circleScale(double seconds) {
    final phase = (seconds ~/ 4).clamp(0, 3).toInt();
    final progress = (seconds % 4) / 4;
    switch (phase) {
      case 0:
        // Mengembang saat menghirup.
        return 0.79 + 0.21 * Curves.easeInOut.transform(progress);
      case 1:
        return 1.0;
      case 2:
        // Mengecil saat menghembuskan.
        return 1.0 - 0.21 * Curves.easeInOut.transform(progress);
      default:
        return 0.79;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = AppScope.of(context);
    final phases = a.isEnglish ? _enPhases : _idPhases;
    final short = a.isEnglish ? _enShort : _idShort;
    return PaddedScroll(children: [
      PageIntro(a.l('Latihan Napas', 'Breathing Exercise'),
        a.l('Ikuti lingkaran yang bergerak, tanpa perlu mengetuk tiap detik.',
          'Follow the moving circle without tapping every second.'),
        tag: a.l('Pengguna', 'User')),
      AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final seconds = (16 * _controller.value).clamp(0.0, 16.0).toDouble();
          final elapsed = seconds.floor().clamp(0, 16).toInt();
          final complete = _controller.isCompleted;
          final phase = (elapsed ~/ 4).clamp(0, 3).toInt();
          final remaining = complete ? 0 : (16 - elapsed);
          final current = complete ? 0 : math.max(1, 4 - (elapsed % 4));
          final phaseProgress = complete ? 1.0
            : ((seconds - phase * 4) / 4).clamp(0.0, 1.0).toDouble();
          final scale = complete ? 0.79 : _circleScale(seconds);

          return Column(children: [
            MCPanel(child: Column(children: [
              TagPill(a.l('TAHAP ${phase + 1}/4', 'PHASE ${phase + 1}/4')),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: Text(complete ? a.l('Selesai', 'Complete') : phases[phase],
                  key: ValueKey('$phase:$complete:${a.language}'),
                  style: Theme.of(context).textTheme.headlineSmall),
              ),
              const SizedBox(height: 16),
              SizedBox(height: 226, child: Center(
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 204,
                    height: 204,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: MC.mint,
                      border: Border.all(color: MC.teal, width: 2),
                      boxShadow: [BoxShadow(
                        color: MC.teal.withValues(alpha: 0.10),
                        blurRadius: 18,
                        spreadRadius: 3,
                      )],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(current.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 68, fontWeight: FontWeight.w800,
                            color: MC.deepTeal)),
                        Text(a.l('detik', 'seconds'),
                          style: const TextStyle(color: MC.muted)),
                      ],
                    ),
                  ),
                ),
              )),
              const SizedBox(height: 7),
              Text(complete
                  ? a.l('Satu putaran selesai. Kamu sudah meluangkan waktu untuk diri sendiri.',
                    'One cycle complete. You made time for yourself.')
                  : a.l('Tarik dan hembuskan dengan nyaman. Tahan napas hanya jika terasa aman.',
                    'Breathe comfortably. Hold only if it feels safe.'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: MC.muted, fontSize: 12.5)),
              const SizedBox(height: 17),
              Row(children: List.generate(4, (i) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: LinearProgressIndicator(
                    value: complete ? 1.0 : (i < phase ? 1.0 : (i == phase
                      ? phaseProgress : 0.0)),
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: MC.background,
                    color: MC.teal,
                  ),
                ),
              ))),
              const SizedBox(height: 12),
              Text('${a.l('Sisa waktu', 'Time remaining')} 00:${remaining.toString().padLeft(2, '0')}',
                style: const TextStyle(color: MC.deepTeal,
                  fontWeight: FontWeight.w700)),
            ])),
            const SizedBox(height: 14),
            Row(children: List.generate(4, (i) => Expanded(child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: i == phase ? MC.mint : Colors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(short[i], textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11,
                  fontWeight: i == phase ? FontWeight.w700 : FontWeight.w500,
                  color: i == phase ? MC.deepTeal : MC.muted)),
            )))),
            const SizedBox(height: 15),
            FilledButton.icon(
              onPressed: _togglePause,
              icon: Icon(complete ? Icons.replay_rounded :
                _controller.isAnimating ? Icons.pause_rounded : Icons.play_arrow_rounded),
              label: Text(complete ? a.l('Ulangi', 'Repeat') :
                _controller.isAnimating ? a.l('Jeda', 'Pause') : a.l('Lanjutkan', 'Resume')),
            ),
            const SizedBox(height: 9),
            OutlinedButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(a.l('Mulai dari awal', 'Start again')),
            ),
          ]);
        },
      ),
    ]);
  }
}
