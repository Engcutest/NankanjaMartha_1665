import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'home_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String paymentMethod;

  const PaymentScreen({super.key, required this.paymentMethod});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late String _selected;
  static const _options = [
    (method: 'Cash', icon: Icons.money, title: 'Cash', sub: ''),
    (
      method: 'Card',
      icon: Icons.credit_card,
      title: 'Credit / Debit Card',
      sub: '',
    ),
    (
      method: 'Mobile Money',
      icon: Icons.phone_iphone,
      title: 'Mobile Money',
      sub: 'MTN / Airtel',
    ),
    (
      method: 'Bank Transfer',
      icon: Icons.account_balance,
      title: 'Bank Transfer',
      sub: '',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final store = Store.instance;
    _selected = store.isPaymentMethodEnabled(widget.paymentMethod)
        ? widget.paymentMethod
        : 'Cash';
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Total Amount',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ugx(store.total),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    RadioGroup<String>(
                      groupValue: _selected,
                      onChanged: (value) {
                        if (value != null) setState(() => _selected = value);
                      },
                      child: Column(
                        children: _options
                            .where(
                              (option) =>
                                  store.isPaymentMethodEnabled(option.method),
                            )
                            .map((option) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: _selected == option.method
                                        ? AppColors.primary
                                        : Colors.grey.shade200,
                                  ),
                                ),
                                child: RadioListTile<String>(
                                  value: option.method,
                                  secondary: Icon(
                                    option.icon,
                                    color: AppColors.primary,
                                  ),
                                  title: Text(option.title),
                                  subtitle: option.sub.isEmpty
                                      ? null
                                      : Text(option.sub),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                ),
                              );
                            })
                            .toList(),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (!store.isPaymentMethodEnabled(_selected)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Select an available payment method.',
                              ),
                            ),
                          );
                          return;
                        }
                        if (!store.completeSale(paymentMethod: _selected)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Unable to complete this sale. Check the cart stock and try again.',
                              ),
                            ),
                          );
                          return;
                        }
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            icon: const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 56,
                            ),
                            title: const Text('Payment Successful'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const HomeScreen(),
                                  ),
                                  (r) => r.isFirst,
                                ),
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text('Pay Now'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
