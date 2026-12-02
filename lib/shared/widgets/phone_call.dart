import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/user_message.dart';
import '../../core/l10n/s.dart';
import 'app_snackbar.dart';

Future<void> callPhoneNumber(BuildContext context, String phone) async {
  final uri = Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), ''));
  final failMessage = context.s.ops.couldNotCall;
  var ok = false;
  try {
    ok = await launchUrl(uri);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    AppSnackbar.error(context, UserFacingException(failMessage));
  }
}
