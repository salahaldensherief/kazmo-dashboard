import 'package:google_fonts/google_fonts.dart';
import 'art_core/widgets/startup_error_app.dart';
import 'core/config/local_acceptance.dart';
import 'core/constants/app_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:kazmo_dashboard/core/bloc/app_bloc_observer.dart';
import 'package:kazmo_dashboard/core/utils/app_logger.dart';
import 'package:kazmo_dashboard/core/utils/web_splash.dart';
import 'core/di/di.dart' as di;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app.dart';

StartupFailureReason _classifyStartupError(Object error) {
  final message = error.toString();
  if (message.contains('Missing SUPABASE_URL or SUPABASE_ANON_KEY')) {
    return StartupFailureReason.missingSupabaseConfig;
  }
  if (message.contains('Local development requires') ||
      message.contains('Local acceptance requires')) {
    return StartupFailureReason.localAcceptanceGuard;
  }
  return StartupFailureReason.generic;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set the Bloc observer for the entire app
  Bloc.observer = AppBlocObserver();

  // Catch uncaught Flutter framework errors
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'Flutter Framework Error: ${details.exception}',
      details.exception,
      details.stack,
    );
  };

  // Catch uncaught asynchronous platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught Async Error: $error', error, stack);
    return true; // Prevents process crash
  };

  usePathUrlStrategy();

  await ScreenUtil.ensureScreenSize();
  await EasyLocalization.ensureInitialized();

  try {
    validateLocalAcceptanceTarget(enabled: localAcceptance, url: supabaseUrl);
    validateLocalAcceptancePublicKey(
      enabled: localAcceptance,
      key: supabaseAnonKey,
    );
    if (localAcceptance) GoogleFonts.config.allowRuntimeFetching = false;

    await di.setupInjection();
  } on Object catch (error, stack) {
    AppLogger.error('Startup bootstrap failed: $error', error, stack);
    hideWebSplash();
    runApp(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: StartupErrorApp(reason: _classifyStartupError(error)),
      ),
    );
    return;
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}
