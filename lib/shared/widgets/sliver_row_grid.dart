import 'package:flutter/material.dart';

/// Grid whose rows are as tall as their content, so long names never have to
/// be cut off.
class SliverRowGrid extends StatelessWidget {
  const SliverRowGrid(
      {super.key,
      required this.columns,
      required this.gap,
      required this.children});

  final int columns;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SliverList.separated(
        itemCount: (children.length / columns).ceil(),
        separatorBuilder: (_, __) => SizedBox(height: gap),
        itemBuilder: (context, row) {
          if (columns == 1) return children[row];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: gap),
                Expanded(
                  child: row * columns + c < children.length
                      ? children[row * columns + c]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          );
        },
      );
}
