import 'package:flutter/services.dart' show SystemUiOverlayStyle;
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
  runApp(AppScope(notifier: state, child: RosaryApp(state: state)));
}

class RosaryApp extends StatefulWidget {
  const RosaryApp({super.key, required this.state});

  final AppState state;

  @override
  State<RosaryApp> createState() => _RosaryAppState();
}

/// Picks light or dark colors from the setting (or the phone, on Automatic)
/// and repaints every screen when they change, without losing your place.
class _RosaryAppState extends State<RosaryApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    AppColors.current = _palette();
    WidgetsBinding.instance.addObserver(this);
    widget.state.addListener(_update);
  }

  @override
  void dispose() {
    widget.state.removeListener(_update);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _update();

  Palette _palette() {
    final mode = widget.state.themeMode;
    final phoneIsDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    final dark = mode == 'dark' || (mode == 'system' && phoneIsDark);
    return dark ? Palette.dark : Palette.light;
  }

  void _update() {
    final palette = _palette();
    if (identical(palette, AppColors.current)) return;
    AppColors.current = palette;
    setState(() {});
    // Widgets read AppColors directly, so ask every one of them to build again.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rosary App',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(AppColors.current),
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: child ?? const SizedBox.shrink(),
      ),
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
      decoration: BoxDecoration(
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
                            icon(i, i == index ? AppColors.primaryText : AppColors.inkSecondary),
                            const SizedBox(height: 4),
                            Text(
                              labels[i],
                              style: AppText.sans(
                                11,
                                weight: FontWeight.w500,
                                color: i == index ? AppColors.primaryText : AppColors.inkSecondary,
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
