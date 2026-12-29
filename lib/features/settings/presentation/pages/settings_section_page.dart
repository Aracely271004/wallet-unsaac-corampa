import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/app_info.dart';
import 'package:wallet_unsaac/core/theme/seed_colors.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/settings/presentation/settings_section.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubit/privacy_state.dart';

/// Reto 3 (Sesión 4): pantalla de `/settings/:section`.
///
/// Recibe la sección ya validada por la ruta. Reutiliza los cubits de las
/// Sesiones 1 y 2 (tema, color semilla y privacidad): la ruta nueva no
/// duplica estado.
class SettingsSectionPage extends StatelessWidget {
  const SettingsSectionPage({super.key, required this.section});

  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: Key('settings_page_${section.slug}'),
      appBar: AppBar(
        title: Text(
          section.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            section.description,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ...switch (section) {
            SettingsSection.apariencia => const [_AppearanceSettings()],
            SettingsSection.privacidad => const [_PrivacySettings()],
            SettingsSection.acerca => const [_AboutSettings()],
          },
        ],
      ),
    );
  }
}

class _AppearanceSettings extends StatelessWidget {
  const _AppearanceSettings();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        final cubit = context.read<ThemeCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Modo', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Oscuro')),
                ButtonSegment(value: ThemeMode.system, label: Text('Sistema')),
              ],
              selected: {state.mode},
              onSelectionChanged: (selection) => cubit.setMode(selection.first),
            ),
            const SizedBox(height: 20),
            const Text('Color', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in seedColorOptions)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: option.color),
                    label: Text(option.name),
                    selected: option.color == state.seedColor,
                    onSelected: (_) => cubit.setSeedColor(option.color),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PrivacySettings extends StatelessWidget {
  const _PrivacySettings();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrivacyCubit, PrivacyState>(
      builder: (context, state) => Card(
        child: SwitchListTile(
          key: const Key('settings_privacy_switch'),
          title: const Text('Ocultar importes'),
          subtitle: const Text(
            'El saldo y los montos se muestran como ••••.',
          ),
          value: state.hidden,
          onChanged: (_) => context.read<PrivacyCubit>().toggle(),
        ),
      ),
    );
  }
}

class _AboutSettings extends StatelessWidget {
  const _AboutSettings();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.account_balance_wallet_outlined),
            title: Text('Wallet UNSAAC'),
            subtitle: Text(
              'Versión ${AppInfo.version} · Desarrollo de Software II',
            ),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(Icons.school_outlined),
            title: Text('Curso IF616BIN · UNSAAC'),
            subtitle: Text('Proyecto guía del semestre 2026-II.'),
          ),
        ],
      ),
    );
  }
}
