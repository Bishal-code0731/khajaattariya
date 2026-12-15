import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/error_state_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../home/domain/models/menu_option.dart';
import '../../application/menu_options_providers.dart';
import '../../domain/models/owner_menu_item.dart';

class MenuOptionsSheet extends ConsumerStatefulWidget {
  const MenuOptionsSheet({super.key, required this.item});

  final OwnerMenuItem item;

  static Future<void> show(BuildContext context, OwnerMenuItem item) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: context.palette.surface,
        builder: (_) => FractionallySizedBox(
          heightFactor: 0.9,
          child: MenuOptionsSheet(item: item),
        ),
      );

  @override
  ConsumerState<MenuOptionsSheet> createState() => _MenuOptionsSheetState();
}

class _MenuOptionsSheetState extends ConsumerState<MenuOptionsSheet> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(ownerOptionGroupsProvider(widget.item.id));
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addGroup() async {
    final result = await showDialog<(String, bool, int)>(
        context: context, builder: (_) => const _GroupDialog());
    if (result == null) return;
    final (name, required, max) = result;
    await _run(() => ref.read(menuOptionsRepositoryProvider).addGroup(
        widget.item.id,
        name: name,
        minSelect: required ? 1 : 0,
        maxSelect: max));
  }

  Future<void> _addChoice(MenuOptionGroup group) async {
    final result = await showDialog<(String, double)>(
        context: context, builder: (_) => const _ChoiceDialog());
    if (result == null) return;
    await _run(() => ref
        .read(menuOptionsRepositoryProvider)
        .addOption(group.id, name: result.$1, priceDelta: result.$2));
  }

  Future<void> _deleteOption(MenuOption option) async {
    final ok = await AppDialog.confirm(context,
        title: context.s.ops.deleteChoiceTitle(option.name),
        confirmLabel: context.s.common.delete,
        destructive: true,
        icon: Icons.delete_outline_rounded);
    if (!ok) return;
    await _run(
        () => ref.read(menuOptionsRepositoryProvider).deleteOption(option.id));
  }

  Future<void> _deleteGroup(MenuOptionGroup group) async {
    final ok = await AppDialog.confirm(context,
        title: context.s.ops.deleteGroupTitle,
        confirmLabel: context.s.common.delete,
        destructive: true,
        icon: Icons.delete_outline_rounded);
    if (!ok) return;
    await _run(
        () => ref.read(menuOptionsRepositoryProvider).deleteGroup(group.id));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    final p = context.palette;
    final async = ref.watch(ownerOptionGroupsProvider(widget.item.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.dishOptionsTitle(widget.item.name),
                  style: context.text.h2),
              const SizedBox(height: AppSpacing.xs),
              Text(s.dishOptionsHint, style: context.text.secondary),
            ],
          ),
        ),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: async.when(
            loading: () => const Center(child: AppLoader()),
            error: (e, _) => AppErrorState(
                error: e,
                onRetry: () =>
                    ref.invalidate(ownerOptionGroupsProvider(widget.item.id))),
            data: (groups) => ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl),
              children: [
                if (groups.isEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text(s.noOptionGroups, style: context.text.caption),
                  ),
                for (final g in groups) ...[
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: [
                          Expanded(
                            child: Text(g.name, style: context.text.h3),
                          ),
                          IconButton(
                            tooltip: context.s.common.delete,
                            icon: Icon(Icons.delete_outline_rounded,
                                color: p.error),
                            onPressed: _busy ? null : () => _deleteGroup(g),
                          ),
                        ]),
                        Text(
                          [
                            if (g.isRequired) s.groupRequired,
                            '${s.groupMax}: ${g.maxSelect}',
                          ].join(' · '),
                          style: context.text.caption,
                        ),
                        if (g.options.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Text(s.groupEmpty,
                                style: context.text.caption
                                    .copyWith(color: p.warning)),
                          ),
                        for (final o in g.options)
                          Row(children: [
                            Expanded(
                              child: Text(
                                o.priceDelta > 0
                                    ? '${o.name} (+${AppFormat.money(context, o.priceDelta)})'
                                    : o.name,
                                style: context.text.body,
                              ),
                            ),
                            Switch(
                              value: o.isAvailable,
                              onChanged: _busy
                                  ? null
                                  : (v) => _run(() => ref
                                      .read(menuOptionsRepositoryProvider)
                                      .setOptionAvailable(o.id, v)),
                            ),
                            IconButton(
                              tooltip: context.s.common.remove,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: _busy ? null : () => _deleteOption(o),
                            ),
                          ]),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AppButton(
                            label: s.addChoice,
                            leadingIcon: Icons.add_rounded,
                            variant: AppButtonVariant.text,
                            size: AppButtonSize.small,
                            expand: false,
                            onPressed: _busy ? null : () => _addChoice(g),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppButton(
                  label: s.addGroup,
                  leadingIcon: Icons.playlist_add_rounded,
                  variant: AppButtonVariant.outline,
                  onPressed: _busy ? null : _addGroup,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupDialog extends StatefulWidget {
  const _GroupDialog();

  @override
  State<_GroupDialog> createState() => _GroupDialogState();
}

class _GroupDialogState extends State<_GroupDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _required = true;
  int _max = 1;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    return AlertDialog(
      title: Text(s.addGroup),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: s.groupName,
              hint: s.groupNameHint,
              controller: _name,
              maxLength: 60,
              autofocus: true,
              validator: (v) => (v ?? '').trim().isEmpty ? s.nameNeeded : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.groupRequired),
              value: _required,
              onChanged: (v) => setState(() => _required = v),
            ),
            Row(children: [
              Expanded(child: Text(s.groupMax)),
              IconButton(
                icon: const Icon(Icons.remove_rounded),
                onPressed: _max > 1 ? () => setState(() => _max--) : null,
              ),
              Text('$_max', style: context.text.h3),
              IconButton(
                icon: const Icon(Icons.add_rounded),
                onPressed: _max < 10 ? () => setState(() => _max++) : null,
              ),
            ]),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.s.common.cancel)),
        FilledButton(
          onPressed: () {
            if (!(_form.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop((_name.text.trim(), _required, _max));
          },
          child: Text(context.s.common.add),
        ),
      ],
    );
  }
}

class _ChoiceDialog extends StatefulWidget {
  const _ChoiceDialog();

  @override
  State<_ChoiceDialog> createState() => _ChoiceDialogState();
}

class _ChoiceDialogState extends State<_ChoiceDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController(text: '0');

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.ops;
    return AlertDialog(
      title: Text(s.addChoice),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: s.choiceName,
              hint: s.choiceNameHint,
              controller: _name,
              maxLength: 60,
              autofocus: true,
              validator: (v) => (v ?? '').trim().isEmpty ? s.nameNeeded : null,
            ),
            AppTextField(
              label: s.extraPrice,
              controller: _price,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              validator: (v) {
                final n = double.tryParse((v ?? '').trim());
                return n == null || n < 0 || n > 10000 ? s.priceInvalid : null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.s.common.cancel)),
        FilledButton(
          onPressed: () {
            if (!(_form.currentState?.validate() ?? false)) return;
            Navigator.of(context)
                .pop((_name.text.trim(), double.parse(_price.text.trim())));
          },
          child: Text(context.s.common.add),
        ),
      ],
    );
  }
}
