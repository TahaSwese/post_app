import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/config/routes/app_router.dart';
import '../core/config/themes/app_theme.dart';
import '../core/constants/app_colors.dart';
import '../core/resources/l10n.dart';
import '../injection_container.dart';
import '../l10n/gen/app_localizations.dart';
import 'cubits/locale_cubit.dart';
import 'cubits/theme_cubit.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appRouter = sl<AppRouter>();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // When the phone switches between light/dark at sunrise/sunset,
    // trigger a full repaint for AutoRoute as specified in GEMINI.md.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.reassembleApplication();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Both Cubits live here at the root of the app
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LocaleCubit()),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: _ThemedApp(appRouter: _appRouter),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  final AppRouter appRouter;

  const _ThemedApp({required this.appRouter});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    final localeState = context.watch<LocaleCubit>().state;

    // Apply brightness to the AppColors palette
    final deviceBrightness = MediaQuery.platformBrightnessOf(context);
    final brightness =
        themeState.followsDevice ? deviceBrightness : themeState.brightness;
    AppColors.applyBrightness(brightness);

    return Builder(
      builder: (context) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: context.l10n.appTitle,
          theme: AppTheme.resolved,
          locale: localeState.resolved,
          routerConfig: appRouter.config(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final localizations = AppLocalizations.of(context);
            if (localizations != null) {
              L10n.update(localizations);
            }
            return Container(
              decoration: BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
        )
    );
  }
}