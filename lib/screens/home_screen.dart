import 'package:material_ui/material_ui.dart';

import '../engine/liturgical.dart';
import '../engine/mysteries.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'prayer_session_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final now = DateTime.now();
    final choice = mysteriesForDate(now);
    final todaySet = app.content.mysterySet(choice.set);
    final active = app.active;
    final streak = app.streak;

    final greeting = now.hour < 12
        ? ui.s('goodMorning')
        : now.hour < 18
            ? ui.s('goodAfternoon')
            : ui.s('goodEvening');
    final dateLine = ui.s('dateLine', {
      'weekday': ui.list('weekdays')[sundayFirstWeekday(now)],
      'month': ui.list('months')[now.month - 1],
      'day': now.day,
    });
    var todayLabel = ui.s('todaysMysteries');
    if (choice.season != null) {
      final seasonName = ui.sub('seasons', choice.season!.name);
      todayLabel = '$todayLabel · ${ui.s('seasonNote', {'season': seasonName})}';
    }
    final resumingToday = active != null && active.set == choice.set;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Overline(dateLine),
                  const SizedBox(height: 2),
                  Semantics(header: true, child: Text(greeting, style: AppText.title())),
                ],
              ),
            ),
            if (streak > 0)
              Semantics(
                label: ui.s('dayStreak', {'n': streak}),
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(11, 8, 14, 8),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_outlined,
                          size: 18, color: AppColors.accentText),
                      const SizedBox(width: 6),
                      Text('$streak', style: AppText.label(color: AppColors.accentText)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            color: AppColors.primary,
            child: Stack(
              children: [
                const Positioned(
                  right: -26,
                  top: 40,
                  child: Opacity(
                    opacity: 0.16,
                    child: RosaryIcon(size: 170, color: AppColors.gold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Overline(todayLabel, color: AppColors.gold),
                      const SizedBox(height: 6),
                      Text(todaySet.title, style: AppText.display(color: AppColors.onPrimary)),
                      const SizedBox(height: 6),
                      Text(ui.s('todayMeta'), style: AppText.small(color: AppColors.onPrimaryMuted)),
                      const SizedBox(height: 22),
                      PillButton(
                        label: resumingToday ? ui.s('resume') : ui.s('start'),
                        style: PillStyle.light,
                        onPressed: () => openRosary(context, choice.set),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (active != null && !resumingToday) ...[
          const SizedBox(height: 20),
          Overline(ui.s('continueTitle')),
          const SizedBox(height: 10),
          ListRow(
            icon: const RosaryIcon(),
            title: app.content.mysterySet(active.set).title,
            subtitle: ui.s('resumeHint', {
              'step': active.step + 1,
              'total': app.stepsFor(active).length,
            }),
            onTap: () => openRosary(context, active.set),
          ),
        ],
        if (resumingToday) ...[
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () async {
                await app.abandon();
                if (context.mounted) await openRosary(context, choice.set);
              },
              child: Text(ui.s('startOver'), style: AppText.bodyStrong(color: AppColors.primary)),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Text(ui.s('yourWeek'), style: AppText.heading())),
                  Text(
                    streak > 0 ? ui.s('dayStreak', {'n': streak}) : ui.s('noStreak'),
                    style: AppText.small(color: AppColors.accentText),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              WeekDots(
                prayedDays: app.prayedDays,
                today: now,
                letters: ui.list('weekdayLetters'),
                dayNames: ui.list('weekdays'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
