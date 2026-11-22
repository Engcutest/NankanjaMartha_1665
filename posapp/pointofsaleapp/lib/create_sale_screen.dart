import 'package:flutter/material.dart';

import 'data.dart';
import 'customers_screen.dart';
import 'models.dart';
import 'products_screen.dart';
import 'theme.dart';
import 'payment_screen.dart';

class CreateSaleScreen extends StatefulWidget {
  const CreateSaleScreen({super.key});
  @override
  State<CreateSaleScreen> createState() => _CreateSaleScreenState();
}

class _CreateSaleScreenState extends State<CreateSaleScreen> {
  String _method = 'Cash';
  final _methods = ['Cash', 'Card', 'Mobile Money'];

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('New Sale')),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return Column(
            children: [
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(store.selectedCustomer?.name ?? 'Walk-in Customer'),
                subtitle: Text(
                  store.selectedCustomer?.phone ?? 'No customer selected',
                ),
                trailing: TextButton(
                  onPressed: () async {
                    final customer = await Navigator.push<Customer>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const CustomersScreen(selectCustomer: true),
                      ),
                    );
                    if (customer != null) {
                      store.selectCustomer(customer);
                    }
                  },
                  child: const Text('Change'),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: store.cart.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Cart is empty\nAdd products to begin',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textGrey),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ProductsScreen(),
                                ),
                              ),
                              child: const Text('Browse products'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: store.cart.length,
                        itemBuilder: (_, i) {
                          final item = store.cart[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Text(
                                  item.product.emoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'UGX ${item.product.price.toStringAsFixed(0)}',
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                      onPressed: () => store.changeQty(i, -1),
                                    ),
                                    Text('${item.qty}'),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        color: AppColors.primary,
                                      ),
                                      onPressed: () {
                                        if (!store.changeQty(i, 1)) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Not enough stock available',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                Text(ugx(item.total)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _row('Subtotal', ugx(store.subtotal)),
                      _row('Tax (16%)', ugx(store.tax)),
                      const Divider(),
                      _row('Total', ugx(store.total), bold: true),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Payment Method',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: _methods
                            .where(store.isPaymentMethodEnabled)
                            .map((m) {
                              final sel = m == _method;
                              final icon = m == 'Cash'
                                  ? Icons.money
                                  : m == 'Card'
                                  ? Icons.credit_card
                                  : Icons.phone_iphone;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    avatar: Icon(
                                      icon,
                                      size: 18,
                                      color: sel
                                          ? Colors.white
                                          : AppColors.primary,
                                    ),
                                    label: Text(m),
                                    selected: sel,
                                    onSelected: (_) =>
                                        setState(() => _method = m),
                                    selectedColor: AppColors.primary,
                                    labelStyle: TextStyle(
                                      color: sel
                                          ? Colors.white
                                          : Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                    ),
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .surface,
                                  ),
                                ),
                              );
                            })
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: store.cart.isEmpty
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PaymentScreen(paymentMethod: _method),
                                ),
                              ),
                        child: const Text('Complete Sale'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 18 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
