import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

enum FocusMode { focus, shortBreak, longBreak }

class FocusPage extends StatefulWidget {
  final String? initialTaskTitle;
  final int? initialMinutes;

  const FocusPage({super.key, this.initialTaskTitle, this.initialMinutes});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  Timer? timer;
  FocusMode mode = FocusMode.focus;
  int totalSeconds = 25 * 60;
  int remaining = 25 * 60;
  bool running = false;
  bool finished = false;
  String? selectedTaskTitle;

  @override
  void initState() {
    super.initState();
    final startMin = widget.initialMinutes ?? AppStore.instance.focusMinutes;
    totalSeconds = startMin * 60;
    remaining = totalSeconds;
    selectedTaskTitle = widget.initialTaskTitle;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _setMode(FocusMode next) {
    timer?.cancel();
    final s = AppStore.instance;
    final mins = next == FocusMode.focus
        ? s.focusMinutes
        : next == FocusMode.shortBreak
            ? s.breakMinutes
            : 15;
    setState(() {
      mode = next;
      running = false;
      finished = false;
      totalSeconds = mins * 60;
      remaining = totalSeconds;
    });
  }

  void _setMinutes(int mins) async {
    timer?.cancel();
    if (mode == FocusMode.focus) {
      AppStore.instance.focusMinutes = mins;
      await AppStore.instance.save(syncNotice: false);
    } else if (mode == FocusMode.shortBreak) {
      AppStore.instance.breakMinutes = mins;
      await AppStore.instance.save(syncNotice: false);
    }
    setState(() {
      running = false;
      finished = false;
      totalSeconds = mins * 60;
      remaining = totalSeconds;
    });
  }

  void _toggleStartPause() {
    if (running) {
      timer?.cancel();
      triggerHaptic();
      setState(() => running = false);
      return;
    }
    if (remaining <= 0) {
      remaining = totalSeconds;
    }
    triggerHaptic(strong: true);
    setState(() {
      running = true;
      finished = false;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (remaining <= 1) {
        t.cancel();
        if (!mounted) return;
        setState(() {
          remaining = 0;
          running = false;
          finished = true;
        });
        triggerHaptic(strong: true);
        if (mode == FocusMode.focus) {
          final mins = (totalSeconds / 60).round();
          final unlocked = await AppStore.instance.completeFocusSession(mins);
          if (mounted) {
            showRewardFeedback(
              context,
              'عاش يا بطل! خلصت $mins دقيقة تركيز 🎉',
              unlocked: unlocked,
            );
          }
        } else {
          if (mounted) {
            showRewardFeedback(context, 'خلصت الراحة! يلا نرجع ننجز 💪');
          }
        }
      } else {
        if (mounted) setState(() => remaining--);
      }
    });
  }

  void _reset() {
    timer?.cancel();
    triggerHaptic();
    setState(() {
      running = false;
      finished = false;
      remaining = totalSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final progress = totalSeconds == 0 ? 0.0 : (1 - (remaining / totalSeconds)).clamp(0.0, 1.0);
    final ringColor = mode == FocusMode.focus
        ? p.accent
        : mode == FocusMode.shortBreak
            ? p.success
            : const Color(0xFF38BDF8);
    final mm = (remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: const Text('استوديو التركيز', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        children: [
          SegmentedButton<FocusMode>(
            segments: const [
              ButtonSegment(value: FocusMode.focus, label: Text('تركيز')),
              ButtonSegment(value: FocusMode.shortBreak, label: Text('راحة')),
              ButtonSegment(value: FocusMode.longBreak, label: Text('طويلة')),
            ],
            selected: {mode},
            onSelectionChanged: running ? null : (v) => _setMode(v.first),
          ),
          const SizedBox(height: 18),

          if (selectedTaskTitle != null && selectedTaskTitle!.isNotEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: p.panel,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.track_changes_rounded, size: 16, color: p.accent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        selectedTaskTitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => setState(() => selectedTaskTitle = null),
                      child: Icon(Icons.close_rounded, size: 15, color: p.muted),
                    ),
                  ],
                ),
              ),
            ),

          Center(
            child: CircularProgressRing(
              progress: progress,
              size: 256,
              strokeWidth: 12,
              color: ringColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mode == FocusMode.focus
                        ? 'وقت التركيز 🎯'
                        : mode == FocusMode.shortBreak
                            ? 'راحة قصيرة ☕'
                            : 'راحة طويلة 🌿',
                    style: TextStyle(color: p.muted, fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$mm:$ss',
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (finished)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: BadgePill(
                        label: mode == FocusMode.focus ? 'جلسة مكتملة! 🌟' : 'خلصت الراحة!',
                        color: p.success,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),

          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ringColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                ),
                onPressed: _toggleStartPause,
                icon: Icon(running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(
                  running
                      ? 'إيقاف مؤقت'
                      : remaining < totalSeconds && remaining > 0
                          ? 'كمّل'
                          : 'ابدأ',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
                onPressed: _reset,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('إعادة'),
              ),
            ],
          ),
          const SizedBox(height: 26),

          if (mode == FocusMode.focus) ...[
            Text(
              'اختيار سريع للمدة',
              style: TextStyle(color: p.muted, fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [15, 25, 45, 60].map((m) {
                final selected = (totalSeconds ~/ 60) == m;
                return ChoiceChip(
                  label: Text('$m دقيقة'),
                  selected: selected,
                  onSelected: running ? null : (_) => _setMinutes(m),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text('ضبط دقيق: ${totalSeconds ~/ 60} دقيقة', style: const TextStyle(fontWeight: FontWeight.w600)),
            Slider(
              value: (totalSeconds ~/ 60).toDouble().clamp(5, 90),
              min: 5,
              max: 90,
              divisions: 17,
              activeColor: ringColor,
              onChanged: running ? null : (v) => _setMinutes(v.round()),
            ),
          ],

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.today_rounded,
                  title: 'تركيز اليوم',
                  value: '${s.focusMinutesToday} د',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  title: 'إجمالي الجلسات',
                  value: '${s.focusSessionsTotal}',
                  iconColor: p.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
