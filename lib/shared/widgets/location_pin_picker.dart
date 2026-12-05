import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/l10n/s.dart';
import '../../core/network/place_search.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/place_search_provider.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_snackbar.dart';
import 'app_text_field.dart';

const attariyaCenter = LatLng(28.7500, 80.5900);
const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _userAgent = 'com.khajaattariya.khajaattariya';

Future<LatLng?> showLocationPinPicker(BuildContext context,
        {LatLng? initial}) =>
    Navigator.of(context).push<LatLng>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => LocationPinPickerScreen(initial: initial),
    ));

class LocationPinPickerScreen extends ConsumerStatefulWidget {
  const LocationPinPickerScreen({super.key, this.initial});

  final LatLng? initial;

  @override
  ConsumerState<LocationPinPickerScreen> createState() =>
      _LocationPinPickerScreenState();
}

class _LocationPinPickerScreenState
    extends ConsumerState<LocationPinPickerScreen> {
  final _map = MapController();
  final _searchCtrl = TextEditingController();
  bool _locating = false;
  bool _searching = false;
  List<PlaceResult>? _results;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchCtrl.text.trim();
    if (query.length < 2 || _searching) return;
    FocusScope.of(context).unfocus();
    final failed = context.s.common.placeSearchFailed;
    final language = Localizations.localeOf(context).languageCode;
    setState(() => _searching = true);
    try {
      final results =
          await ref.read(placeSearchProvider).search(query, language: language);
      if (mounted) setState(() => _results = results);
    } catch (_) {
      if (mounted) AppSnackbar.warning(context, failed);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _results = null);
  }

  void _goTo(PlaceResult place) {
    _map.move(place.point, 17);
    setState(() => _results = null);
  }

  Future<void> _useMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    final message = context.s.common.locationUnavailable;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      final allowed = permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
      if (!allowed || !await Geolocator.isLocationServiceEnabled()) {
        throw StateError('location unavailable');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _map.move(LatLng(position.latitude, position.longitude), 17);
    } catch (_) {
      if (mounted) AppSnackbar.warning(context, message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.s.common;
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(c.pickerTitle)),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.initial ?? attariyaCenter,
              initialZoom: widget.initial == null ? 14 : 17,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                  urlTemplate: _tileUrl, userAgentPackageName: _userAgent),
            ],
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Icon(Icons.location_on_rounded,
                    size: 48, color: p.brand, semanticLabel: c.mapPin),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: AppCard(
                    elevated: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(c.pickerHint, style: context.text.caption),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: c.useMyLocation,
                          leadingIcon: Icons.my_location_rounded,
                          variant: AppButtonVariant.outline,
                          isLoading: _locating,
                          onPressed: _useMyLocation,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: c.confirmMapPin,
                          leadingIcon: Icons.check_rounded,
                          onPressed: () =>
                              Navigator.of(context).pop(_map.camera.center),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(context.s.orders.mapAttribution,
                            textAlign: TextAlign.center,
                            style: context.text.caption),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: _SearchPanel(
                  controller: _searchCtrl,
                  searching: _searching,
                  results: _results,
                  onSearch: _search,
                  onClear: _clearSearch,
                  onEdited: () {
                    if (_results != null) setState(() => _results = null);
                  },
                  onPick: _goTo,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    required this.controller,
    required this.searching,
    required this.results,
    required this.onSearch,
    required this.onClear,
    required this.onPick,
    required this.onEdited,
  });

  final TextEditingController controller;
  final bool searching;
  final List<PlaceResult>? results;
  final VoidCallback onSearch;
  final VoidCallback onClear;
  final ValueChanged<PlaceResult> onPick;
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context) {
    final c = context.s.common;
    final p = context.palette;
    final found = results;
    return AppCard(
      elevated: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: c.searchPlace,
            hint: c.searchPlaceHint,
            controller: controller,
            prefixIcon: Icons.search_rounded,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => onSearch(),
            onChanged: (_) => onEdited(),
            suffix: searching
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : IconButton(
                    tooltip: found == null ? c.searchPlace : c.clearSearch,
                    icon: Icon(found == null
                        ? Icons.arrow_forward_rounded
                        : Icons.close_rounded),
                    onPressed: found == null ? onSearch : onClear,
                  ),
          ),
          if (found != null) ...[
            const SizedBox(height: AppSpacing.sm),
            if (found.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(c.noPlacesFound, style: context.text.caption),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: found.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: p.border),
                  itemBuilder: (context, i) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.place_outlined, color: p.brand),
                    title: Text(found[i].name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.body),
                    onTap: () => onPick(found[i]),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class LocationPinField extends StatelessWidget {
  const LocationPinField(
      {super.key, required this.value, required this.onChanged});

  final LatLng? value;
  final ValueChanged<LatLng?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showLocationPinPicker(context, initial: value);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.s.common;
    final p = context.palette;
    final pin = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(c.mapPin, style: context.text.labelSecondary),
        const SizedBox(height: AppSpacing.xs),
        Text(c.mapPinHint, style: context.text.caption),
        const SizedBox(height: AppSpacing.sm),
        if (pin != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: SizedBox(
              height: 140,
              child: FlutterMap(
                key: ValueKey(pin),
                options: MapOptions(
                  initialCenter: pin,
                  initialZoom: 16,
                  interactionOptions:
                      const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(
                      urlTemplate: _tileUrl, userAgentPackageName: _userAgent),
                  MarkerLayer(markers: [
                    Marker(
                      point: pin,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: Icon(Icons.location_on_rounded,
                          size: 40, color: p.brand),
                    ),
                  ]),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: c.changeMapPin,
                  leadingIcon: Icons.edit_location_alt_outlined,
                  variant: AppButtonVariant.outline,
                  size: AppButtonSize.medium,
                  onPressed: () => _pick(context),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppButton(
                label: c.remove,
                variant: AppButtonVariant.text,
                color: p.error,
                size: AppButtonSize.medium,
                expand: false,
                onPressed: () => onChanged(null),
              ),
            ],
          ),
        ] else
          AppButton(
            label: c.addMapPin,
            leadingIcon: Icons.add_location_alt_outlined,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: () => _pick(context),
          ),
      ],
    );
  }
}
