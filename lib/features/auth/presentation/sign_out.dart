import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../application/auth_provider.dart';

Future<bool> signOutOrReport(BuildContext context, WidgetRef ref) async {
  await ref.read(authNotifierProvider.notifier).signOut();
  if (!context.mounted) return false;
  final result = ref.read(authNotifierProvider);
  if (result.hasError) {
    AppSnackbar.error(context, result.error);
    return false;
  }
  return true;
}
