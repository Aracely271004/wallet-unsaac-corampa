import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/features/settings/presentation/settings_section.dart';

/// Reto 3 (Sesión 4): raíz de la rama `/settings`.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ajustes',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (final section in SettingsSection.values)
            Card(
              child: ListTile(
                key: Key('settings_${section.slug}'),
                leading: Icon(section.icon),
                title: Text(section.title),
                subtitle: Text(section.description),
                trailing: const Icon(Icons.chevron_right_rounded),
                // goNamed con parámetro: la subruta vive dentro de la rama, así
                // que la barra inferior se conserva y «volver» regresa aquí.
                onTap: () => context.goNamed(
                  AppRoutes.settingsSectionName,
                  pathParameters: {AppRoutes.sectionParam: section.slug},
                ),
              ),
            ),
        ],
      ),
    );
  }
}
