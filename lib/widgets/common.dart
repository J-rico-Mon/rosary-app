import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/rosary.dart';
import '../theme/app_theme.dart';

enum PillStyle { primary, secondary, ghost, light }

/// The rounded 56 px button used across the design.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = PillStyle.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillStyle style;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, BorderSide side) = switch (style) {
      PillStyle.primary => (AppColors.primary, AppColors.onPrimary, BorderSide.none),
      PillStyle.secondary => (
          AppColors.surface,
          AppColors.ink,
          BorderSide(color: AppColors.border, width: 1.5)
        ),
      PillStyle.ghost => (Colors.transparent, AppColors.primaryText, BorderSide.none),
      PillStyle.light => (AppColors.surface, AppColors.ink, BorderSide.none),
    };
    final shape = StadiumBorder(side: side);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: SizedBox(
          height: 56,
          width: expand ? double.infinity : null,
          child: Material(
            color: bg,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  widthFactor: 1,
                  child: Text(label, style: AppText.label(color: fg), textAlign: TextAlign.center),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 44 px round button with an icon, like the close and options buttons.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.dark = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// For dark backgrounds.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          color: dark ? Colors.transparent : AppColors.surface,
          shape: CircleBorder(
            side: BorderSide(color: dark ? AppColors.onPrimaryFaint : AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: dark ? AppColors.onPrimary : AppColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small upper-case label.
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color});

  final String text;

  /// Defaults to the secondary ink color.
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppText.overline(color: color));
}

/// A rounded card with the design's border.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 22,
    this.borderColor,
    this.borderWidth = 1,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Defaults to the border color.
  final Color? borderColor;
  final double borderWidth;

  /// Defaults to the surface color.
  final Color? color;

  // A Material (not a plain colored box), so switches, list tiles and tap
  // ripples inside the card draw correctly.
  @override
  Widget build(BuildContext context) => Material(
        color: color ?? AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: borderColor ?? AppColors.border, width: borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      );
}

/// Row with an icon tile, a title, an optional subtitle and a chevron.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.selected = false,
  });

  final Widget icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? AppColors.gold : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: IconTheme(
                    data: IconThemeData(color: AppColors.accentText, size: 22),
                    child: icon,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.heading()),
                      if (subtitle != null) Text(subtitle!, style: AppText.small()),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(Icons.chevron_right_rounded, color: AppColors.inkSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's rosary mark: a loop of beads with a small cross.
class RosaryIcon extends StatelessWidget {
  const RosaryIcon({super.key, this.size = 24, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? AppColors.ink;
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _RosaryPainter(c)),
    );
  }
}

class _RosaryPainter extends CustomPainter {
  _RosaryPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = s * 0.073
      ..strokeCap = StrokeCap.round;
    final center = Offset(s / 2, s * 0.39);
    final r = s * 0.26;
    // Eleven beads around the loop, leaving the bottom open for the strand.
    for (var i = 1; i < 12; i++) {
      final a = math.pi / 2 + i * 2 * math.pi / 12;
      canvas.drawCircle(center + Offset(math.cos(a) * r, math.sin(a) * r), s * 0.052, fill);
    }
    canvas.drawLine(Offset(s / 2, center.dy + r + s * 0.03), Offset(s / 2, s * 0.95), stroke);
    canvas.drawLine(Offset(s * 0.41, s * 0.8), Offset(s * 0.59, s * 0.8), stroke);
  }

  @override
  bool shouldRepaint(covariant _RosaryPainter oldDelegate) => oldDelegate.color != color;
}

/// A plain cross, for the Sorrowful Mysteries and the crucifix.
class CrossIcon extends StatelessWidget {
  const CrossIcon({super.key, this.size = 24, this.color, this.strokeWidth});

  final double size;
  final Color? color;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? AppColors.ink;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size * 0.8, size),
        painter: _CrossPainter(c, strokeWidth ?? size * 0.08),
      ),
    );
  }
}

class _CrossPainter extends CustomPainter {
  _CrossPainter(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width / 2, width), Offset(size.width / 2, size.height - width), p);
    canvas.drawLine(
        Offset(width, size.height * 0.32), Offset(size.width - width, size.height * 0.32), p);
  }

  @override
  bool shouldRepaint(covariant _CrossPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.width != width;
}

/// Five segments showing which decade you are in.
class DecadeBar extends StatelessWidget {
  const DecadeBar({super.key, required this.current, this.dark = false, this.label});

  /// 0-4; segments before it are done.
  final int current;
  final bool dark;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Container(
              width: i == current ? 40 : 24,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: i < current
                    ? AppColors.gold
                    : i == current
                        ? (dark ? AppColors.onPrimary : AppColors.primaryText)
                        : (dark ? AppColors.onPrimaryFaint : AppColors.border),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The physical rosary for the current step: the opening strand or one decade.
class BeadStrand extends StatelessWidget {
  const BeadStrand({super.key, required this.position, this.label});

  final BeadPosition position;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final pieces = position.pieces;
    final gap = position.strand == Strand.decade ? 9.0 : 14.0;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 32,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var i = 0; i < pieces.length; i++) ...[
              if (i > 0) SizedBox(width: i == 1 ? gap + 6 : gap),
              _piece(pieces[i], i),
            ],
          ],
        ),
      ),
    );
  }

  Widget _piece(RosaryPiece piece, int i) {
    final isCurrent = i == position.current;
    final isDone = !isCurrent && i < position.prayed;
    if (piece == RosaryPiece.crucifix) {
      return CrossIcon(
        size: 26,
        strokeWidth: 2.4,
        color: isCurrent ? AppColors.primaryText : (isDone ? AppColors.gold : AppColors.inkSecondary),
      );
    }
    if (piece == RosaryPiece.centerpiece) {
      return Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: isCurrent ? AppColors.primaryText : (isDone ? AppColors.goldFill : Colors.transparent),
            border: Border.all(
              color: isCurrent ? AppColors.primaryText : (isDone ? AppColors.gold : AppColors.inkSecondary),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
    }
    final big = piece == RosaryPiece.ourFather;
    if (isCurrent) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: AppColors.primaryText,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.accentSoft, width: 4, strokeAlign: BorderSide.strokeAlignOutside),
        ),
      );
    }
    final size = big ? 16.0 : 12.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? AppColors.goldFill : (big ? Colors.transparent : AppColors.border),
        border: big && !isDone ? Border.all(color: AppColors.inkSecondary, width: 2) : null,
      ),
    );
  }
}

/// Seven day dots for the current week, Monday first.
class WeekDots extends StatelessWidget {
  const WeekDots({
    super.key,
    required this.prayedDays,
    required this.today,
    required this.letters,
    required this.dayNames,
    this.dark = false,
  });

  final Set<String> prayedDays;
  final DateTime today;

  /// Monday-first letters, e.g. M T W T F S S.
  final List<String> letters;

  /// Sunday-first full names, for screen readers.
  final List<String> dayNames;
  final bool dark;

  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++) _day(DateTime(monday.year, monday.month, monday.day + i), i),
      ],
    );
  }

  Widget _day(DateTime date, int i) {
    final prayed = prayedDays.contains(_key(date));
    final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
    final Color fill;
    if (prayed) {
      fill = AppColors.goldFill;
    } else if (isToday) {
      fill = dark ? Colors.transparent : AppColors.surface;
    } else {
      fill = dark ? AppColors.onPrimaryFaint : AppColors.subtle;
    }
    final name = dayNames.isEmpty ? '' : dayNames[date.weekday % 7];
    return Semantics(
      label: name,
      checked: prayed,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: isToday && !prayed
                  ? Border.all(color: dark ? AppColors.onPrimary : AppColors.primaryText, width: 2)
                  : null,
            ),
            child: prayed
                ? Icon(Icons.check_rounded, size: 18, color: dark ? AppColors.ink : AppColors.onPrimary)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            i < letters.length ? letters[i] : '',
            style: AppText.sans(
              11,
              weight: FontWeight.w500,
              color: dark
                  ? (prayed || isToday ? AppColors.onPrimary : AppColors.onPrimaryMuted)
                  : (isToday ? AppColors.ink : AppColors.inkSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
