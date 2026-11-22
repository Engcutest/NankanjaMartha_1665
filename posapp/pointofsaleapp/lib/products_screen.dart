import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'create_sale_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _query = '';
  String _category = 'All';
  final _categories = ['All', 'Beverages', 'Snacks', 'Groceries'];

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final items = store.products
        .where(
          (p) =>
              (_category == 'All' || p.category == _category) &&
              p.name.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Open cart',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateSaleScreen()),
            ),
            icon: AnimatedBuilder(
              animation: store,
              builder: (context, _) => Badge(
                label: Text('${store.cart.length}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (_, i) {
                final c = _categories[i];
                final selected = c == _category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8, top: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = c),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                    backgroundColor: Theme.of(context).colorScheme.surface,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final p = items[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Text(
                      p.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(p.name),
                    subtitle: Text(
                      'UGX ${p.price.toStringAsFixed(0)} • Stock: ${p.stock}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.add_circle,
                        color: AppColors.primary,
                        size: 30,
                      ),
                      onPressed: () {
                        final added = store.addToCart(p);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? '${p.name} added to cart'
                                  : '${p.name} is out of stock',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    onTap: () {
                      if (store.addToCart(p)) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreateSaleScreen(),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${p.name} is out of stock')),
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateSaleScreen()),
        ),
        icon: const Icon(Icons.shopping_cart_outlined),
        label: AnimatedBuilder(
          animation: store,
          builder: (context, _) => Text('Cart (${store.cart.length})'),
        ),
      ),
    );
  }
}
