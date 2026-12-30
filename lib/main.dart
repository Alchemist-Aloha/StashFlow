import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:stash_app_flutter/features/setup/presentation/providers/recents_preview_provider.dart';
import 'package:stash_app_flutter/core/utils/l10n_extensions.dart';
import 'package:stash_app_flutter/core/presentation/providers/app_language_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_flutter/core/data/preferences/preferences_cache.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'core/data/cache/app_cache_service.dart';
import 'core/data/services/server_error_logs.dart';
import 'features/navigation/presentation/router.dart';
import 'core/data/preferences/secure_storage_provider.dart';
import 'core/data/preferences/shared_preferences_provider.dart';
import 'core/utils/app_log_store.dart';
import 'core/utils/pip_mode.dart';
import 'core/utils/media_handler.dart';
import 'core/utils/root_app_runner.dart' as root_app_runner;

import 'package:audio_service/audio_service.dart';
import 'package:audio_service_mpris/audio_service_mpris.dart';
import 'package:graphql/client.dart';

import 'core/utils/desktop_window.dart';

import 'core/presentation/theme/app_theme.dart';
import 'core/presentation/theme/theme_mode_provider.dart';
import 'core/presentation/theme/theme_color_provider.dart';
import 'core/presentation/theme/true_black_provider.dart';
import 'core/presentation/theme/font_family_provider.dart';
import 'core/presentation/providers/layout_settings_provider.dart';
import 'app/presentation/widgets/app_lock_gate.dart';
import 'app/presentation/widgets/server_error_notice.dart';
import 'features/navigation/presentation/widgets/side_system_bar_inset.dart';
import 'core/data/graphql/deferred_graphql_store.dart';
import 'core/data/graphql/graphql_client.dart';
import 'core/data/graphql/graphql_exception.dart';
import 'core/data/auth/server_certificate_policy.dart';
import 'core/tv/android_tv_provider.dart';

import 'core/utils/environment.dart';
import 'app/composition/app_config_settings_registry.dart';
import 'core/data/app_config/app_config_providers.dart';

StashMediaHandler _buildMediaHandler() => StashMediaHandler();

Future<void> main() async {
  final startupStopwatch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'CTranslate2',
      'SentencePiece',
      'sherpa-onnx',
      'ONNX Runtime',
      'Silero VAD',
      'Whisper',
      'OPUS-MT',
    ], await rootBundle.loadString('asset/licenses/local_captions.txt'));
    yield LicenseEntryWithLineBreaks(
      ['Stash performer placeholders'],
      await rootBundle.loadString('asset/licenses/performer_placeholders.txt'),
    );
  });

  try {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      try {
        await DesktopWindow.instance.initialize();
      } on Object catch (e, stackTrace) {
        AppLogStore.instance.addError('main', e, stackTrace, source: 'main');
        // Startup fallbacks must also handle binding and plugin errors.
      }
    }

    // Increase Flutter's in-memory image cache so more decoded thumbnails stay
    // resident during aggressive prefetching and fast scrolling.
    // Tune these values based on available memory and observed behavior.
    try {
      PaintingBinding.instance.imageCache.maximumSize = 500;
      PaintingBinding.instance.imageCache.maximumSizeBytes =
          200 * 1024 * 1024; // 200 MB
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError('main', error, stackTrace, source: 'main');
      // Startup fallbacks must also handle binding and plugin errors.
      // Ignore if PaintingBinding isn't available in some test environments.
    }
    PipMode.initialize();
    final isAndroidTv = await AndroidTvPlatform.detect();
    if (isAndroidTv) {
      AndroidTvPlatform.initialize();
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
    }

    if (!isTestMode) {
      try {
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux) {
          // The MPRIS beta disables transport controls unless configured.
          AudioServiceMpris.init(
            dBusName:
                'com.github.alchemistaloha.stash_app_flutter.channel.audio',
            identity: 'StashFlow Playback',
            canControl: true,
            canPlay: true,
            canPause: true,
            canGoNext: true,
            canGoPrevious: true,
          );
        }
        mediaHandler = await AudioService.init(
          builder: _buildMediaHandler,
          config: const AudioServiceConfig(
            androidNotificationChannelId:
                'com.github.alchemistaloha.stash_app_flutter.channel.audio',
            androidNotificationChannelName: 'StashFlow Playback',
            androidNotificationOngoing: false,
            // Leaving foreground lets dismiss() remove the notification.
            androidStopForegroundOnPause: true,
          ),
        );
      } on Object catch (e, stackTrace) {
        AppLogStore.instance.addError('main', e, stackTrace, source: 'main');
        // Startup fallbacks must also handle binding and plugin errors.

        // Fallback or handle gracefully
      }
    }

    final sharedPreferences = await openPreferences();
    installServerCertificatePolicy(sharedPreferences);

    AppLogStore.instance.isEnabled =
        sharedPreferences.getBool('enable_debug_logging') ?? false;

    final secureStorage = AppSecureStorage(
      sharedPreferences: sharedPreferences,
    );
    ServerErrorLogs.instance = ServerErrorLogs(secureStorage)
      ..configure(sharedPreferences);
    final graphqlStore = DeferredGraphqlStore();

    // Migrate API key from SharedPreferencesWithCache to Secure Storage if needed.
    if (sharedPreferences.containsKey('server_api_key')) {
      final oldApiKey = sharedPreferences.getString('server_api_key');
      if (oldApiKey != null && oldApiKey.isNotEmpty) {
        await secureStorage.write(key: 'server_api_key', value: oldApiKey);
      }
      await sharedPreferences.remove('server_api_key');
    }

    final oldDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (AppLogStore.instance.isEnabled) {
        if (message != null) {
          AppLogStore.instance.add(message, source: 'debugPrint');
        }
        oldDebugPrint(message, wrapWidth: wrapWidth);
      }
    };

    FlutterError.onError = (FlutterErrorDetails details) {
      AppLogStore.instance.add(
        details.exceptionAsString(),
        source: 'flutter_error',
      );
      FlutterError.presentError(details);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      AppLogStore.instance.add('$error\n$stack', source: 'unhandled_error');
      return false;
    };

    unawaited(_enforceStartupCacheLimits(sharedPreferences));

    _runRootApp(
      ProviderScope(
        // Screens offer Retry instead of silently starting another deadline.
        retry: (count, error) => error is GraphQLConnectionFailure
            ? null
            : ProviderContainer.defaultRetry(count, error),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
          appConfigSettingsProvider.overrideWithValue(
            const AppConfigSettingsRegistry(),
          ),
          secureStorageProvider.overrideWithValue(secureStorage),
          graphqlCacheStoreProvider.overrideWithValue(graphqlStore),
          androidTvModeProvider.overrideWithValue(isAndroidTv),
        ],
        child: const MyApp(),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      startupStopwatch.stop();
      debugPrint(
        'Startup: first frame rendered in ${startupStopwatch.elapsedMilliseconds}ms',
      );
      unawaited(_attachPersistentGraphqlStore(graphqlStore));
    });
  } on Object catch (error, stackTrace) {
    // Startup fallbacks must also handle binding and plugin errors.
    AppLogStore.instance.add('$error\n$stackTrace', source: 'startup_error');
    _runRootApp(StartupErrorApp(error: error, stackTrace: stackTrace));
  }
}

void _runRootApp(Widget app) => root_app_runner.runRootApp(app);

Future<void> _attachPersistentGraphqlStore(
  DeferredGraphqlStore deferredStore,
) async {
  try {
    if (!kIsWeb) {
      final cacheDir = await getTemporaryDirectory();
      final hivePath = p.join(cacheDir.path, 'stash_graphql_cache');
      HiveStore.init(onPath: hivePath);
    }
    final persistentStore = await HiveStore.open();
    deferredStore.attach(persistentStore);
  } on Object catch (error, stackTrace) {
    // Startup fallbacks must also handle binding and plugin errors.
    debugPrint('Startup: GraphQL cache initialization failed: $error');
    AppLogStore.instance.add(
      '$error\n$stackTrace',
      source: 'graphql_cache_initialization',
    );
  }
}

Future<void> _enforceStartupCacheLimits(
  SharedPreferencesWithCache prefs,
) async {
  final imageLimitMb = prefs.getInt('max_image_cache_size_mb') ?? 500;
  final videoLimitMb = prefs.getInt('max_video_cache_size_mb') ?? 1024;

  debugPrint(
    'Startup: enforcing cache limits image=${imageLimitMb}MB '
    'video=${videoLimitMb}MB',
  );

  try {
    final service = AppCacheService();
    await service.enforceImageCacheLimit(imageLimitMb);
    await service.enforceVideoCacheLimit(videoLimitMb);
    debugPrint('Startup: cache limit enforcement completed');
  } on Object catch (error, stackTrace) {
    // Startup fallbacks must also handle binding and plugin errors.
    debugPrint('Startup: cache limit enforcement failed: $error');
    AppLogStore.instance.add(
      '$error\n$stackTrace',
      source: 'cache_limit_enforcement',
    );
  }
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({
    super.key,
    required this.error,
    required this.stackTrace,
  });

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: supportedAppLocales,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.main_startup_failed,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(context.l10n.main_startup_failed_desc),
                      const SizedBox(height: 16),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: SelectableText('$error\n\n$stackTrace'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A [ScrollBehavior] that also allows mouse drag to scroll, so desktop/web
/// horizontal strips and scroll views respond to click-and-drag with a mouse.
class DesktopScrollBehavior extends MaterialScrollBehavior {
  const DesktopScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.mouse,
  };
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final seedColor = ref.watch(appThemeColorProvider);
    final useTrueBlack = ref.watch(trueBlackEnabledProvider);
    final fontFamily = ref.watch(appFontFamilyProvider).fontFamily;
    final appLocale = ref.watch(appLanguageProvider);

    final cardTitleFontSize = ref.watch(cardTitleFontSizeProvider);
    final performerAvatarSize = ref.watch(performerAvatarSizeProvider);
    final fontSizeFactor = ref.watch(appGlobalScaleProvider);
    final isAndroidTv = ref.watch(androidTvModeProvider);
    ref.watch(recentsPreviewModeProvider);

    return MaterialApp.router(
      routerConfig: router,
      scrollBehavior: const DesktopScrollBehavior(),
      builder: (context, child) {
        if (child == null) {
          return const SizedBox.shrink();
        }
        return AndroidTvScope(
          isAndroidTv: isAndroidTv,
          child: AppLockGate(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (event) {
                // Browsers already map the mouse Back button to their history.
                if (!kIsWeb &&
                    event.kind == PointerDeviceKind.mouse &&
                    event.buttons == kBackMouseButton) {
                  unawaited(
                    router.backButtonDispatcher.invokeCallback(
                      Future<bool>.value(false),
                    ),
                  );
                }
              },
              // media_kit_video's controls still use package:flutter/material
              // and need its Theme and MaterialLocalizations; drop this once
              // dependencies migrate to material_ui.
              // ignore: deprecated_member_use
              child: MaterialUiCompatibilityBridge(
                child: ServerErrorNotice(
                  child: SideSystemBarInset(child: child),
                ),
              ),
            ),
          ),
        );
      },
      onGenerateTitle: (context) => context.l10n.appTitle,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: supportedAppLocales,
      locale: appLocale,
      themeMode: themeMode,
      theme: AppTheme.buildTheme(
        Brightness.light,
        seedColor,
        cardTitleFontSize: cardTitleFontSize,
        performerAvatarSize: performerAvatarSize,
        fontSizeFactor: fontSizeFactor,
        fontFamily: fontFamily,
        isAndroidTv: isAndroidTv,
      ),
      darkTheme: AppTheme.buildTheme(
        Brightness.dark,
        seedColor,
        useTrueBlack: useTrueBlack,
        cardTitleFontSize: cardTitleFontSize,
        performerAvatarSize: performerAvatarSize,
        fontSizeFactor: fontSizeFactor,
        fontFamily: fontFamily,
        isAndroidTv: isAndroidTv,
      ),
    );
  }
}
