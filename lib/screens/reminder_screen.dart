import 'package:material_ui/material_ui.dart';

import '../content/content.dart';
import '../engine/reminder_plan.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// "Every day", "5 days a week" or "No days picked".
String reminderDaysSummary(Ui ui, ReminderSettings r) {
  final n = r.dayCount;
  if (n == 7) return ui.s('everyDay');
  if (n == 0) return ui.s('noDays');
  return ui.s('daysAWeek', {'n': n});
}

/// Daily reminder: pick a time and the days. Follows the Reminder screen in the design.
class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late ReminderSettings _draft;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = AppScope.read(context).reminder;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _draft.hour, minute: _draft.minute),
    );
    if (picked != null && mounted) setState(() => _draft = _draft.copyWith(minutes: picked.hour * 60 + picked.minute));
  }

  Future<void> _save({required bool enabled}) async {
    setState(() => _saving = true);
    final app = AppScope.read(context);
    final ui = app.ui;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final allowed = await app.setReminder(_draft.copyWith(enabled: enabled));
    if (!mounted) return;
    if (enabled) {
      messenger.showSnackBar(SnackBar(
        content: Text(allowed
            ? ui.s('reminderSaved', {'time': formatTime(_draft.minutes)})
            : ui.s('reminderDenied')),
      ));
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final ui = app.ui;
    final wasOn = app.reminder.enabled;
    final slots = ui.list('reminderSlots');
    final letters = ui.list('weekdayLetters');
    final weekdays = ui.list('weekdays');
    final now = DateTime.now();
    final preview = app.reminderFor(DateTime(now.year, now.month, now.day, _draft.hour, _draft.minute));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: Icons.close_rounded,
                    tooltip: ui.s('close'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  Semantics(
                    header: true,
                    child: Text(ui.s('reminderQuestion'), style: AppText.title()),
                  ),
                  const SizedBox(height: 8),
                  Text(ui.s('reminderIntro'), style: AppText.body(color: AppColors.inkSecondary)),
                  const SizedBox(height: 28),
                  Center(
                    child: Semantics(
                      button: true,
                      hint: ui.s('reminderPickTime'),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _pickTime,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: Text(formatTime(_draft.minutes), style: AppText.serif(56, lineHeight: 64)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      for (var i = 0; i < reminderPresets.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _SlotChip(
                            label: i < slots.length ? slots[i] : '',
                            time: formatTime(reminderPresets[i]).split(' ').first,
                            selected: _draft.minutes == reminderPresets[i],
                            onTap: () => setState(() => _draft = _draft.copyWith(minutes: reminderPresets[i])),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  _CustomTimeRow(
                    label: ui.s('customTime'),
                    hint: ui.s('customTimeHint'),
                    // Selected when the time isn't one of the four quick picks.
                    time: reminderPresets.contains(_draft.minutes) ? null : formatTime(_draft.minutes),
                    onTap: _pickTime,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(child: Overline(ui.s('repeatOn'))),
                      Text(reminderDaysSummary(ui, _draft), style: AppText.small(color: AppColors.accentText)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 7; i++)
                        _DayToggle(
                          letter: i < letters.length ? letters[i] : '',
                          // weekdays starts on Sunday; these toggles start on Monday.
                          name: weekdays.length == 7 ? weekdays[(i + 1) % 7] : '',
                          on: _draft.days[i],
                          onTap: () => setState(() {
                            final days = [..._draft.days];
                            days[i] = !days[i];
                            _draft = _draft.copyWith(days: days);
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SurfaceCard(
                    radius: 18,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.notifications_none_rounded, color: AppColors.accentText, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(preview.title, style: AppText.bodyStrong()),
                              const SizedBox(height: 2),
                              Text(preview.body, style: AppText.small()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  PillButton(
                    label: ui.s('remindMe'),
                    onPressed: _saving || _draft.dayCount == 0 ? null : () => _save(enabled: true),
                  ),
                  const SizedBox(height: 4),
                  PillButton(
                    label: wasOn ? ui.s('reminderTurnOff') : ui.s('notNow'),
                    style: PillStyle.ghost,
                    onPressed: _saving
                        ? null
                        : wasOn
                            ? () => _save(enabled: false)
                            : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.label, required this.time, required this.selected, required this.onTap});

  final String label;
  final String time;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.onPrimary : AppColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              children: [
                Text(time, style: AppText.label(color: fg)),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.sans(12, lineHeight: 16, color: selected ? AppColors.onPrimaryMuted : AppColors.inkSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Custom time": opens the clock to pick any time. Shows the time once picked.
class _CustomTimeRow extends StatelessWidget {
  const _CustomTimeRow({required this.label, required this.hint, required this.time, required this.onTap});

  final String label;
  final String hint;

  /// The picked time, or null when one of the quick picks is selected.
  final String? time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = time != null;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.schedule_rounded,
                    size: 20, color: selected ? AppColors.onPrimary : AppColors.accentText),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label,
                      style: AppText.bodyStrong(color: selected ? AppColors.onPrimary : AppColors.ink)),
                ),
                Text(
                  time ?? hint,
                  style: selected
                      ? AppText.label(color: AppColors.onPrimary)
                      : AppText.small(),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded,
                    color: selected ? AppColors.onPrimaryMuted : AppColors.inkSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({required this.letter, required this.name, required this.on, required this.onTap});

  final String letter;
  final String name;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: name,
      toggled: on,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: on ? AppColors.goldFill : AppColors.surface,
        shape: CircleBorder(side: on ? BorderSide.none : BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Text(
                letter,
                style: AppText.sans(14,
                    weight: FontWeight.w600,
                    color: on ? AppColors.ink : AppColors.inkSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
