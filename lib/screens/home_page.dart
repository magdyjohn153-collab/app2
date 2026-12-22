import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'exams_page.dart';
import 'flashcards_page.dart';
import 'focus_page.dart';
import 'notes_page.dart';
import 'tasks_page.dart';

class HomePage extends StatelessWidget {
  final VoidCallback? onOpenTasksTab;
  const HomePage({super.key, this.onOpenTasksTab});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 18) return 'مساء النشاط';
    return 'ليل الدح';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final today = DateFormat('EEEE، d MMMM', 'ar').format(DateTime.now());
    final done = s.completedTasksCount;
    final doneToday = s.completedTodayCount;
    final pendingTasks = s.tasks.where((t) => t['done'] != true).toList();
    final nextExam = s.nextUpcomingExam;
    final challengeClaimed = s.dailyChallengeClaimed;
    final challengeProgress = (doneToday / 3).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 96),
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً يا ${s.userName} 👋',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_greeting()} • $today',
                    style: TextStyle(color: p.muted, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            AvatarWithWear(
              avatarId: s.selectedAvatar,
              wearId: s.equippedWear,
              size: 52,
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Hero Progress Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.panelAlt, p.panel],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.accent.withOpacity(0.32)),
          ),
          child: Row(
            children: [
              CircularProgressRing(
                progress: s.dailyGoalProgress,
                size: 86,
                strokeWidth: 8,
                color: p.accent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(s.dailyGoalProgress * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
                    ),
                    Text('هدف اليوم', style: TextStyle(fontSize: 9.5, color: p.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'يلا ننجز يا ${s.nickname}!',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        if (s.studyStreak > 0)
                          BadgePill(label: '🔥 ${s.studyStreak} يوم', color: p.warning),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ركزت ${s.focusMinutesToday} من ${s.dailyGoal} دقيقة النهارده.',
                      style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          'المستوى ${s.level}',
                          style: TextStyle(color: p.accent, fontWeight: FontWeight.bold, fontSize: 11.5),
                        ),
                        const Spacer(),
                        Text(
                          '${s.xp}/${s.xpForNextLevel} XP',
                          style: TextStyle(color: p.muted, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: s.levelProgress,
                        minHeight: 7,
                        color: p.accent,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2x2 Stats Grid
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.check_circle_rounded,
                title: 'المهام المنجزة',
                value: '$done/${s.tasks.length}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                icon: Icons.monetization_on_rounded,
                title: 'D7 Coins',
                value: '${s.coins}',
                iconColor: p.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.timer_rounded,
                title: 'تركيز النهارده',
                value: '${s.focusMinutesToday} د',
                iconColor: const Color(0xFF38BDF8),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                icon: Icons.local_fire_department_rounded,
                title: 'الستريك',
                value: '${s.studyStreak} يوم',
                subtitle: s.bestStreak > 0 ? 'الأفضل: ${s.bestStreak}' : null,
                iconColor: p.danger,
              ),
            ),
          ],
        ),

        // Upcoming Exam Banner
        if (nextExam != null) ...[
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExamsPage()),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.panel,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: s.examDaysRemaining(nextExam) <= 3
                      ? p.danger.withOpacity(0.5)
                      : p.warning.withOpacity(0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: s.examDaysRemaining(nextExam) <= 3 ? p.danger : p.warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'امتحان جاي: ${nextExam['title']}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                        Text(
                          'التاريخ: ${nextExam['date']}',
                          style: TextStyle(color: p.muted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  BadgePill(
                    label: s.examDaysRemaining(nextExam) == 0
                        ? 'النهارده!'
                        : s.examDaysRemaining(nextExam) == 1
                            ? 'بكرة!'
                            : 'باقي ${s.examDaysRemaining(nextExam)} يوم',
                    color: s.examDaysRemaining(nextExam) <= 3 ? p.danger : p.warning,
                  ),
                ],
              ),
            ),
          ),
        ],

        // Daily Challenge Card
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.panel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('🏆 تحدي اليوم', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const Spacer(),
                  Text(
                    challengeClaimed ? 'تم الاستلام ✅' : '$doneToday/3 مهام',
                    style: TextStyle(
                      color: challengeClaimed ? p.success : p.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'أنجز 3 مهام النهارده واكسب 25 Coins و35 XP.',
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: challengeProgress,
                  minHeight: 7,
                  color: challengeClaimed ? p.success : p.accent,
                  backgroundColor: Colors.white12,
                ),
              ),
              if (!challengeClaimed && doneToday >= 3) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      triggerHaptic(strong: true);
                      final ok = await s.claimDailyChallenge();
                      if (ok && context.mounted) {
                        showRewardFeedback(context, 'عاش! استلمت 25 Coins و35 XP 🏆');
                      }
                    },
                    icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                    label: const Text('استلام مكافأة التحدي'),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Quick Shortcuts
        const SizedBox(height: 20),
        const SectionTitle('اختصارات سريعة'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            QuickAction('مهمة جديدة', Icons.add_task_rounded, () => showTaskDialog(context)),
            QuickAction(
              'جلسة تركيز',
              Icons.timer_rounded,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FocusPage())),
            ),
            QuickAction(
              'ملاحظة',
              Icons.edit_note_rounded,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesPage())),
            ),
            QuickAction(
              'مراجعة الكروت',
              Icons.style_rounded,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FlashcardsPage())),
            ),
          ],
        ),

        // Pending Tasks Preview
        const SizedBox(height: 20),
        SectionTitle(
          'مهام مستنياك',
          action: 'كل المهام (${pendingTasks.length})',
          onTap: () {
            if (onOpenTasksTab != null) {
              onOpenTasksTab!();
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksPage()));
            }
          },
        ),
        if (pendingTasks.isEmpty)
          EmptyHint(
            'مفيش مهام معلقة دلوقتي. ضيف أول مهمة وابدأ يومك! 🎯',
            actionLabel: 'إضافة مهمة',
            onAction: () => showTaskDialog(context),
          )
        else
          ...pendingTasks.take(4).map((t) => TaskTile(task: t, detailed: true)),
      ],
    );
  }
}
