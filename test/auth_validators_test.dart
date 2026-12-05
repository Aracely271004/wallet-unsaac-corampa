import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/auth/presentation/utils/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('el correo vacío pide ingresarlo', () {
      expect(AuthValidators.email(''), 'Ingresa tu correo.');
      expect(AuthValidators.email('   '), 'Ingresa tu correo.');
    });

    test('el correo sin formato válido se rechaza', () {
      expect(AuthValidators.email('estudiante'), 'Ingresa un correo válido.');
      expect(AuthValidators.email('a@b'), 'Ingresa un correo válido.');
    });

    test('un correo válido pasa, aun con espacios alrededor', () {
      expect(AuthValidators.email(' estudiante@unsaac.edu.pe '), isNull);
    });

    test('la contraseña exige al menos 6 caracteres', () {
      expect(AuthValidators.password(''), 'Ingresa tu contraseña.');
      expect(AuthValidators.password('12345'), 'Usa al menos 6 caracteres.');
      expect(AuthValidators.password('123456'), isNull);
    });

    test('la confirmación debe coincidir con la contraseña', () {
      expect(AuthValidators.confirmPassword('', 'wallet123'),
          'Confirma tu contraseña.');
      expect(AuthValidators.confirmPassword('wallet124', 'wallet123'),
          'Las contraseñas no coinciden.');
      expect(AuthValidators.confirmPassword('wallet123', 'wallet123'), isNull);
    });
  });
}
