import 'package:material_ui/material_ui.dart';

import '../engine/rosary.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Every prayer of the rosary, to read on its own.
class PrayersScreen extends StatelessWidget {
  const PrayersScreen({super.key});

  static const _icons = {
    PrayerId.signOfCross: Icons.add_rounded,
    PrayerId.apostlesCreed: Icons.menu_book_outlined,
    PrayerId.ourFather: Icons.menu_book_outlined,
    PrayerId.hailMary: null,
    PrayerId.gloryBe: Icons.star_border_rounded,
    PrayerId.fatimaPrayer: Icons.favorite_border_rounded,
    PrayerId.hailHolyQueen: Icons.star_border_rounded,
    PrayerId.closingPrayer: Icons.menu_book_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Semantics(header: true, child: Text(ui.s('prayersTitle'), style: AppText.title())),
        ),
        for (final id in PrayerId.values)
          if (app.content.prayers[id] != null) ...[
            const SizedBox(height: 8),
            ListRow(
              icon: _icons[id] == null
                  ? const RosaryIcon(size: 22)
                  : id == PrayerId.signOfCross
                      ? const CrossIcon(size: 22)
                      : Icon(_icons[id]),
              title: app.content.prayer(id).title,
              onTap: () => _show(context, app.content.prayer(id).title, app.content.prayer(id).text),
            ),
          ],
      ],
    );
  }

  void _show(BuildContext context, String title, String text) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Text(title, style: AppText.title()),
            const SizedBox(height: 12),
            Text(text, style: AppText.serif(22, lineHeight: 32, weight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
