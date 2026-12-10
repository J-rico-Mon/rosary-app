import 'package:material_ui/material_ui.dart';

import '../engine/liturgical.dart';
import '../engine/mysteries.dart';
import '../engine/rosary.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'prayer_session_screen.dart';

Widget mysterySetIcon(MysterySetId set) => switch (set) {
      MysterySetId.joyful => const Icon(Icons.wb_sunny_outlined),
      MysterySetId.sorrowful => const CrossIcon(size: 22),
      MysterySetId.glorious => const Icon(Icons.star_border_rounded),
      MysterySetId.luminous => const Icon(Icons.lightbulb_outline_rounded),
    };

class MysteriesScreen extends StatefulWidget {
  const MysteriesScreen({super.key});

  @override
  State<MysteriesScreen> createState() => _MysteriesScreenState();
}

class _MysteriesScreenState extends State<MysteriesScreen> {
  MysterySetId? _picked;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final now = DateTime.now();
    final today = mysteriesForDate(now).set;
    final picked = _picked ?? today;
    final pickedTitle = app.content.mysterySet(picked).title;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(ui.s('chooseMysteries'), style: AppText.title())),
              const SizedBox(height: 4),
              Text(
                ui.s('suggestedToday', {
                  'weekday': ui.list('weekdays')[sundayFirstWeekday(now)],
                  'set': app.content.mysterySet(today).title,
                }),
                style: AppText.small(),
              ),
            ],
          ),
        ),
        for (final set in mysterySets) ...[
          const SizedBox(height: 10),
          ListRow(
            icon: mysterySetIcon(set),
            title: app.content.mysterySet(set).title,
            subtitle: set == today
                ? ui.s('todayPrefix', {'days': ui.sub('setDays', set.name)})
                : ui.sub('setDays', set.name),
            selected: set == picked,
            onTap: () => setState(() => _picked = set),
          ),
        ],
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Overline(ui.s('sessionOptions')),
        ),
        const SizedBox(height: 10),
        SurfaceCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(ui.s('includeFatima'), style: AppText.bodyStrong()),
            value: app.fatimaPrayer,
            onChanged: app.setFatimaPrayer,
          ),
        ),
        const SizedBox(height: 16),
        PillButton(
          label: ui.s('beginSet', {'set': pickedTitle}),
          onPressed: () => openRosary(context, picked),
        ),
      ],
    );
  }
}
