import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';

/// Reto 2 (Sesión 7): última respuesta válida del clima y cuándo se guardó.
///
/// Solo contiene datos del dominio: nunca la URL, las cabeceras ni la clave.
class CachedWeather extends Equatable {
  const CachedWeather({required this.weather, required this.savedAt});

  final Weather weather;
  final DateTime savedAt;

  @override
  List<Object?> get props => [weather, savedAt];
}
