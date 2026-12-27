import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

/// Sesión 9: cada motivo de error del clima tiene un mensaje para el usuario.
/// Si mañana se agrega un motivo nuevo al enum, el `switch` de
/// `WeatherMessages.forReason` deja de compilar hasta que tenga su mensaje, y
/// esta prueba confirma que no quedó vacío.
void main() {
  test('todos los motivos tienen un mensaje no vacío', () {
    for (final reason in WeatherFailureReason.values) {
      expect(WeatherMessages.forReason(reason).trim(), isNotEmpty);
    }
  });

  test('el motivo de red conserva su mensaje', () {
    const error = WeatherException(
      WeatherFailureReason.network,
      WeatherMessages.network,
    );

    expect(error.message, WeatherMessages.network);
    expect(
      WeatherMessages.forReason(WeatherFailureReason.network),
      WeatherMessages.network,
    );
    // El mensaje es para personas: no expone el nombre técnico del motivo.
    expect(error.message, isNot(contains('network')));
  });
}
