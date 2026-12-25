import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dialog.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/busy_overlay.dart';
import '../../../../shared/widgets/error_state_view.dart';
import '../../../../shared/widgets/shimmer_loader.dart';
import '../../../../shared/widgets/unsaved_changes_guard.dart';
import '../../../auth/presentation/biometric_actions.dart';
import '../../../payments/application/payment_provider.dart';
import '../../application/admin_actions.dart';
import '../widgets/admin_rows.dart';

/// The two settings pages.
enum SettingsPart {
  fees(
    switches: ['cash_enabled', 'khalti_enabled', 'esewa_enabled'],
    fields: [
      'default_delivery_fee',
      'commission_percent',
      'rider_share_percent',
      'cod_cash_limit',
    ],
  ),
  app(
    switches: [],
    fields: [
      'min_app_version',
      'latest_app_version',
      'terms_version',
      'app_update_url',
    ],
  );

  const SettingsPart({required this.switches, required this.fields});

  final List<String> switches;
  final List<String> fields;
}

final _semver = RegExp(r'^\d+\.\d+\.\d+$');

int _compareVersions(String a, String b) {
  final x = a.split('.').map(int.parse).toList();
  final y = b.split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i].compareTo(y[i]);
  }
  return 0;
}

class SettingsSection extends ConsumerWidget {
  const SettingsSection(this.part, {super.key});

  final SettingsPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(platformSettingsProvider);
    if (async.hasValue) {
      final data = async.requireValue;
      return _SettingsForm(
        key: ValueKey(Object.hashAll(
            [part, for (final e in data.entries) '${e.key}=${e.value}'])),
        part: part,
        initial: data,
      );
    }
    if (async.hasError) {
      return AppErrorState(
          error: async.error,
          onRetry: () => ref.invalidate(platformSettingsProvider));
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
      children: [
        for (var i = 0; i < 5; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: AppShimmer(
                height: 56,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
          ),
      ],
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({super.key, required this.part, required this.initial});
  final SettingsPart part;
  final Map<String, String> initial;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, bool> _switches = {
    for (final k in widget.part.switches) k: _wasOn(k),
  };
  late final Map<String, TextEditingController> _text = {
    for (final k in widget.part.fields) k: TextEditingController(text: _was(k)),
  };
  bool _saving = false;

  bool _wasOn(String key) =>
      (widget.initial[key] ?? 'true').toLowerCase() == 'true';
  String _was(String key) => (widget.initial[key] ?? '').trim();

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> get _changed => {
        for (final MapEntry(:key, value: on) in _switches.entries)
          if (on != _wasOn(key)) key: '$on',
        for (final MapEntry(:key, value: field) in _text.entries)
          if (field.text.trim() != _was(key)) key: field.text.trim(),
      };

  void _discard() => setState(() {
        for (final k in _switches.keys) {
          _switches[k] = _wasOn(k);
        }
        for (final MapEntry(:key, value: field) in _text.entries) {
          field.text = _was(key);
        }
      });

  FieldValidator _range(String field, double min, double max) => (v) {
        final c = context.s.common;
        final t = (v ?? '').trim();
        if (t.isEmpty) return c.required(field);
        final n = double.tryParse(t);
        if (n == null) return c.invalidNumber;
        if (n < min || n > max) {
          return context.s.admin
              .rangeError(min.toStringAsFixed(0), max.toStringAsFixed(0));
        }
        return null;
      };

  String? _version(String? v, String field) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return context.s.common.required(field);
    return _semver.hasMatch(t) ? null : context.s.admin.versionInvalid;
  }

  String? _latestVersion(String? v) {
    final s = context.s.admin;
    final problem = _version(v, s.setLatestVersion);
    if (problem != null) return problem;
    final min = _text['min_app_version']!.text.trim();
    return _semver.hasMatch(min) && _compareVersions(v!.trim(), min) < 0
        ? s.latestBelowMin
        : null;
  }

  String? _link(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? null
        : context.s.admin.updateUrlInvalid;
  }

  Future<void> _save() async {
    final s = context.s.admin;
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    if (_switches.isNotEmpty && !_switches.values.any((on) => on)) {
      AppSnackbar.warning(context, s.atLeastOnePayment);
      return;
    }
    final changed = _changed;
    if (changed.isEmpty) return;
    String line(String key, String value) {
      final shown =
          _switches.containsKey(key) ? (value == 'true' ? s.on : s.off) : value;
      return '${s.settingName(key)}: $shown';
    }

    final ok = await AppDialog.confirm(
      context,
      title: s.saveSettingsTitle,
      message: changed.entries.map((e) => line(e.key, e.value)).join('\n'),
      confirmLabel: s.saveSettingsConfirm,
      icon: Icons.tune_rounded,
    );
    if (!ok || !mounted) return;
    if (!await confirmIdentity(context, ref) || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(adminActionsProvider).saveSettings(changed);
      if (mounted) {
        AppSnackbar.success(context, s.settingsSaved(changed.length));
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dirty = _changed.isNotEmpty;
    return UnsavedChangesGuard(
      // Beside the side menu there is no page to go back to.
      dirty: dirty && !_saving && (ModalRoute.canPopOf(context) ?? false),
      child: BusyOverlay(
        busy: _saving,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(platformSettingsProvider.future),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    children: switch (widget.part) {
                      SettingsPart.fees => _fees(context),
                      SettingsPart.app => _app(context),
                    },
                  ),
                ),
              ),
              if (dirty)
                _SaveBar(saving: _saving, onSave: _save, onDiscard: _discard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _padded(Widget child) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
            AppSpacing.lg, AppSpacing.screenHorizontal, 0),
        child: child,
      );

  Widget _field(
    String key, {
    required String helper,
    required FieldValidator validator,
    TextInputType? keyboard,
    int? maxLength,
  }) {
    final numbers = keyboard != null && keyboard != TextInputType.url;
    return AppTextField(
      label: context.s.admin.settingName(key),
      helper: helper,
      controller: _text[key],
      keyboardType: keyboard,
      maxLength: maxLength,
      inputFormatters: numbers
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
          : null,
      validator: validator,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _number(String key, String helper, double max) => _field(key,
      helper: helper,
      keyboard: const TextInputType.numberWithOptions(decimal: true),
      validator: _range(context.s.admin.settingName(key), 0, max));

  List<Widget> _fees(BuildContext context) {
    final s = context.s.admin;
    return [
      AdminHeading(s.groupPayments, first: true),
      for (final k in widget.part.switches)
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal),
          title: Text(s.settingName(k), style: context.text.bodyLarge),
          value: _switches[k]!,
          onChanged: _saving ? null : (v) => setState(() => _switches[k] = v),
        ),
      AdminHeading(s.groupMoney),
      _padded(_Pair(
        _number('default_delivery_fee', s.setDeliveryFeeHelper, 500),
        _number('cod_cash_limit', s.setCodLimitHelper, 1000000),
      )),
      _padded(_Pair(
        _number('commission_percent', s.percentHelper, 100),
        _number('rider_share_percent', s.percentHelper, 100),
      )),
    ];
  }

  List<Widget> _app(BuildContext context) {
    final s = context.s.admin;
    const numbers = TextInputType.numberWithOptions(decimal: true);
    return [
      AdminLine(s.groupAppHint),
      _padded(_Pair(
        _field('min_app_version',
            helper: s.versionHelper,
            keyboard: numbers,
            validator: (v) => _version(v, s.setMinVersion)),
        _field('latest_app_version',
            helper: s.versionHelper,
            keyboard: numbers,
            validator: _latestVersion),
      )),
      _padded(_field('terms_version',
          helper: s.setTermsHelper,
          maxLength: 40,
          validator: context.validators.text(s.setTermsVersion, max: 40))),
      _padded(_field('app_update_url',
          helper: s.setUpdateUrlHelper,
          keyboard: TextInputType.url,
          validator: _link)),
    ];
  }
}

/// Appears once something was changed.
class _SaveBar extends StatelessWidget {
  const _SaveBar(
      {required this.saving, required this.onSave, required this.onDiscard});

  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
          color: p.surface, border: Border(top: BorderSide(color: p.border))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal, vertical: AppSpacing.md),
          child: AdminDecision(
            no: AppButton(
              label: context.s.admin.discard,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: saving ? null : onDiscard,
            ),
            yes: AppButton(
              label: context.s.common.saveChanges,
              size: AppButtonSize.medium,
              isLoading: saving,
              onPressed: onSave,
            ),
          ),
        ),
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.a, this.b);
  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < 520) {
          return Column(
              children: [a, const SizedBox(height: AppSpacing.lg), b]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: a),
          const SizedBox(width: AppSpacing.lg),
          Expanded(child: b),
        ]);
      });
}
