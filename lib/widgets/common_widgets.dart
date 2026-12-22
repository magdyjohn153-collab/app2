import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';

void triggerHaptic({bool strong = false}) {
  if (!AppStore.instance.hapticsEnabled) return;
  if (strong) {
    HapticFeedback.mediumImpact();
  } else {
    HapticFeedback.selectionClick();
  }
}

void showRewardFeedback(
  BuildContext context,
  String message, {
  List<AchievementDef> unlocked = const [],
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
  if (unlocked.isNotEmpty) {
    final first = unlocked.first;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${first.icon} إنجاز جديد!'),
        content: Text(
          'فتحت شارة "${first.title}"\n${first.description}\n\nالمكافأة: +${first.rewardCoins} Coins و +${first.rewardXp} XP',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('عاش يا بطل!'),
          ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final Color? iconColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tint = iconColor ?? p.accent;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tint.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.withOpacity(0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: tint, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.muted, fontSize: 11.5),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: tint, fontSize: 10.5, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const SectionTitle(this.title, {super.key, this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(foregroundColor: context.accent),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

class QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const QuickAction(this.label, this.icon, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ActionChip(
      avatar: Icon(icon, color: p.accent, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      onPressed: () {
        triggerHaptic();
        onTap();
      },
      backgroundColor: p.panel,
      side: BorderSide(color: p.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    );
  }
}

class EmptyHint extends StatelessWidget {
  final String text;
  final String emoji;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyHint(
    this.text, {
    super.key,
    this.emoji = '🐥',
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, fontSize: 14, height: 1.5),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 14),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AvatarArt extends StatelessWidget {
  final String id;
  final double size;

  const AvatarArt({super.key, required this.id, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final i = (int.tryParse(id.split('_').last) ?? 0).clamp(0, 24).toInt();
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: Image.asset(
        'assets/avatars/avatar_$i.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: context.panelAlt,
          alignment: Alignment.center,
          child: Text(
            avatarFallbackEmojis[i % avatarFallbackEmojis.length],
            style: TextStyle(fontSize: size * 0.58),
          ),
        ),
      ),
    );
  }
}

class AvatarWithWear extends StatelessWidget {
  final String avatarId;
  final String wearId;
  final double size;

  const AvatarWithWear({
    super.key,
    required this.avatarId,
    required this.wearId,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final i = (int.tryParse(wearId.split('_').last) ?? 0).clamp(0, wearEmojis.length - 1).toInt();
    final badgeSize = (size * 0.38).clamp(20.0, 36.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.31),
            border: Border.all(color: p.accent.withOpacity(0.7), width: 1.8),
            boxShadow: [
              BoxShadow(color: p.accent.withOpacity(0.22), blurRadius: 12),
            ],
          ),
          child: AvatarArt(id: avatarId, size: size),
        ),
        Positioned(
          left: -6,
          bottom: -6,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.panel,
              shape: BoxShape.circle,
              border: Border.all(color: p.accent, width: 1.5),
            ),
            child: Text(wearEmojis[i], style: TextStyle(fontSize: badgeSize * 0.54)),
          ),
        ),
      ],
    );
  }
}

class BadgePill extends StatelessWidget {
  final String label;
  final Color color;

  const BadgePill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

Color priorityColor(String priority, ThemePalette p) {
  switch (priority) {
    case 'عاجلة':
      return p.danger;
    case 'عالية':
      return p.warning;
    case 'منخفضة':
      return p.muted;
    default:
      return p.accent;
  }
}

Color difficultyColor(String difficulty, ThemePalette p) {
  switch (difficulty) {
    case 'صعبة':
      return p.danger;
    case 'سهلة':
      return p.success;
    default:
      return const Color(0xFF38BDF8);
  }
}

class CircularProgressRing extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget child;

  const CircularProgressRing({
    super.key,
    required this.progress,
    required this.size,
    required this.child,
    this.strokeWidth = 10,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0.0, 1.0),
          strokeWidth: strokeWidth,
          trackColor: Colors.white.withOpacity(0.08),
          activeColor: color ?? p.accent,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color activeColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.activeColor != activeColor;
}

class WeeklyBarChart extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  final String unit;
  final Color? barColor;

  const WeeklyBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.unit = '',
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeColor = barColor ?? p.accent;
    final maxVal = values.fold<int>(1, (a, b) => b > a ? b : a);
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final v = values[i];
          final ratio = maxVal == 0 ? 0.0 : (v / maxVal).clamp(0.0, 1.0);
          final isToday = i == values.length - 1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    v == 0 ? '0' : '$v$unit',
                    style: TextStyle(
                      fontSize: 10,
                      color: isToday ? activeColor : p.muted,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 92 * (ratio == 0 ? 0.05 : ratio),
                    decoration: BoxDecoration(
                      color: isToday ? activeColor : activeColor.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isToday ? p.textPrimary : p.muted,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
