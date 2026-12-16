import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'features/role_selection/presentation/pages/role_selection_page.dart';
import 'features/splash/presentation/pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const TrasladoSeguroApp());
}

class TrasladoSeguroApp extends StatefulWidget {
  const TrasladoSeguroApp({super.key});

  @override
  State<TrasladoSeguroApp> createState() => _TrasladoSeguroAppState();
}

class _TrasladoSeguroAppState extends State<TrasladoSeguroApp> {
  /// Tiempo mínimo de la pantalla de carga para que se vea la animación.
  static const _minSplash = Duration(milliseconds: 2400);

  AppDependencies? _dependencies;
  String? _error;
  bool _supabaseReady = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _retry() async {
    setState(() => _error = null);
    await _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await Future.wait([
        if (!_supabaseReady)
          Supabase.initialize(
            url: AppConfig.supabaseUrl,
            publishableKey: AppConfig.supabaseKey,
          ).then((_) => _supabaseReady = true),
        Future<void>.delayed(_minSplash),
      ]);
      if (!mounted) return;
      setState(
        () => _dependencies = AppDependencies.create(Supabase.instance.client),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Revisa la conexión a internet e inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = _dependencies;
    if (deps == null) {
      return MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: SplashPage(error: _error, onRetry: _retry),
      );
    }
    return RepositoryProvider.value(
      value: deps,
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const RoleSelectionPage(),
      ),
    );
  }
}
