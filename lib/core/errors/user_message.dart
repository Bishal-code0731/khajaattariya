import 'dart:async';
import 'package:flutter/widgets.dart';
import '../backend/supabase/supabase_error_mapper.dart';
import '../l10n/s.dart';
import '../l10n/strings/common_strings.dart';

/// An error whose message is already safe and friendly to show as-is.
class UserFacingException implements Exception {
  const UserFacingException(this.message);
  final String message;
  @override
  String toString() => message;
}

enum AppErrorKind {
  generic,
  invalidLogin,
  codeInvalid,
  profileMissing,
  orderTaken
}

/// A known failure whose text comes from the app's translations.
class AppError implements Exception {
  const AppError(this.kind);
  final AppErrorKind kind;
  @override
  String toString() => 'AppError.${kind.name}';
}

/// True when the phone could not reach the server at all.
bool isNetworkError(Object? error) {
  if (error == null || error is UserFacingException) return false;
  final text = error.toString().toLowerCase();
  return const [
    'socketexception',
    'failed host lookup',
    'clientexception',
    'network is unreachable',
    'xmlhttprequest error',
    'connection refused',
  ].any(text.contains);
}

/// The one way to turn any error into text for the user.
String userMessage(BuildContext context, Object? error) =>
    userMessageFor(context.s.common, error);

String userMessageFor(CommonStrings c, Object? error) {
  if (error == null) return c.errGeneric;
  if (error is String) return error.isEmpty ? c.errGeneric : error;
  if (error is UserFacingException) return error.message;
  if (error is AppError) {
    return switch (error.kind) {
      AppErrorKind.generic => c.errGeneric,
      AppErrorKind.invalidLogin => c.errInvalidLogin,
      AppErrorKind.codeInvalid => c.errOtpInvalid,
      AppErrorKind.profileMissing => c.errProfileMissing,
      AppErrorKind.orderTaken => c.errOrderTaken,
    };
  }
  final backend = mapSupabaseError(error, c);
  if (backend != null) return backend;
  if (error is TimeoutException) return c.errTimeout;

  if (isNetworkError(error)) return c.errNoInternet;

  // Plain `Exception('…')` thrown by our own code carries a readable message.
  final raw = error.toString();
  if (raw.startsWith('Exception: ')) {
    final msg = raw.substring('Exception: '.length);
    if (msg.length <= 160 && !msg.contains('{') && !msg.contains('Error')) {
      return msg;
    }
  }
  return c.errGeneric;
}
