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
  int _selected = 0;
  final _options = [
    (icon: Icons.money, title: 'Cash', sub: ''),
    (icon: Icons.credit_card, title: 'Credit / Debit Card', sub: ''),
    (icon: Icons.phone_iphone, title: 'Mobile Money', sub: 'MTN / Airtel'),
    (icon: Icons.account_balance, title: 'Bank Transfer', sub: ''),
  ];

  @override
  void initState() {
    super.initState();
    _selected = switch (widget.paymentMethod) {
      'Card' => 1,
      'Mobile Money' => 2,
      'Bank Transfer' => 3,
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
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
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            RadioGroup<int>(
              groupValue: _selected,
              onChanged: (value) {
                if (value != null) setState(() => _selected = value);
              },
              child: Column(
                children: List.generate(_options.length, (i) {
                  final option = _options[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _selected == i
                            ? AppColors.primary
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: RadioListTile<int>(
                      value: i,
                      secondary: Icon(option.icon, color: AppColors.primary),
                      title: Text(option.title),
                      subtitle: option.sub.isEmpty ? null : Text(option.sub),
                      controlAffinity: ListTileControlAffinity.trailing,
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                final method = switch (_selected) {
                  1 => 'Card',
                  2 => 'Mobile Money',
                  3 => 'Bank Transfer',
                  _ => 'Cash',
                };
                if (!store.completeSale(paymentMethod: method)) {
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
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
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
  }
}
