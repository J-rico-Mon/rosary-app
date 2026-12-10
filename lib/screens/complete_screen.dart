import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class CompleteScreen extends StatelessWidget {
  const CompleteScreen({super.key, required this.completion});

  final Completion completion;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final streak = app.streak;
    final setTitle = app.content.mysterySet(completion.set).title;
    final minutes = ui.s('minutesShort', {'n': completion.minutes});

    Widget stat(String value, String label) => Expanded(
          child: SurfaceCard(
            radius: 18,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppText.title()),
                Text(label, style: AppText.small()),
              ],
            ),
          ),
        );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          children: [
            Center(
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold.withAlpha(128)),
                ),
                child: const Icon(Icons.check_rounded, size: 52, color: AppColors.accentText),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Overline(
                ui.s('completeMeta', {'set': setTitle, 'minutes': completion.minutes}),
                color: AppColors.accentText,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(ui.s('complete'), textAlign: TextAlign.center, style: AppText.display()),
            ),
            const SizedBox(height: 8),
            Text(
              ui.s('completeBody'),
              textAlign: TextAlign.center,
              style: AppText.body(color: AppColors.inkSecondary),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.gold.withAlpha(51),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.local_fire_department_outlined, color: AppColors.gold),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          ui.s('dayStreak', {'n': streak}),
                          style: AppText.title(color: AppColors.onPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  WeekDots(
                    prayedDays: app.prayedDays,
                    today: DateTime.now(),
                    letters: ui.list('weekdayLetters'),
                    dayNames: ui.list('weekdays'),
                    dark: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                stat(minutes, ui.s('prayed')),
                const SizedBox(width: 10),
                stat('5', ui.s('decades')),
                const SizedBox(width: 10),
                stat('${completion.hailMarys}', ui.s('hailMarys')),
              ],
            ),
            const SizedBox(height: 28),
            PillButton(label: ui.s('done'), onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
