import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/auth_gate.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';

/// Raíz de la aplicación.
///
/// Aquí se inyectan las dependencias que el resto del árbol necesita:
/// - `RepositoryProvider<WalletRepository>`: capa de datos disponible para
///   cualquier pantalla o bloc.
/// - `RepositoryProvider<AuthRepository>` (Sesión 3): Firebase si está listo;
///   el repositorio en memoria si la app corre en modo local.
/// - `BlocProvider<AuthBloc>` (Sesión 3): gobierna la sesión. Va por encima de
///   `MaterialApp` para que el `AuthGate` y las pantallas que se abren con
///   `Navigator.push` (registro) lo encuentren.
/// - `BlocProvider<MovementsBloc>` (Sesión 2): flujo de movimientos. Va debajo
///   del `RepositoryProvider` porque su `create` lee el repositorio.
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
  });

  final FirebaseStatus firebaseStatus;

  /// Reto 1: almacenamiento del modo de tema. Es opcional para que las
  /// pruebas de widget puedan construir la app sin `shared_preferences`.
  final ThemePreferences? themePreferences;

  /// Reto 1: modo leído en `main` antes de `runApp`.
  final ThemeMode initialThemeMode;

  /// Permite inyectar otro repositorio (por ejemplo, uno que falla para las
  /// pruebas y evidencias). Si es nulo se usa el de memoria.
  final WalletRepository? walletRepository;

  /// Sesión 3: permite sustituir la autenticación en las pruebas de widget.
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) => walletRepository ?? InMemoryWalletRepository(),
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
                MovementsBloc(repository: context.read<WalletRepository>())
                  ..add(const MovementsStarted()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Wallet UNSAAC',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(seedColor: themeState.seedColor),
              darkTheme: AppTheme.dark(seedColor: themeState.seedColor),
              themeMode: themeState.mode,
              // Sesión 3: el gate decide entre acceso y billetera.
              home: AuthGate(firebaseStatus: firebaseStatus),
            );
          },
        ),
      ),
    );
  }
}
