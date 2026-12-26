import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/backend/supabase/secure_session_storage.dart';
import 'core/l10n/app_language.dart';
import 'core/network/retry_queue_flusher_provider.dart';
import 'core/responsive/responsive.dart';
import 'core/router/app_router.dart';
import 'core/router/browser_back.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/crash_reporter.dart';
import 'core/utils/firebase_start.dart';
import 'features/auth/presentation/biometric_actions.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/home/application/restaurant_provider.dart';
import 'features/notifications/application/push_controller.dart';
import 'features/payments/application/khalti_return_controller.dart';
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
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.lightTextHint),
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

/// Push and crash reports are extras: ordering must work without them.
Future<void> _startFirebase() async {
  try {
    await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform)
        .timeout(const Duration(seconds: 8));
    await CrashReporter.init();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e, stack) {
    AppLogger.error('firebase', e, stack);
  }
}

Future<void> main() async {
  var appStarted = false;
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    _installGlobalErrorHandlers();

    late final ProviderContainer container;
    setUpBrowserBack(
        () => appStarted && closeTopOf(container.read(appRouterProvider)));
    // One container for both runApp calls, so that nothing starts over.
    final firebase = Completer<void>();
    Future<void> startFirebase() =>
        _startFirebase().whenComplete(firebase.complete);
    container = ProviderContainer(overrides: [
      ...await savedChoices(),
      firebaseReadyProvider.overrideWithValue(firebase.future),
    ]);
    runApp(UncontrolledProviderScope(
        container: container, child: const BootSplashApp()));

    // On the website Firebase is one more download, so there the first page
    // doesn't wait for it.
    await Future.wait(
        [dotenv.load(fileName: '.env'), if (!kIsWeb) startFirebase()]);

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
    if (kIsWeb) {
      // On its way while the first page is still being built.
      container.read(restaurantsProvider);
      container.read(categoriesProvider);
    }
    runApp(UncontrolledProviderScope(
        container: container, child: const KhajaAttariyaApp()));
    appStarted = true;
    if (kIsWeb) await startFirebase();
  }, (error, stack) {
    AppLogger.error('main', error, stack);
    CrashReporter.record(error, stack, fatal: true);
    if (!appStarted) runApp(_StartupErrorApp(error: error));
  });
}

/// The appearance and language chosen on this device. Read before the first
/// screen, so that it never starts in another one and then changes.
Future<List<Override>> savedChoices() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return [
      themeNotifierProvider.overrideWith(() => ThemeNotifier.saved(prefs)),
      languageNotifierProvider
          .overrideWith(() => LanguageNotifier.saved(prefs)),
    ];
  } catch (e, stack) {
    AppLogger.error('saved choices', e, stack);
    return const [];
  }
}

const _localizations = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

final _locales = [for (final l in AppLanguage.values) l.locale];

class BootSplashApp extends ConsumerWidget {
  const BootSplashApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageNotifierProvider);
    final nepali = language == AppLanguage.ne;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(nepali: nepali),
      darkTheme: AppTheme.dark(nepali: nepali),
      themeMode: ref.watch(themeNotifierProvider).flutterThemeMode,
      locale: language.locale,
      supportedLocales: _locales,
      localizationsDelegates: _localizations,
      // Without routes: a navigator of its own would reset the browser's address,
      // and a reload would always end on Home.
      builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).withClampedTextScale(),
          child: const SplashScreen()),
    );
  }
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
                          fontSize: 13, color: AppColors.lightTextHint),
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
    listenForBiometricOffer(ref, router);
    final themeMode = ref.watch(themeNotifierProvider);
    ref.watch(retryQueueFlusherProvider);
    ref.watch(pushControllerProvider);
    ref.watch(khaltiReturnProvider);
    final language = ref.watch(languageNotifierProvider);
    final nepali = language == AppLanguage.ne;

    return MaterialApp.router(
      title: 'Khaja Attariya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(nepali: nepali),
      darkTheme: AppTheme.dark(nepali: nepali),
      themeMode: themeMode.flutterThemeMode,
      locale: language.locale,
      supportedLocales: _locales,
      localizationsDelegates: _localizations,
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
