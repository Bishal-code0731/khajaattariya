import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/user_message.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/router/route_names.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/phone_call.dart';

Future<void> openAddressInMaps(BuildContext context, String address) async {
  final query = address.toLowerCase().contains('attariya')
      ? address
      : '$address, Attariya, Kailali';
  final uri = Uri.https(
      'www.google.com', '/maps/search/', {'api': '1', 'query': query});
  final failMessage = context.s.rider.couldNotOpenMaps;
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    AppSnackbar.error(context, UserFacingException(failMessage));
  }
}

Future<void> callPhone(BuildContext context, String phone) =>
    callPhoneNumber(context, phone);

Future<void> contactSupport(BuildContext context, String? supportPhone) async {
  if (supportPhone != null) {
    await callPhone(context, supportPhone);
  } else {
    await context.push(RouteNames.support);
  }
}
