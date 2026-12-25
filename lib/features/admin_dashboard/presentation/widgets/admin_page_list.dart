import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/error_state_view.dart';
import '../../../../shared/widgets/shimmer_loader.dart';

/// Scrolling body of an admin page: loading, failed, or its rows with pull to
/// refresh.
class AdminPageList<T> extends StatelessWidget {
  const AdminPageList({
    super.key,
    required this.value,
    required this.onRefresh,
    required this.rows,
  });

  final AsyncValue<T> value;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(T data) rows;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: rows(value.requireValue),
        ),
      );
    }
    if (value.hasError) {
      return AppErrorState(error: value.error, onRetry: onRefresh);
    }
    return const AppShimmerCardList(count: 6, itemHeight: 48);
  }
}
