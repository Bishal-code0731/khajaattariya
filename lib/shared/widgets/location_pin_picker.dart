import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../core/l10n/s.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_button.dart';
import 'app_card.dart';
import 'app_snackbar.dart';

const attariyaCenter = LatLng(28.7500, 80.5900);
const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _userAgent = 'com.khajaattariya.khajaattariya';

Future<LatLng?> showLocationPinPicker(BuildContext context,
        {LatLng? initial}) =>
    Navigator.of(context).push<LatLng>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => LocationPinPickerScreen(initial: initial),
    ));

class LocationPinPickerScreen extends StatefulWidget {
  const LocationPinPickerScreen({super.key, this.initial});

  final LatLng? initial;

  @override
  State<LocationPinPickerScreen> createState() =>
      _LocationPinPickerScreenState();
}

class _LocationPinPickerScreenState extends State<LocationPinPickerScreen> {
  final _map = MapController();
  bool _locating = false;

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
              SimpleAttributionWidget(
                source: Text(context.s.orders.mapAttribution),
                alignment: Alignment.topLeft,
                backgroundColor: p.surface,
              ),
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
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
