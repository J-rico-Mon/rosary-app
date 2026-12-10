import 'package:material_ui/material_ui.dart';

import '../content/content.dart';
import '../data/progress.dart';
import '../engine/rosary.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'complete_screen.dart';

/// Start (or resume) a rosary for [set] and open the prayer screen.
Future<void> openRosary(BuildContext context, MysterySetId set) async {
  final app = AppScope.read(context);
  final session = await app.startOrResume(set);
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PrayerSessionScreen(session: session)),
  );
}

class PrayerSessionScreen extends StatefulWidget {
  const PrayerSessionScreen({super.key, required this.session});

  final ActiveSession session;

  @override
  State<PrayerSessionScreen> createState() => _PrayerSessionScreenState();
}

class _PrayerSessionScreenState extends State<PrayerSessionScreen> {
  late final List<RosaryStep> _steps = buildRosary(
    widget.session.set,
    fatimaPrayer: widget.session.fatimaPrayer,
  );
  late int _index = clampStep(widget.session.step, _steps);
  bool _finishing = false;

  static const _textScales = [0.88, 1.0, 1.15];

  AppState get _app => AppScope.read(context);

  Future<void> _go(int delta) async {
    if (_finishing) return;
    final next = _index + delta;
    if (next >= _steps.length) {
      await _finish();
      return;
    }
    if (next < 0) return;
    setState(() => _index = next);
    await _app.saveStep(widget.session, next);
  }

  Future<void> _finish() async {
    _finishing = true;
    final result = await _app.finish(widget.session);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => CompleteScreen(completion: result)),
    );
  }

  Future<void> _confirmLeave() async {
    final ui = _app.ui;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(ui.s('leaveTitle'), style: AppText.title()),
        content: Text(ui.s('leaveBody'), style: AppText.body(color: AppColors.inkSecondary)),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PillButton(
                label: ui.s('keepPraying'),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              const SizedBox(height: 10),
              PillButton(
                label: ui.s('leave'),
                style: PillStyle.secondary,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _openOptions() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => _OptionsSheet(
        onEnd: () async {
          Navigator.of(sheetContext).pop();
          await _app.abandon();
          if (mounted) Navigator.of(context).pop();
        },
      ),
    );
  }

  String _sectionLabel(Ui ui, RosaryStep step) {
    final decade = step.decade;
    if (decade != null) return ui.s('decade', {'n': decade + 1});
    final section = (step as PrayerStep).section;
    return section == Section.closing ? ui.s('closingPrayers') : ui.s('openingPrayers');
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final step = _steps[_index];
    final isMystery = step is MysteryStep;
    final setTitle = app.content.mysterySet(widget.session.set).title;
    final textScale = _textScales[app.textSize];
    final isLast = _index == _steps.length - 1;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        backgroundColor: isMystery ? AppColors.primaryDeep : AppColors.canvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.close_rounded,
                      tooltip: ui.s('close'),
                      dark: isMystery,
                      onPressed: _confirmLeave,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            setTitle,
                            style: AppText.small(
                                color: isMystery ? AppColors.onPrimaryMuted : AppColors.inkSecondary),
                          ),
                          Text(
                            _sectionLabel(ui, step),
                            style: AppText.heading(
                                color: isMystery ? AppColors.onPrimary : AppColors.ink),
                          ),
                        ],
                      ),
                    ),
                    CircleIconButton(
                      icon: Icons.more_horiz_rounded,
                      tooltip: ui.s('sessionOptions'),
                      dark: isMystery,
                      onPressed: _openOptions,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _go(1),
                  onHorizontalDragEnd: (details) {
                    final v = details.primaryVelocity ?? 0;
                    if (v < -200) _go(1);
                    if (v > 200) _go(-1);
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey(_index),
                      child: switch (step) {
                        MysteryStep m => _MysteryPage(step: m, app: app),
                        PrayerStep p => _PrayerPage(step: p, app: app, textScale: textScale),
                      },
                    ),
                  ),
                ),
              ),
              _BottomBar(
                ui: ui,
                index: _index,
                total: _steps.length,
                isLast: isLast,
                dark: isMystery,
                onBack: _index > 0 ? () => _go(-1) : null,
                onNext: () => _go(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MysteryPage extends StatelessWidget {
  const _MysteryPage({required this.step, required this.app});

  final MysteryStep step;
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final ui = app.ui;
    final mystery = app.content.mysterySet(step.set).mysteries[step.decade];
    final label = ui.s('mysteryLabel', {
      'ordinal': ui.list('ordinals')[step.decade],
      'set': ui.sub('setShort', step.set.name),
    });
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
      child: Column(
        children: [
          DecadeBar(current: step.decade, dark: true, label: ui.s('decade', {'n': step.decade + 1})),
          const SizedBox(height: 22),
          Overline(label, color: AppColors.gold),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              mystery.title,
              textAlign: TextAlign.center,
              style: AppText.serif(34, lineHeight: 40, color: AppColors.onPrimary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ui.s('fruitLine', {'fruit': mystery.fruit}),
            textAlign: TextAlign.center,
            style: AppText.serif(20,
                lineHeight: 28, weight: FontWeight.w500, italic: true, color: AppColors.onPrimaryMuted),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.onPrimaryFaint,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Overline('${ui.s('scripture')} · ${mystery.scriptureRef}', color: AppColors.onPrimaryMuted),
                const SizedBox(height: 8),
                Text(
                  '“${mystery.scriptureText}”',
                  style: AppText.serif(19,
                      lineHeight: 27, weight: FontWeight.w500, italic: true, color: AppColors.onPrimary),
                ),
                const SizedBox(height: 16),
                Overline(ui.s('reflection'), color: AppColors.onPrimaryMuted),
                const SizedBox(height: 6),
                Text(mystery.reflection, style: AppText.body(color: AppColors.onPrimary)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(ui.s('tapToBegin'), style: AppText.small(color: AppColors.onPrimaryMuted)),
        ],
      ),
    );
  }
}

class _PrayerPage extends StatelessWidget {
  const _PrayerPage({required this.step, required this.app, required this.textScale});

  final PrayerStep step;
  final AppState app;
  final double textScale;

  @override
  Widget build(BuildContext context) {
    final ui = app.ui;
    final prayer = app.content.prayer(step.prayer);
    final bead = step.bead;
    String? counter;
    String? intention;
    if (step.prayer == PrayerId.hailMary && bead != null) {
      if (step.section == Section.decade) {
        counter = ui.s('ofTen', {'n': bead});
      } else {
        counter = ui.s('ofThree', {'n': bead});
        final intentions = ui.list('introIntentions');
        if (bead - 1 < intentions.length) intention = intentions[bead - 1];
      }
    }
    // Long prayers (Creed, closing prayer) get a smaller size so they fit.
    final long = prayer.text.length > 320;
    final size = (long ? 20.0 : 25.0) * textScale;
    final lineHeight = (long ? 28.0 : 36.0) * textScale;
    final position = beadPosition(step);
    final decade = step.decade;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      child: Column(
        children: [
          if (intention != null) ...[
            Text(
              intention,
              textAlign: TextAlign.center,
              style: AppText.serif(19,
                  lineHeight: 26, weight: FontWeight.w500, italic: true, color: AppColors.inkSecondary),
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(color: Color(0x121E2433), blurRadius: 20, offset: Offset(0, 6)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Overline(prayer.title)),
                          if (counter != null)
                            Text(counter, style: AppText.small(color: AppColors.accentText)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          prayer.text,
                          style: AppText.serif(size, lineHeight: lineHeight, weight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (decade != null) ...[
            DecadeBar(current: decade, label: ui.s('decade', {'n': decade + 1})),
            const SizedBox(height: 12),
          ],
          BeadStrand(position: position, label: counter ?? prayer.title),
          const SizedBox(height: 10),
          Text(ui.s('tapToContinue'), style: AppText.small()),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.ui,
    required this.index,
    required this.total,
    required this.isLast,
    required this.dark,
    required this.onBack,
    required this.onNext,
  });

  final Ui ui;
  final int index;
  final int total;
  final bool isLast;
  final bool dark;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dark ? AppColors.primaryDeep : AppColors.surface,
        border: Border(
          top: BorderSide(color: dark ? AppColors.onPrimaryFaint : AppColors.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.chevron_left_rounded),
                label: Text(ui.s('back')),
                style: TextButton.styleFrom(
                  foregroundColor: dark ? AppColors.onPrimary : AppColors.primaryText,
                  minimumSize: const Size(44, 48),
                ),
              ),
              Expanded(
                child: Text(
                  ui.s('stepOf', {'n': index + 1, 'total': total}),
                  textAlign: TextAlign.center,
                  style: AppText.small(color: dark ? AppColors.onPrimaryMuted : AppColors.inkSecondary),
                ),
              ),
              PillButton(
                label: isLast ? ui.s('finish') : ui.s('next'),
                style: dark ? PillStyle.light : PillStyle.primary,
                expand: false,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionsSheet extends StatelessWidget {
  const _OptionsSheet({required this.onEnd});

  final Future<void> Function() onEnd;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final sizes = ui.list('textSizes');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ui.s('sessionOptions'), style: AppText.heading()),
            const SizedBox(height: 16),
            Text(ui.s('textSize'), style: AppText.bodyStrong()),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: [
                for (var i = 0; i < sizes.length; i++)
                  ButtonSegment<int>(value: i, label: Text(sizes[i])),
              ],
              selected: {app.textSize},
              showSelectedIcon: false,
              onSelectionChanged: (s) => app.setTextSize(s.first),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: ui.s('endSession'),
              style: PillStyle.secondary,
              onPressed: onEnd,
            ),
          ],
        ),
      ),
    );
  }
}
