import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/me_screen.dart';
import 'screens/mysteries_screen.dart';
import 'screens/prayers_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.load();
  runApp(AppScope(notifier: state, child: const RosaryApp()));
}

class RosaryApp extends StatelessWidget {
  const RosaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rosary App',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const MainShell(),
    );
  }
}

/// The four tabs: Home, Pray, Prayers, Me.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final ui = AppScope.of(context).ui;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: const [HomeScreen(), MysteriesScreen(), PrayersScreen(), MeScreen()],
        ),
      ),
      bottomNavigationBar: _TabBar(
        index: _tab,
        labels: [ui.s('tabHome'), ui.s('tabPray'), ui.s('tabPrayers'), ui.s('tabMe')],
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.labels, required this.onTap});

  final int index;
  final List<String> labels;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    Widget icon(int i, Color color) => switch (i) {
          0 => Icon(Icons.home_outlined, color: color),
          1 => RosaryIcon(color: color),
          2 => Icon(Icons.menu_book_outlined, color: color),
          _ => Icon(Icons.person_outline_rounded, color: color),
        };

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onTap(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            icon(i, i == index ? AppColors.primary : AppColors.inkSecondary),
                            const SizedBox(height: 4),
                            Text(
                              labels[i],
                              style: AppText.sans(
                                11,
                                weight: FontWeight.w500,
                                color: i == index ? AppColors.primary : AppColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
