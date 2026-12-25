import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_top_bar.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/text_tabs.dart';
import '../../../support/application/support_provider.dart';
import '../../../support/domain/models/ticket_model.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';
import '../widgets/ticket_thread.dart';

enum _Filter {
  open,
  inProgress,
  done,
  all;

  bool has(TicketModel t) => switch (this) {
        open => t.status == TicketStatus.open,
        inProgress => t.status == TicketStatus.inProgress,
        done =>
          t.status == TicketStatus.resolved || t.status == TicketStatus.closed,
        all => true,
      };
}

/// What customers wrote. On a wide screen the conversation is beside the list.
class SupportSection extends ConsumerStatefulWidget {
  const SupportSection({super.key});

  @override
  ConsumerState<SupportSection> createState() => _SupportSectionState();
}

class _SupportSectionState extends ConsumerState<SupportSection> {
  _Filter _filter = _Filter.open;
  String? _selectedId;

  void _open(TicketModel t, bool split) {
    if (split) {
      setState(() => _selectedId = t.id);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => _TicketPage(ticketId: t.id, initial: t)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final async = ref.watch(allTicketsProvider);
    final all = async.valueOrNull ?? const <TicketModel>[];

    return LayoutBuilder(builder: (context, c) {
      final split = c.maxWidth >= 860;
      final list = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextTabs(
            tabs: [
              TextTab(s.ticketOpen, count: all.where(_Filter.open.has).length),
              TextTab(s.ticketInProgress,
                  count: all.where(_Filter.inProgress.has).length),
              TextTab(s.ticketResolved),
              TextTab(s.all),
            ],
            index: _filter.index,
            onChanged: (i) => setState(() => _filter = _Filter.values[i]),
          ),
          Expanded(
            child: AdminPageList<List<TicketModel>>(
              key: ValueKey(_filter),
              value: async,
              onRefresh: () => ref.refresh(allTicketsProvider.future),
              rows: (tickets) {
                final shown = tickets.where(_filter.has).toList();
                return [
                  if (shown.isEmpty)
                    AppEmptyState(
                        icon: Icons.mark_email_read_outlined,
                        title: s.ticketsEmpty,
                        subtitle: s.ticketsEmptyHint,
                        compact: true),
                  ...withLines([
                    for (final t in shown)
                      _row(context, t,
                          selected: split && t.id == _selectedId,
                          onTap: () => _open(t, split)),
                  ]),
                ];
              },
            ),
          ),
        ],
      );
      if (!split) return list;

      final selected = all.where((t) => t.id == _selectedId).firstOrNull;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 380, child: list),
          VerticalDivider(width: 1, color: context.palette.border),
          Expanded(
            child: selected == null
                ? AppEmptyState(
                    icon: Icons.forum_outlined,
                    title: s.selectTicket,
                    compact: true)
                : TicketThread(key: ValueKey(selected.id), ticket: selected),
          ),
        ],
      );
    });
  }

  Widget _row(BuildContext context, TicketModel t,
      {required bool selected, required VoidCallback onTap}) {
    final s = context.s.admin;
    return AdminRow(
      key: ValueKey(t.id),
      title: t.subject,
      lines: [
        t.customerName ?? s.unknown,
        t.message,
        if (_filter == _Filter.all) ticketStatusLabel(s, t.status),
      ],
      side: AppFormat.timeAgo(context, t.createdAt),
      problem: t.priority == 'urgent' ? s.priorityUrgent : null,
      warning: t.priority == 'high' ? s.priorityHigh : null,
      selected: selected,
      onTap: onTap,
    );
  }
}

/// One conversation on its own page, on a phone.
class _TicketPage extends ConsumerWidget {
  const _TicketPage({required this.ticketId, required this.initial});
  final String ticketId;
  final TicketModel initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(allTicketsProvider).valueOrNull;
    final ticket =
        tickets?.where((t) => t.id == ticketId).firstOrNull ?? initial;
    return Scaffold(
      appBar: AppTopBar(
        title: context.s.admin.conversation,
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(top: false, child: TicketThread(ticket: ticket)),
    );
  }
}
