import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/exchange_rate/data/repositories/http_exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange_rate/domain/repositories/exchange_rate_repository.dart';
import 'package:wallet_unsaac/features/exchange_rate/presentation/blocs/exchange_rate/exchange_rate_bloc.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/weather/data/cache/in_memory_weather_cache.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/open_meteo_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_cache.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather/weather_bloc.dart';

/// Raíz de la aplicación.
///
/// Aquí se inyectan las dependencias que el resto del árbol necesita:
/// - `RepositoryProvider<WalletRepository>`: capa de datos disponible para
///   cualquier pantalla o bloc. Sesión 5: Firestore si Firebase está listo;
///   el repositorio en memoria si la app corre en modo local.
/// - `RepositoryProvider<AuthRepository>` (Sesión 3): Firebase si está listo;
///   el repositorio en memoria si la app corre en modo local.
/// - `BlocProvider<AuthBloc>` (Sesión 3): gobierna la sesión. Va por encima de
///   `MaterialApp.router` porque el enrutador (Sesión 4) lo lee para decidir
///   cada ruta.
/// - `BlocProvider<MovementsBloc>` (Sesión 2): flujo de movimientos. Va debajo
///   del `RepositoryProvider` porque su `create` lee el repositorio.
/// - `BlocProvider<WeatherBloc>` (Sesión 7): clima de Cusco desde Open-Meteo.
///   Es una fuente independiente de Firestore: si falla, el CRUD sigue.
/// - `BlocProvider<ExchangeRateBloc>` (Reto 1, Sesión 7): tipo de cambio
///   USD → PEN, tercera fuente independiente.
/// - `BlocProvider<ThemeCubit>`: estado global del tema.
///
/// `BlocBuilder` escucha el `ThemeCubit` y reconstruye `MaterialApp` cuando
/// cambia el modo claro/oscuro. Es el primer flujo evento → estado → interfaz
/// del curso.
class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.firebaseStatus,
    this.themePreferences,
    this.initialThemeMode = ThemeMode.system,
    this.walletRepository,
    this.authRepository,
    this.weatherRepository,
    this.exchangeRateRepository,
    this.weatherCache,
  });

  final FirebaseStatus firebaseStatus;

  /// Reto 1: almacenamiento del modo de tema. Es opcional para que las
  /// pruebas de widget puedan construir la app sin `shared_preferences`.
  final ThemePreferences? themePreferences;

  /// Reto 1: modo leído en `main` antes de `runApp`.
  final ThemeMode initialThemeMode;

  /// Permite inyectar otro repositorio (por ejemplo, uno que falla para las
  /// pruebas y evidencias). Si es nulo se usa Firestore o, en modo local, el
  /// de memoria.
  final WalletRepository? walletRepository;

  /// Sesión 3: permite sustituir la autenticación en las pruebas de widget.
  final AuthRepository? authRepository;

  /// Sesión 7: permite sustituir Open-Meteo por un repositorio falso en las
  /// pruebas. Si es nulo se usa el cliente HTTP real.
  final WeatherRepository? weatherRepository;

  /// Reto 1 (Sesión 7): permite sustituir el tipo de cambio en las pruebas.
  final ExchangeRateRepository? exchangeRateRepository;

  /// Reto 2 (Sesión 7): caché del último clima válido. `main` inyecta la de
  /// `shared_preferences`; si es nula se usa una en memoria.
  final WeatherCache? weatherCache;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) =>
              walletRepository ??
              (firebaseStatus.isReady
                  ? FirestoreWalletRepository()
                  : InMemoryWalletRepository()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              authRepository ??
              (firebaseStatus.isReady
                  ? FirebaseAuthRepository()
                  : InMemoryAuthRepository()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(
              initialMode: initialThemeMode,
              preferences: themePreferences,
            ),
          ),
          // Reto 2: se provee sobre MaterialApp para que la preferencia de
          // privacidad se mantenga mientras la app esté abierta.
          BlocProvider(create: (_) => PrivacyCubit()),
          // Sesión 3: se crea de inmediato y empieza a observar la sesión.
          BlocProvider<AuthBloc>(
            lazy: false,
            create: (context) =>
                AuthBloc(repository: context.read<AuthRepository>())
                  ..add(const AuthStarted()),
          ),
          // Sesión 2: el bloc recibe el contrato, no construye la
          // implementación. `lazy: false` lo crea de inmediato y
          // `MovementsStarted` inicia la carga.
          BlocProvider<MovementsBloc>(
            lazy: false,
            create: (context) =>
                MovementsBloc(
                  repository: context.read<WalletRepository>(),
                  // Reto 1 (Sesión 6): actualización optimista con rollback.
                  optimistic: true,
                )..add(const MovementsStarted()),
          ),
          // Sesión 7: segunda fuente del panel. Recibe el contrato; la
          // consulta empieza cuando el usuario pulsa «Consultar clima».
          BlocProvider<WeatherBloc>(
            create: (_) => WeatherBloc(
              repository: weatherRepository ?? OpenMeteoWeatherRepository(),
              cache: weatherCache ?? InMemoryWeatherCache(),
            ),
          ),
          // Reto 1 (Sesión 7): segunda fuente REST con su propio contrato.
          BlocProvider<ExchangeRateBloc>(
            create: (_) => ExchangeRateBloc(
              repository:
                  exchangeRateRepository ?? HttpExchangeRateRepository(),
            ),
          ),
        ],
        child: _WalletView(firebaseStatus: firebaseStatus),
      ),
    );
  }
}

/// Sesión 4: vista con el enrutador.
///
/// El `AppRouter` se crea una sola vez en `initState`, no en `build`: si se
/// recreara al cambiar el tema, se perdería la pila y el estado de las
/// pestañas. Se libera en `dispose`.
class _WalletView extends StatefulWidget {
  const _WalletView({required this.firebaseStatus});

  final FirebaseStatus firebaseStatus;

  @override
  State<_WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<_WalletView> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final AppRouter _router;

  /// Sesión 5: `true` después de olvidar los movimientos al quedar sin
  /// sesión. El siguiente acceso, del mismo usuario o de otro, recarga.
  bool _movementsReset = false;

  @override
  void initState() {
    super.initState();
    _router = AppRouter(
      authBloc: context.read<AuthBloc>(),
      firebaseStatus: widget.firebaseStatus,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  /// Mensajes de autenticación. El guardián decide la ruta; este listener
  /// solo informa. Se compara el estado completo (Reto 2 de la Sesión 3) para
  /// avisar también dos cambios seguidos con el mismo texto.
  void _showAuthMessage(AuthState state) {
    final message = _messageOf(state);
    final messenger = _messengerKey.currentState;
    if (message == null || messenger == null) return;
    // Reto 3 (Sesión 3): la expiración lleva una acción para volver al login.
    final expired = message == AuthMessages.sessionExpired;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: expired
              ? SnackBarAction(
                  label: 'Volver a iniciar sesión',
                  onPressed: () =>
                      _router.router.goNamed(AppRoutes.loginName),
                )
              : null,
        ),
      );
  }

  /// Sesión 5: los movimientos pertenecen al usuario de la sesión. Sin
  /// sesión, el bloc los olvida y deja de escuchar Firestore; al entrar,
  /// vuelve a cargar los de `users/{uid}`. Así el usuario B nunca ve, ni por
  /// un instante, el resumen que quedó en memoria del usuario A.
  void _syncMovements(AuthState state) {
    final movements = context.read<MovementsBloc>();
    switch (state) {
      case AuthUnauthenticated() when !_movementsReset:
        _movementsReset = true;
        movements.add(const MovementsReset());
      case AuthAuthenticated() when _movementsReset:
        _movementsReset = false;
        movements.add(const MovementsStarted());
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp.router(
          title: 'Wallet UNSAAC',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(seedColor: themeState.seedColor),
          darkTheme: AppTheme.dark(seedColor: themeState.seedColor),
          themeMode: themeState.mode,
          scaffoldMessengerKey: _messengerKey,
          routerConfig: _router.router,
          builder: (context, child) {
            return MultiBlocListener(
              listeners: [
                BlocListener<AuthBloc, AuthState>(
                  listenWhen: (previous, current) =>
                      _messageOf(current) != null && previous != current,
                  listener: (context, state) => _showAuthMessage(state),
                ),
                BlocListener<AuthBloc, AuthState>(
                  listener: (context, state) => _syncMovements(state),
                ),
              ],
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}

String? _messageOf(AuthState state) => switch (state) {
  AuthAuthenticated(:final message) => message,
  AuthUnauthenticated(:final message) => message,
  _ => null,
};
