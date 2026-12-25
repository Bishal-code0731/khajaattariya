import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/l10n/strings/admin_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../auth/presentation/biometric_actions.dart';
import '../../application/admin_actions.dart';
import '../../application/admin_providers.dart';
import '../../application/admin_queries.dart';
import '../../domain/admin_models.dart';
import '../widgets/admin_busy.dart';
import '../widgets/admin_filter_bar.dart';
import '../widgets/admin_page_list.dart';
import '../widgets/admin_rows.dart';
import '../widgets/admin_sheet.dart';

String _role(AdminStrings s, String role) => switch (role) {
      'restaurant' => s.roleRestaurant,
      'rider' => s.roleRider,
      'admin' => s.roleAdmin,
      _ => s.roleCustomer,
    };

/// Everyone with an account: search, pick a role, and open one to ban them.
class UsersSection extends ConsumerStatefulWidget {
  const UsersSection({super.key});

  @override
  ConsumerState<UsersSection> createState() => _UsersSectionState();
}

class _UsersSectionState extends ConsumerState<UsersSection> {
  final _search = TextEditingController();
  String _query = '';
  String? _roleFilter;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  void _clear() {
    _debounce?.cancel();
    setState(() {
      _search.clear();
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final AdminUserQuery query = (search: _query, role: _roleFilter);
    final users = ref.watch(adminUsersProvider(query));
    final list = users.valueOrNull ?? const <AdminUser>[];
    final counts = ref.watch(adminUserCountsProvider).valueOrNull;
    int count(String role) =>
        counts?.of(role) ?? list.where((u) => u.role == role).length;
    final total = counts?.total ?? list.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
              AppSpacing.md, AppSpacing.screenHorizontal, AppSpacing.xs),
          child: AppSearchField(
            hint: s.searchUsers,
            controller: _search,
            onChanged: _onSearch,
            onClear: _query.isEmpty ? null : _clear,
          ),
        ),
        AdminFilterBar<String?>(
          selected: _roleFilter,
          onSelected: (v) => setState(() => _roleFilter = v),
          options: [
            AdminFilterOption(null, s.all, count: total),
            for (final (role, label) in [
              (UserRole.customer, s.rolesCustomers),
              (UserRole.restaurant, s.rolesRestaurants),
              (UserRole.rider, s.rolesRiders),
              (UserRole.admin, s.rolesAdmins),
            ])
              AdminFilterOption(role.name, label, count: count(role.name)),
          ],
        ),
        Expanded(
          child: AdminPageList<List<AdminUser>>(
            key: ValueKey(query),
            value: users,
            onRefresh: () {
              ref.invalidate(adminUserCountsProvider);
              return ref.refresh(adminUsersProvider(query).future);
            },
            rows: (all) => [
              if (all.isEmpty)
                AppEmptyState(
                  icon: Icons.person_search_rounded,
                  title: total == 0 ? s.usersEmpty : s.noResults,
                  subtitle: total == 0 ? null : s.noResultsHint,
                  compact: true,
                ),
              ...withLines([
                for (final u in all) _row(context, u),
              ]),
              if (all.length >= adminUserPageSize)
                AdminLine(s.usersCappedHint(adminUserPageSize)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, AdminUser u) {
    final s = context.s.admin;
    final isSelf = u.id == ref.read(adminRepositoryProvider).currentUserId;
    return AdminRow(
      key: ValueKey(u.id),
      title: u.fullName.isEmpty ? s.unknown : u.fullName,
      lines: [
        [
          isSelf ? '${_role(s, u.role)} (${s.you})' : _role(s, u.role),
          u.phone == null || u.phone!.isEmpty
              ? s.noPhone
              : AppFormat.phone(u.phone!),
        ].join(' · '),
      ],
      problem: u.isActive ? null : s.banned,
      warning: u.failedDeliveries > 0
          ? context.s.ops.failedDeliveriesTag(u.failedDeliveries)
          : null,
      opens: true,
      onTap: () => showAdminSheet(context, _UserSheet(u, isSelf: isSelf)),
    );
  }
}

class _UserSheet extends ConsumerStatefulWidget {
  const _UserSheet(this.user, {required this.isSelf});
  final AdminUser user;
  final bool isSelf;

  @override
  ConsumerState<_UserSheet> createState() => _UserSheetState();
}

class _UserSheetState extends ConsumerState<_UserSheet> with AdminBusy {
  Future<void> _toggle() async {
    final s = context.s.admin;
    final u = widget.user;
    final name = u.fullName.isEmpty ? s.unknown : u.fullName;
    final banning = u.isActive;
    final ok = await AppDialog.confirm(
      context,
      title: banning ? s.banTitle(name) : s.unbanTitle(name),
      message: banning ? s.banMessage : s.unbanMessage,
      confirmLabel: banning ? s.ban : s.unban,
      destructive: banning,
      icon: banning ? Icons.block_rounded : Icons.lock_open_rounded,
    );
    if (!ok || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
    final done = await runAction('toggle',
        () => ref.read(adminActionsProvider).setUserActive(u.id, !banning),
        success: banning ? s.userBanned : s.userUnbanned);
    if (done && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.admin;
    final u = widget.user;
    return AdminSheetBody(
      name: u.fullName.isEmpty ? s.unknown : u.fullName,
      lines: [
        widget.isSelf ? '${_role(s, u.role)} (${s.you})' : _role(s, u.role),
        s.joined(AppFormat.date(context, u.createdAt)),
        if (!u.isActive) s.banned,
        if (u.failedDeliveries > 0)
          context.s.ops.failedDeliveriesTag(u.failedDeliveries),
      ],
      phone: u.phone,
      children: [
        if (!widget.isSelf)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: AppButton(
              label: u.isActive ? s.ban : s.unban,
              variant: u.isActive
                  ? AppButtonVariant.outline
                  : AppButtonVariant.primary,
              textColor: u.isActive ? context.palette.error : null,
              size: AppButtonSize.medium,
              isLoading: busy == 'toggle',
              onPressed: isBusy ? null : _toggle,
            ),
          ),
      ],
    );
  }
}
