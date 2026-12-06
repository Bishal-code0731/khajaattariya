import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/backend/supabase/secure_session_storage.dart';
import 'core/l10n/app_language.dart';
import 'core/network/retry_queue_flusher_provider.dart';
import 'core/responsive/responsive.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/crash_reporter.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/notifications/application/push_controller.dart';
import 'firebase_options.dart';
import 'shared/providers/theme_provider.dart';
import 'shared/widgets/update_gate.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

Widget _errorScreenBuilder(FlutterErrorDetails details) {
  return Material(
    child: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong on this screen.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 8),
                Text(
                  details.exceptionAsString(),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.textHint),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

void _installGlobalErrorHandlers() {
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.error('FlutterError', details.exceptionAsString(), details.stack);
    CrashReporter.recordFlutterError(details);
    originalOnError?.call(details);
  };
  ErrorWidget.builder = _errorScreenBuilder;

  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('PlatformDispatcher', error, stack);
    CrashReporter.record(error, stack, fatal: true);
    return true;
  };
}

Future<void> main() async {
  var appStarted = false;
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    _installGlobalErrorHandlers();

    runApp(const ProviderScope(child: BootSplashApp()));

    await Future.wait([
      dotenv.load(fileName: '.env'),
      Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    ]);
    await CrashReporter.init();

    final supabaseUrl = dotenv.env['SUPABASE_URL']!;
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
      authOptions: FlutterAuthClientOptions(
        localStorage: kIsWeb
            ? null
            : SecureSessionStorage(
                sessionKey: SecureSessionStorage.keyFor(supabaseUrl)),
      ),
    );

    Supabase.instance.client.auth.onAuthStateChange
        .listen((state) => CrashReporter.setUser(state.session?.user.id));
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    runApp(const ProviderScope(child: KhajaAttariyaApp()));
    appStarted = true;
  }, (error, stack) {
    AppLogger.error('main', error, stack);
    CrashReporter.record(error, stack, fatal: true);
    if (!appStarted) runApp(_StartupErrorApp(error: error));
  });
}

class BootSplashApp extends StatelessWidget {
  const BootSplashApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        onGenerateInitialRoutes: (_) => [_splashRoute()],
        onGenerateRoute: (_) => _splashRoute(),
      );

  static Route<void> _splashRoute() =>
      MaterialPageRoute(builder: (_) => const SplashScreen());
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Material(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: 16),
                  const Text(
                    'Khaja Attariya failed to start.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textHint),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class KhajaAttariyaApp extends ConsumerWidget {
  const KhajaAttariyaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeNotifierProvider);
    ref.watch(retryQueueFlusherProvider);
    ref.watch(pushControllerProvider);
    final language = ref.watch(languageNotifierProvider);

    return MaterialApp.router(
      title: 'Khaja Attariya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode.flutterThemeMode,
      locale: language.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      scaffoldMessengerKey: rootMessengerKey,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).withClampedTextScale(),
          child: UpdateGate(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
