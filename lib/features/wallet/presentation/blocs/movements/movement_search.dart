import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

/// Sesión 6 · Reto 2: búsqueda por título o categoría.
///
/// Es un filtro de presentación, igual que [MovementFilter]: no consulta el
/// repositorio y no cambia los totales. Ignora mayúsculas, tildes y espacios
/// de los extremos, así «pension» encuentra «Pensión universitaria».
abstract final class MovementSearch {
  static bool matches(Movement movement, String query) {
    final needle = normalize(query);
    if (needle.isEmpty) return true;
    return normalize(movement.title).contains(needle) ||
        normalize(movement.category).contains(needle);
  }

  static String normalize(String text) {
    const from = 'áàäâéèëêíìïîóòöôúùüûñ';
    const to = 'aaaaeeeeiiiioooouuuun';
    final buffer = StringBuffer();
    for (final rune in text.trim().toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index == -1 ? char : to[index]);
    }
    return buffer.toString();
  }
}
