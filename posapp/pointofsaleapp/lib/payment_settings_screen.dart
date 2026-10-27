import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

class PaymentSettingsScreen extends StatelessWidget {
  const PaymentSettingsScreen({super.key});

  static const _methods = [
    (name: 'Card', label: 'Credit / Debit Card', icon: Icons.credit_card),
    (name: 'Mobile Money', label: 'Mobile Money', icon: Icons.phone_iphone),
    (
      name: 'Bank Transfer',
      label: 'Bank Transfer',
      icon: Icons.account_balance,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Settings')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Tap a payment method to remove or restore it.',
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 12),
            ..._methods.map((method) {
              final enabled = store.isPaymentMethodEnabled(method.name);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    method.icon,
                    color: enabled ? AppColors.primary : AppColors.textGrey,
                  ),
                  title: Text(method.label),
                  subtitle: Text(enabled ? 'Available' : 'Removed'),
                  trailing: Icon(
                    enabled ? Icons.check_circle : Icons.remove_circle_outline,
                    color: enabled ? Colors.green : AppColors.textGrey,
                  ),
                  onTap: () {
                    final restored = store.togglePaymentMethod(method.name);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${method.label} ${restored ? 'restored' : 'removed'}',
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
