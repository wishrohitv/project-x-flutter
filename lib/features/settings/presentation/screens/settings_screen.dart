import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/config.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/cubits/app_theme_cubit.dart';
import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/utils/app_snackbar.dart';
import '../../../../core/shared/widgets/dialogs/confirm_dialog.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Appearance, account and about settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Widest the settings get on large windows.
  static const _maxContentWidth = 640.0;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.select(
      (AppUserCubit appUser) => appUser.isLoggedIn,
    );
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Settings'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(
            0.0,
            (constraints.maxWidth - _maxContentWidth) / 2,
          );
          return ListView(
            padding: EdgeInsets.fromLTRB(side, 8, side, 32),
            children: [
              const _SectionTitle('Appearance'),
              const _ThemeSelector(),
              if (isLoggedIn) ...[
                const _SectionTitle('Account'),
                const _AccountSection(),
              ] else
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: FilledButton(
                    onPressed: () => context.push(Routes.login),
                    child: const Text('Log in'),
                  ),
                ),
              const _SectionTitle('About'),
              const ListTile(
                leading: Icon(LucideIcons.info),
                title: Text('memer.in'),
                subtitle: Text('A social app for sharing memes'),
              ),
              const ListTile(
                leading: Icon(LucideIcons.fileText),
                title: Text('Terms and conditions'),
                trailing: Icon(LucideIcons.externalLink, size: 18),
                onTap: _openTerms,
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> _openTerms() async {
  final link = Config.termsUrl;
  final uri = link == null ? null : Uri.tryParse(link);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    showAppSnackBar("The terms page isn't available yet.");
    return;
  }
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (error) {
    debugPrint('Opening the terms page failed: $error');
  }
  if (!opened) showAppSnackBar("Couldn't open the terms page.", isError: true);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final mode = context.select((AppThemeCubit theme) => theme.state.themeMode);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(LucideIcons.monitor, size: 18),
            label: Text('System'),
          ),
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(LucideIcons.sun, size: 18),
            label: Text('Light'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(LucideIcons.moon, size: 18),
            label: Text('Dark'),
          ),
        ],
        selected: {mode},
        showSelectedIcon: false,
        onSelectionChanged: (selection) =>
            context.read<AppThemeCubit>().changeTheme(selection.first),
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection();

  Future<void> _logOut(BuildContext context, {required bool allDevices}) async {
    final auth = context.read<AuthBloc>();
    final confirmed = await showConfirmDialog(
      context,
      title: allDevices ? 'Log out of all devices?' : 'Log out?',
      message: allDevices
          ? "You'll be signed out everywhere, including this device."
          : "You'll need to log in again to use your account here.",
      confirmLabel: 'Log out',
      destructive: allDevices,
    );
    if (!confirmed) return;
    auth.add(
      allDevices
          ? const AuthLogoutRequested(allDevices: true)
          : const AuthLogoutRequested(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final danger = Theme.of(context).colorScheme.error;
    return Column(
      children: [
        ListTile(
          leading: const Icon(LucideIcons.squarePen),
          title: const Text('Edit profile'),
          trailing: const Icon(LucideIcons.chevronRight, size: 18),
          onTap: () => context.push(Routes.editProfile),
        ),
        ListTile(
          leading: const Icon(LucideIcons.ban),
          title: const Text('Blocked accounts'),
          trailing: const Icon(LucideIcons.chevronRight, size: 18),
          onTap: () => context.push(Routes.blockedAccounts),
        ),
        ListTile(
          leading: const Icon(LucideIcons.logOut),
          title: const Text('Log out'),
          onTap: () => _logOut(context, allDevices: false),
        ),
        ListTile(
          leading: Icon(LucideIcons.logOut, color: danger),
          title: Text(
            'Log out of all devices',
            style: TextStyle(color: danger),
          ),
          onTap: () => _logOut(context, allDevices: true),
        ),
      ],
    );
  }
}
