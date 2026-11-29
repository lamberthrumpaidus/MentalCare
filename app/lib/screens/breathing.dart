import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../core/ui.dart';
import '../state.dart';
import '../widgets/common.dart';

class BreathingTab extends StatefulWidget {
  const BreathingTab({super.key, required this.active});
  final bool active;

  @override
  State<BreathingTab> createState() => _BreathingTabState();
}

class _BreathingTabState extends State<BreathingTab>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _clock;
  static const _phaseSeconds = 4;
  static const _totalSeconds = 16;
  bool _visible = true;
  int _startGeneration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _totalSeconds),
      animationBehavior: AnimationBehavior.preserve,
    );
    if (widget.active) _startAfterLayout();
  }

  void _startAfterLayout() {
    final generation = ++_startGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _startGeneration || !widget.active || !_visible) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      _clock.forward(from: 0);
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = ModalRoute.isCurrentOf(context) ?? true;
    if (!visible && _clock.isAnimating) _clock.stop();
    _visible = visible;
  }

  @override
  void didUpdateWidget(covariant BreathingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    _startGeneration++;
    _clock.reset();
    if (widget.active) _startAfterLayout();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _clock.isAnimating) {
      _clock.stop();
      if (mounted) setState(() {});
    }
  }

  void _restart() {
    if (!widget.active || !_visible) return;
    _clock.forward(from: 0);
    setState(() {});
  }

  void _togglePause() {
    if (!widget.active || !_visible) return;
    if (_clock.isCompleted) {
      _restart();
    } else {
      if (_clock.isAnimating) {
        _clock.stop();
      } else {
        _clock.forward();
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _startGeneration++;
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    super.dispose();
  }

  double _circleScale(double seconds, int phase) {
    final progress = ((seconds - phase * _phaseSeconds) / _phaseSeconds)
      .clamp(0.0, 1.0).toDouble();
    final eased = Curves.easeInOutSine.transform(progress);
    switch (phase) {
      case 0: return 0.72 + 0.28 * eased;
      case 1: return 1.0;
      case 2: return 1.0 - 0.28 * eased;
      default: return 0.72;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = AppScope.of(context);
    final phases = [
      a.l('Tarik napas','Breathe in'),
      a.l('Tahan napas','Hold gently'),
      a.l('Hembuskan napas','Breathe out'),
      a.l('Istirahat','Rest'),
    ];
    final short = [
      a.l('Tarik','Inhale'), a.l('Tahan','Hold'),
      a.l('Hembus','Exhale'), a.l('Jeda','Rest'),
    ];
    final instructions = [
      a.l('Tarik napas perlahan dan nyaman.','Inhale slowly and comfortably.'),
      a.l('Tahan dengan lembut jika terasa nyaman.','Hold gently if comfortable.'),
      a.l('Hembuskan napas secara perlahan.','Exhale slowly and gently.'),
      a.l('Rileks sejenak sebelum putaran berikutnya.','Relax briefly before the next cycle.'),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxHeight < 660;
      final ring = math.min(
        (constraints.maxWidth - 76).clamp(96.0, 218.0).toDouble(),
        (constraints.maxHeight * 0.32).clamp(104.0, 218.0).toDouble(),
      );
      return ListView(
        key: const PageStorageKey('breathing-scroll'),
        padding: EdgeInsets.fromLTRB(16, 10, 16, compact ? 16 : 24),
        children: [
          PageIntro(a.l('Latihan Napas','Breathing Exercise'),
            a.l('Ikuti lingkaran yang bergerak secara otomatis.','Follow the gently moving circle.'),
            tag: a.l('Pengguna','User')),
          AnimatedBuilder(animation: _clock, builder: (context, child) {
            final seconds = (_clock.value * _totalSeconds).clamp(0.0, 16.0).toDouble();
            final done = _clock.isCompleted || seconds >= _totalSeconds;
            final elapsed = seconds.floor().clamp(0, _totalSeconds).toInt();
            final phase = (elapsed ~/ _phaseSeconds).clamp(0, 3).toInt();
            final remaining = done ? 0 : _totalSeconds - elapsed;
            final count = done ? 0 : _phaseSeconds - (elapsed % _phaseSeconds);
            final phaseProgress = done ? 1.0 :
              ((seconds - phase * _phaseSeconds) / _phaseSeconds).clamp(0.0, 1.0).toDouble();
            final scale = MediaQuery.disableAnimationsOf(context) ? 1.0 : (done ? 0.72 : _circleScale(seconds, phase));
            final running = _clock.isAnimating;

            return Column(children: [
              MCPanel(padding: EdgeInsets.all(compact ? 14 : 18), child: Column(children: [
                TagPill(done ? a.l('PUTARAN SELESAI','CYCLE COMPLETE') :
                  a.l('TAHAP ${phase+1}/4','PHASE ${phase+1}/4')),
                SizedBox(height: compact ? 8 : 12),
                Text(done ? a.l('Selesai','Complete') : phases[phase],
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                SizedBox(height: compact ? 8 : 12),
                SizedBox(height: ring + 14, width: ring + 14, child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(scale: scale, child: Container(
                      width: ring, height: ring,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: MC.mint,
                        border: Border.all(color: MC.teal, width: 1.8),
                        boxShadow: [BoxShadow(color: MC.teal.withValues(alpha: .09),
                          blurRadius: 16, spreadRadius: 2)]),
                    )),
                    // The circle animates; the countdown stays the same size and position.
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(count.toString().padLeft(2,'0'),
                        style: TextStyle(fontSize: ring * .28, height: 1.05,
                          fontWeight: FontWeight.w800, color: MC.deepTeal,
                          fontFeatures: const [FontFeature.tabularFigures()])),
                      const SizedBox(height: 4),
                      Text(a.l('detik','seconds'), style: const TextStyle(color: MC.muted, fontSize: 12)),
                    ]),
                  ],
                )),
                SizedBox(height: compact ? 6 : 10),
                Text(done ? a.l('Satu putaran selesai. Ulangi jika kamu merasa nyaman.',
                  'One cycle is complete. Repeat if you feel comfortable.') :
                  instructions[phase], textAlign: TextAlign.center,
                  style: const TextStyle(color: MC.muted, fontSize: 12.5)),
                SizedBox(height: compact ? 12 : 16),
                Row(children: List.generate(4, (i) => Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: LinearProgressIndicator(
                    value: done || i < phase ? 1 : i == phase ? phaseProgress : 0,
                    minHeight: 6, borderRadius: BorderRadius.circular(8),
                    backgroundColor: MC.background, color: MC.teal),
                )))),
                const SizedBox(height: 9),
                Text('${a.l('Sisa waktu','Time remaining')} 00:${remaining.toString().padLeft(2,'0')}',
                  style: const TextStyle(color: MC.deepTeal, fontWeight: FontWeight.w700)),
              ])),
              const SizedBox(height: 10),
              Row(children: List.generate(4, (i) {
                final active = !done && i == phase;
                return Expanded(child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(color: active ? MC.mint : Colors.white,
                    borderRadius: BorderRadius.circular(10)),
                  child: Text(short[i], textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: active ? MC.deepTeal : MC.muted,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
                ));
              })),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _togglePause,
                icon: Icon(done ? Icons.replay_rounded : running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(done ? a.l('Ulangi','Repeat') :
                  running ? a.l('Jeda','Pause') : seconds == 0 ? a.l('Mulai','Start') : a.l('Lanjutkan','Resume')),
              ),
              if (!done && seconds > 0) ...[
                const SizedBox(height: 7),
                TextButton.icon(onPressed: _restart, icon: const Icon(Icons.refresh_rounded),
                  label: Text(a.l('Mulai dari awal','Start again'))),
              ],
              if (!done) Padding(padding: const EdgeInsets.only(top: 8),
                child: Text(a.l('Berhenti jika merasa pusing atau tidak nyaman.',
                  'Stop if you feel dizzy or uncomfortable.'), textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall)),
            ]);
          }),
        ],
      );
    });
  }
}
