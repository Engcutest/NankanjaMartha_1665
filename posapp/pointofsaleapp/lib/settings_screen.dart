import 'package:flutter/material.dart';

import 'business_profile_screen.dart';
import 'inventory_screen.dart';
import 'payment_settings_screen.dart';
import 'theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: Theme.of(context).colorScheme.surface,
                child: const Icon(Icons.person_outline, size: 32),
              ),
              title: const Text(
                'Business Owner',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('owner@business.com'),
            ),
          ),
          const SizedBox(height: 16),
          _SettingsLink(
            icon: Icons.storefront_outlined,
            title: 'Business Profile',
            subtitle: 'Business name, type and branding',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const BusinessProfileScreen()),
            ),
          ),
          _SettingsLink(
            icon: Icons.payments_outlined,
            title: 'Payment Settings',
            subtitle: 'Manage accepted payment methods',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const PaymentSettingsScreen()),
            ),
          ),
          _SettingsLink(
            icon: Icons.inventory_2_outlined,
            title: 'Inventory Settings',
            subtitle: 'View and manage products and stock',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const InventoryScreen()),
            ),
          ),
          const _InlineSettings(
            icon: Icons.group_outlined,
            title: 'User Management',
            subtitle: 'Current account and access',
            children: [
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('No additional staff accounts'),
                subtitle: Text(
                  'This app currently uses the business owner account only.',
                ),
              ),
            ],
          ),
          const _PreferencesSettings(),
          const _InlineSettings(
            icon: Icons.shield_outlined,
            title: 'Security & Privacy',
            subtitle: 'Keep your account and device secure',
            children: [
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Protect your device'),
                subtitle: Text(
                  'Use your device screen lock to protect access to the app.',
                ),
              ),
            ],
          ),
          const _InlineSettings(
            icon: Icons.info_outline,
            title: 'About',
            subtitle: 'App information',
            children: [
              ListTile(
                leading: Icon(Icons.point_of_sale_outlined),
                title: Text('POS Retail Pro'),
                subtitle: Text('Version 1.0.0'),
              ),
              ListTile(
                leading: Icon(Icons.help_outline),
                title: Text('Point of sale'),
                subtitle: Text(
                  'Manage sales, products, inventory and customers.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

class _InlineSettings extends StatelessWidget {
  const _InlineSettings({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      children: children,
    ),
  );
}

class _PreferencesSettings extends StatelessWidget {
  const _PreferencesSettings();

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      leading: const Icon(Icons.tune, color: AppColors.primary),
      title: const Text('App Preferences'),
      subtitle: const Text('Appearance'),
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: AppThemeController.isDarkMode,
          builder: (context, isDarkMode, _) => SwitchListTile(
            secondary: Icon(
              isDarkMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            ),
            title: const Text('Dark mode'),
            subtitle: const Text('Use a dark background throughout the app'),
            value: isDarkMode,
            onChanged: (value) => AppThemeController.isDarkMode.value = value,
          ),
        ),
      ],
    ),
  );
}
