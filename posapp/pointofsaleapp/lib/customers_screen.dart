import 'package:flutter/material.dart';

import 'data.dart';
import 'models.dart';
import 'theme.dart';

class CustomersScreen extends StatefulWidget {
  final bool selectCustomer;

  const CustomersScreen({super.key, this.selectCustomer = false});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.selectCustomer ? 'Select Customer' : 'Customers'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search customers...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: store,
              builder: (context, _) {
                final items = store.customers
                    .where(
                      (customer) =>
                          customer.name.toLowerCase().contains(
                            _query.toLowerCase(),
                          ) ||
                          customer.phone.contains(_query),
                    )
                    .toList();
                if (items.isEmpty) {
                  return const Center(child: Text('No customers found'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (_, index) {
                    final customer = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(
                            alpha: .1,
                          ),
                          child: Text(
                            customer.name[0].toUpperCase(),
                            style: const TextStyle(color: AppColors.primary),
                          ),
                        ),
                        title: Text(customer.name),
                        subtitle: Text(customer.phone),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          if (widget.selectCustomer) {
                            Navigator.pop(context, customer);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${customer.name} · ${customer.phone}',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _addCustomer(context),
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Add Customer'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCustomer(BuildContext context) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final customer = await showDialog<Customer>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Customer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              if (name.isEmpty || phone.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter a name and phone number'),
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext, Customer(name: name, phone: phone));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    phoneController.dispose();
    if (!context.mounted || customer == null) return;
    Store.instance.addCustomer(customer);
    if (widget.selectCustomer) Navigator.pop(context, customer);
  }
}
