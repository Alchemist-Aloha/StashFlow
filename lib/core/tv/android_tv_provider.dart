import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/app_log_store.dart';
import 'tv_key_handler.dart';

/// Optional debug/test compile-time override to preview Android TV mode on
/// non-TV devices (`--dart-define=FORCE_ANDROID_TV=true`). Ignored in release
/// builds so production mobile/desktop/web behavior is never affected.
const bool _forceAndroidTvEnv = bool.fromEnvironment('FORCE_ANDROID_TV');

/// Whether the application is running in Android TV mode.
///
/// Always `false` on mobile phones, tablets, Windows, macOS, Linux, and Web.
/// Overridden in `main()` after querying the Android native platform channel.
final androidTvModeProvider = Provider<bool>((ref) => false);

/// Inherited lookup for Android TV mode so stateless leaf widgets can check TV
/// behavior in O(1) without converting to [ConsumerWidget].
///
/// When [isAndroidTv] is `true`, also installs a lightweight early key handler
/// so D-pad Up/Down exits single-line text fields cleanly. When `false`, it is
/// a pure [InheritedWidget] with zero key interception.
class AndroidTvScope extends StatelessWidget {
  const AndroidTvScope({
    required this.isAndroidTv,
    required this.child,
    super.key,
  });

  final bool isAndroidTv;
  final Widget child;

  /// Returns whether Android TV mode is active in [context]. Defaults to
  /// `false` when no [AndroidTvScope] ancestor is present.
  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_AndroidTvInherited>()
            ?.isAndroidTv ??
        false;
  }

  /// Non-listening lookup for event handlers and callbacks.
  static bool read(BuildContext context) {
    return context
            .getInheritedWidgetOfExactType<_AndroidTvInherited>()
            ?.isAndroidTv ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final content = isAndroidTv ? _TvTextFieldArrowBridge(child: child) : child;
    return _AndroidTvInherited(isAndroidTv: isAndroidTv, child: content);
  }
}

class _AndroidTvInherited extends InheritedWidget {
  const _AndroidTvInherited({required this.isAndroidTv, required super.child});

  final bool isAndroidTv;

  @override
  bool updateShouldNotify(_AndroidTvInherited oldWidget) =>
      isAndroidTv != oldWidget.isAndroidTv;
}

class _TvTextFieldArrowBridge extends StatefulWidget {
  const _TvTextFieldArrowBridge({required this.child});

  final Widget child;

  @override
  State<_TvTextFieldArrowBridge> createState() =>
      _TvTextFieldArrowBridgeState();
}

class _TvTextFieldArrowBridgeState extends State<_TvTextFieldArrowBridge> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addEarlyKeyEventHandler(
      handleTvSingleLineTextFieldArrows,
    );
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(
      handleTvSingleLineTextFieldArrows,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Platform channel bridge for Android TV detection and native Back long-press
/// events from `MainActivity.kt`.
abstract final class AndroidTvPlatform {
  static const MethodChannel _channel = MethodChannel(
    'stash_app_flutter/android_tv',
  );

  static final List<bool Function()> _longBackHandlers = [];
  static final List<bool Function()> _backInterceptors = [];
  static bool _initialized = false;

  /// Detects whether the current host is an Android TV / Google TV device.
  ///
  /// Returns `false` on Web, iOS, Windows, macOS, Linux, and standard Android
  /// phones/tablets.
  static Future<bool> detect() async {
    if (kDebugMode && _forceAndroidTvEnv) {
      return true;
    }
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>('isAndroidTv');
      return result ?? false;
    } on Object catch (error, stackTrace) {
      AppLogStore.instance.addError(
        'AndroidTvPlatform.detect',
        error,
        stackTrace,
        source: 'android_tv',
      );
      return false;
    }
  }

  /// Registers the native-to-Flutter callback handler for TV Back long-presses.
  static void initialize() {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onLongBack') {
        dispatchLongBack();
      }
    });
  }

  /// Registers a LIFO handler invoked when the user holds the TV Back button.
  ///
  /// The most recently registered handler runs first; returning `true` stops
  /// propagation. Call the returned disposer in `State.dispose`.
  static VoidCallback registerLongBackHandler(bool Function() handler) {
    _longBackHandlers.add(handler);
    return () {
      _longBackHandlers.remove(handler);
    };
  }

  /// Dispatches a TV long-press Back event to registered handlers (LIFO).
  ///
  /// Returns `true` if a handler consumed the event.
  static bool dispatchLongBack() {
    for (var i = _longBackHandlers.length - 1; i >= 0; i--) {
      if (_longBackHandlers[i]()) {
        return true;
      }
    }
    return false;
  }

  /// Registers a LIFO short-Back interceptor (e.g. fullscreen player HUD
  /// hiding itself before the shell exits fullscreen).
  static VoidCallback registerBackInterceptor(bool Function() handler) {
    _backInterceptors.add(handler);
    return () {
      _backInterceptors.remove(handler);
    };
  }

  /// Dispatches a TV short-Back press to registered interceptors (LIFO).
  ///
  /// Returns `true` if an interceptor consumed the back press.
  static bool dispatchBackInterceptor() {
    for (var i = _backInterceptors.length - 1; i >= 0; i--) {
      if (_backInterceptors[i]()) {
        return true;
      }
    }
    return false;
  }

  @visibleForTesting
  static void resetForTest() {
    _longBackHandlers.clear();
    _backInterceptors.clear();
    _initialized = false;
  }
}
