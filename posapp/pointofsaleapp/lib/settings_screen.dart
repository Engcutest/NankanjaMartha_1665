import 'package:flutter/material.dart';

import 'theme.dart';
import 'business_profile_screen.dart';
import 'payment_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (Icons.storefront_outlined, 'Business Profile', true),
      (Icons.payments_outlined, 'Payment Settings', false),
      (Icons.inventory_2_outlined, 'Inventory Settings', false),
      (Icons.group_outlined, 'User Management', false),
      (Icons.tune, 'App Preferences', false),
      (Icons.shield_outlined, 'Security & Privacy', false),
      (Icons.info_outline, 'About', false),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const ListTile(
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.background,
                child: Icon(Icons.person_outline, size: 32),
              ),
              title: Text(
                'Business Owner',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('owner@business.com'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 16),
          ...tiles.map(
            (t) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(t.$1, color: AppColors.primary),
                title: Text(t.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: t.$3
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BusinessProfileScreen(),
                        ),
                      )
                    : t.$2 == 'Payment Settings'
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PaymentSettingsScreen(),
                        ),
                      )
                    : () {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
