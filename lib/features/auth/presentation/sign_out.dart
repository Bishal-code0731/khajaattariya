import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../shared/scenes/shop_scene.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../application/auth_provider.dart';

Future<bool> signOutOrReport(BuildContext context, WidgetRef ref) async {
  final shutter = ShopShutter.of(context);
  final a = context.s.auth;
  await ref.read(authNotifierProvider.notifier).signOut();
  if (!context.mounted) return false;
  final result = ref.read(authNotifierProvider);
  if (result.hasError) {
    AppSnackbar.error(context, result.error);
    return false;
  }
  shutter?.play(opening: false, title: a.shopGoodbye, note: a.shopLoggedOut);
  return true;
}
