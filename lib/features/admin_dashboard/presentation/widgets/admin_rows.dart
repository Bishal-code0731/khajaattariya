import 'package:flutter/material.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

const _side = AppSpacing.screenHorizontal;

/// Puts a thin line between the rows of one list.
List<Widget> withLines(Iterable<Widget> rows) => [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) const Divider(height: 1, indent: _side, endIndent: _side),
        row,
      ],
    ];

class AdminHeading extends StatelessWidget {
  const AdminHeading(this.title, {super.key, this.first = false});

  final String title;
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            _side, first ? AppSpacing.screenHorizontal : 26, _side, 2),
        child:
            Semantics(header: true, child: Text(title, style: context.text.h2)),
      );
}

/// A calm sentence where a list would be.
class AdminLine extends StatelessWidget {
  const AdminLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
            _side, AppSpacing.md, _side, AppSpacing.sm),
        child: Text(text, style: context.text.secondary),
      );
}

/// One order, refund, person or change: words on the left, amount on the
/// right, buttons below when there is something to decide.
class AdminRow extends StatelessWidget {
  const AdminRow({
    super.key,
    required this.title,
    this.strong = true,
    this.picture,
    this.lines = const [],
    this.link,
    this.warning,
    this.problem,
    this.amount,
    this.side,
    this.sideLate = false,
    this.opens = false,
    this.selected = false,
    this.onTap,
    this.actions,
  });

  final String title;

  /// Names are bold; finished rows are not.
  final bool strong;
  final Widget? picture;
  final List<String> lines;

  /// Green words at the start of the last line, for what a tap opens.
  final String? link;

  /// Something to look at, in marigold.
  final String? warning;

  /// Something wrong, in red.
  final String? problem;
  final String? amount;

  /// Under the amount: what is going on and since when.
  final String? side;
  final bool sideLate;

  /// Shows an arrow, for rows that open a page or sheet.
  final bool opens;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final top = Row(
      crossAxisAlignment: opens && lines.length < 2
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (picture != null) ...[
          picture!,
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(child: _words(context)),
        if (opens) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.chevron_right_rounded, color: p.textSecondary),
        ],
      ],
    );
    final words = Padding(
      padding: EdgeInsets.fromLTRB(
          _side, actions == null ? 11 : 14, _side, actions == null ? 11 : 0),
      child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 34), child: top),
    );
    return Material(
      color: selected ? p.brandSoft : Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              button: onTap != null,
              selected: selected ? true : null,
              child: InkWell(onTap: onTap, child: words),
            ),
          ),
          if (actions != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  _side, AppSpacing.md, _side, AppSpacing.screenHorizontal),
              child: DefaultTextStyle.merge(style: text.body, child: actions!),
            ),
        ],
      ),
    );
  }

  Widget _words(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final shown = [
      for (final l in lines)
        if (l.trim().isNotEmpty) l
    ];
    final sideText = side == null
        ? null
        : Text(side!, style: sideLate ? text.offer : text.secondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(title, style: strong ? text.h3 : text.bodyLarge),
            ),
            if (amount != null) ...[
              const SizedBox(width: AppSpacing.md),
              Text(amount!, style: strong ? text.price : text.bodyLarge),
            ] else if (sideText != null && shown.isEmpty) ...[
              const SizedBox(width: AppSpacing.md),
              sideText,
            ],
          ],
        ),
        for (final (i, line) in shown.indexed)
          if (i == 0 && sideText != null)
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.md,
                children: [
                  Text(line, style: text.secondary),
                  sideText,
                ],
              ),
            )
          else if (i == shown.length - 1 && link != null)
            Text.rich(
              TextSpan(children: [
                TextSpan(text: '$link ', style: text.link),
                TextSpan(text: line),
              ]),
              style: text.secondary,
            )
          else
            Text(line, style: text.secondary),
        if (sideText != null && shown.isEmpty && amount != null) sideText,
        if (warning != null) Text(warning!, style: text.offer),
        if (problem != null)
          Text(problem!, style: text.label.copyWith(color: p.error)),
      ],
    );
  }
}

/// "Say no" and "Approve" side by side, the second one wider.
class AdminDecision extends StatelessWidget {
  const AdminDecision({super.key, this.no, required this.yes});

  final Widget? no;
  final Widget yes;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: LayoutBuilder(builder: (context, c) {
            // Large text on a small phone needs the same room for both.
            final tight =
                c.maxWidth < MediaQuery.textScalerOf(context).scale(260);
            return Row(children: [
              if (no != null) ...[
                Expanded(flex: tight ? 13 : 10, child: no!),
                const SizedBox(width: 10),
              ],
              Expanded(flex: 13, child: yes),
            ]);
          }),
        ),
      );
}
