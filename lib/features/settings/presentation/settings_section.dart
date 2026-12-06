import 'package:flutter/material.dart';

/// Reto 3 (Sesión 4): secciones válidas de `/settings/:section`.
///
/// El parámetro de ruta es texto libre que puede venir de un enlace. Se
/// convierte a este enum con [fromSlug]; si no coincide, la ruta muestra la
/// página de error en lugar de construir una pantalla con datos inválidos.
enum SettingsSection {
  apariencia('apariencia', 'Apariencia', Icons.palette_outlined,
      'Modo claro u oscuro y color de la app.'),
  privacidad('privacidad', 'Privacidad', Icons.visibility_off_outlined,
      'Ocultar los importes en la billetera.'),
  acerca('acerca', 'Acerca de', Icons.info_outline_rounded,
      'Versión y datos del proyecto.');

  const SettingsSection(this.slug, this.title, this.icon, this.description);

  /// Valor que aparece en la URL: `/settings/<slug>`.
  final String slug;
  final String title;
  final IconData icon;
  final String description;

  static SettingsSection? fromSlug(String? slug) {
    for (final section in values) {
      if (section.slug == slug) return section;
    }
    return null;
  }
}
