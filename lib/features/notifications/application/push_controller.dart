import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/enums/user_role.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/utils/firebase_start.dart';
import '../../auth/application/auth_provider.dart';
import '../data/supabase/supabase_push_token_repository.dart';
import '../domain/push_token_repository.dart';
import 'notification_provider.dart';
import 'push_routing.dart';

part 'push_controller.g.dart';

const _tag = 'push';

final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

@riverpod
PushTokenRepository pushTokenRepository(Ref ref) =>
    SupabasePushTokenRepository();

bool get _pushSupported =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

@Riverpod(keepAlive: true)
class PushController extends _$PushController {
  final _subs = <StreamSubscription<dynamic>>[];
  String? _userId;
  UserRole? _role;
  String? _token;
  Map<String, dynamic>? _pendingTap;

  @override
  void build() {
    var disposed = false;
    ref.onDispose(() {
      disposed = true;
      for (final s in _subs) {
        s.cancel();
      }
    });
    if (!_pushSupported) return;
    ref.watch(firebaseReadyProvider).then((_) {
      if (!disposed && Firebase.apps.isNotEmpty) _listen();
    });
  }

  void _listen() {
    final messaging = FirebaseMessaging.instance;
    _subs
      ..add(FirebaseMessaging.onMessage.listen(_onForeground))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen((m) => _onTap(m.data)))
      ..add(messaging.onTokenRefresh.listen((token) {
        _token = token;
        final userId = _userId;
        if (userId != null) _save(userId, token);
      }));
    messaging.getInitialMessage().then((m) {
      if (m != null) _onTap(m.data);
    }).catchError((Object e) {
      AppLogger.warning(_tag, 'initial message failed: $e');
    });
    messaging.setForegroundNotificationPresentationOptions(
        alert: false, badge: true, sound: true);

    ref.listen(authStateProvider, (_, next) {
      final user = next.valueOrNull;
      if (user == null) {
        _userId = null;
        _role = null;
        return;
      }
      _role = user.userRole;
      if (user.id != _userId) {
        _userId = user.id;
        _register(user.id);
      }
      final pending = _pendingTap;
      if (pending != null) {
        _pendingTap = null;
        _onTap(pending);
      }
    }, fireImmediately: true);
  }

  Future<void> _register(String userId) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
          alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        AppLogger.info(_tag, 'notifications not allowed on this device');
        return;
      }
      final vapidKey = dotenv.env['FCM_WEB_VAPID_KEY']?.trim();
      if (kIsWeb && (vapidKey == null || vapidKey.isEmpty)) {
        AppLogger.info(_tag, 'web push skipped: FCM_WEB_VAPID_KEY not set');
        return;
      }
      final token =
          await messaging.getToken(vapidKey: kIsWeb ? vapidKey : null);
      if (token == null || _userId != userId) return;
      _token = token;
      await _save(userId, token);
    } catch (e) {
      AppLogger.warning(_tag, 'registration failed: $e');
    }
  }

  Future<void> _save(String userId, String token) async {
    try {
      await ref.read(pushTokenRepositoryProvider).saveToken(userId, token);
    } catch (e) {
      AppLogger.warning(_tag, 'saving token failed: $e');
    }
  }

  Future<void> unregister() async {
    final userId = _userId;
    final token = _token;
    _userId = null;
    _role = null;
    if (userId == null || token == null) return;
    try {
      await ref.read(pushTokenRepositoryProvider).clearToken(userId, token);
    } catch (e) {
      AppLogger.warning(_tag, 'clearing token failed: $e');
    }
  }

  void _onTap(Map<String, dynamic> data) {
    final role = _role;
    if (role == null) {
      _pendingTap = data;
      return;
    }
    final id = data['notification_id'] as String?;
    if (id != null) {
      ref.read(notificationActionsProvider).markRead(id).catchError((_) {});
    }
    final route = routeForPush(data, role);
    Future.delayed(const Duration(milliseconds: 1500), () {
      ref.read(appRouterProvider).push(route);
    });
  }

  void _onForeground(RemoteMessage message) {
    final messenger = rootMessengerKey.currentState;
    final context = rootMessengerKey.currentContext;
    final title = message.notification?.title;
    final body = message.notification?.body;
    if (messenger == null ||
        context == null ||
        (title == null && body == null)) {
      return;
    }
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surface,
        duration: const Duration(seconds: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.border),
        ),
        content: Row(children: [
          Icon(Icons.notifications_active_rounded, color: p.brand),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title,
                      style:
                          textTheme.titleSmall?.copyWith(color: p.textPrimary)),
                if (body != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * .4),
                    child: SingleChildScrollView(
                      child: Text(body,
                          style: textTheme.bodySmall
                              ?.copyWith(color: p.textSecondary)),
                    ),
                  ),
              ],
            ),
          ),
        ]),
        action: SnackBarAction(
          label: context.s.ops.pushView,
          textColor: p.brand,
          onPressed: () => _onTap(message.data),
        ),
      ));
  }
}
