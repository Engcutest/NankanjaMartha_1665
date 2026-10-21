import 'package:flutter/material.dart';

import 'data.dart';
import 'models.dart';
import 'theme.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inventory'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Stock'),
              Tab(text: 'Low Stock'),
              Tab(text: 'Categories'),
            ],
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
          ),
        ),
        body: AnimatedBuilder(
          animation: store,
          builder: (context, _) {
            final items = store.products
                .where(
                  (product) =>
                      product.name.toLowerCase().contains(_query.toLowerCase()),
                )
                .toList();
            return TabBarView(
              children: [
                _productList(context, items),
                _productList(
                  context,
                  items
                      .where((product) => product.stock <= product.reorder)
                      .toList(),
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: store.products
                      .map((product) => product.category)
                      .toSet()
                      .map(
                        (category) => Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.category_outlined,
                              color: AppColors.primary,
                            ),
                            title: Text(category),
                            trailing: Text(
                              '${store.products.where((product) => product.category == category).length} items',
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddProductDialog(context, store),
          icon: const Icon(Icons.add),
          label: const Text('Add product'),
        ),
      ),
    );
  }

  Widget _productList(BuildContext context, List<Product> products) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search inventory...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('No products found'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  itemBuilder: (_, index) {
                    final product = products[index];
                    final low = product.stock <= product.reorder;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Text(
                          product.emoji,
                          style: const TextStyle(fontSize: 26),
                        ),
                        title: Text(product.name),
                        subtitle: Text(
                          'Stock: ${product.stock}  •  Reorder: ${product.reorder}',
                        ),
                        trailing: Icon(
                          Icons.add_box_outlined,
                          color: low ? Colors.red : AppColors.primary,
                        ),
                        onTap: () => _showStockDialog(context, product),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showStockDialog(BuildContext context, Product product) async {
    final controller = TextEditingController();
    final quantity = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Restock ${product.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Quantity to add'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amount = int.tryParse(controller.text.trim());
              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter a quantity greater than zero'),
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext, amount);
            },
            child: const Text('Add stock'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (quantity != null) Store.instance.updateStock(product, quantity);
  }

  Future<void> _showAddProductDialog(BuildContext context, Store store) async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final stockController = TextEditingController();
    var category = 'Beverages';
    final product = await showDialog<Product>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Product name'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price (UGX)'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                TextField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Initial stock'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const ['Beverages', 'Snacks', 'Groceries', 'Other']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => category = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text.trim());
                final stock = int.tryParse(stockController.text.trim());
                if (name.isEmpty ||
                    price == null ||
                    price <= 0 ||
                    stock == null ||
                    stock < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter a name, valid price, and non-negative stock',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  Product(
                    name: name,
                    emoji: '📦',
                    category: category,
                    price: price,
                    stock: stock,
                  ),
                );
              },
              child: const Text('Save product'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    if (product != null) store.addProduct(product);
  }
}
