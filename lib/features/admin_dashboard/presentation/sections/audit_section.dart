import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';

/// Every admin change, newest first.
class AuditSection extends ConsumerWidget {
  const AuditSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.admin;
    return AdminPageList<List<AdminAuditEntry>>(
      value: ref.watch(adminAuditProvider),
      onRefresh: () => ref.refresh(adminAuditProvider.future),
      rows: (all) => [
        if (all.isEmpty)
          AppEmptyState(
              icon: Icons.history_rounded,
              title: s.auditEmpty,
              subtitle: s.auditEmptyHint,
              compact: true),
        ...withLines([for (final e in all) _row(context, e)]),
      ],
    );
  }

  Widget _row(BuildContext context, AdminAuditEntry e) {
    final s = context.s.admin;
    final id = e.targetId ?? '';
    final target = e.targetTable == 'platform_settings' && id.isNotEmpty
        ? s.settingName(id)
        : [
            if (e.targetTable != null) s.auditTarget(e.targetTable),
            if (id.isNotEmpty) id.length >= 8 ? AppFormat.orderCode(id) : id,
          ].join(' ');
    return Tooltip(
      message: AppFormat.dateTime(context, e.createdAt),
      child: AdminRow(
        key: ValueKey(e.id),
        title: s.auditAction(e.action),
        strong: false,
        lines: [
          [e.actorName ?? s.system, if (target.isNotEmpty) target].join(' · '),
        ],
        side: AppFormat.timeAgo(context, e.createdAt),
      ),
    );
  }
}
