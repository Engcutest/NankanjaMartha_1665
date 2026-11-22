import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _range = '7 Days';
  final _ranges = ['7 Days', '30 Days', 'Custom'];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reports'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Sales'),
              Tab(text: 'Inventory'),
              Tab(text: 'Customers'),
            ],
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
          ),
        ),
        body: TabBarView(
          children: [_salesReport(), _inventoryReport(), _customerReport()],
        ),
      ),
    );
  }

  Widget _salesReport() {
    final store = Store.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final totalSales = store.transactions.fold<double>(
          0,
          (total, transaction) => total + transaction.amount,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: _ranges.map((range) {
                final selected = range == _range;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(range),
                    selected: selected,
                    onSelected: (_) => setState(() => _range = range),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                    backgroundColor: Theme.of(context).colorScheme.surface,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sales (${_range.toLowerCase()})'),
                  const SizedBox(height: 4),
                  Text(
                    ugx(totalSales),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(
                    height: 140,
                    child: CustomPaint(painter: _TrendPainter()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Recent transactions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...store.transactions.map(
              (transaction) => Card(
                child: ListTile(
                  leading: Text(
                    transaction.emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                  title: Text(transaction.title),
                  subtitle: Text(
                    '${transaction.paymentMethod} · ${transaction.time}',
                  ),
                  trailing: Text(ugx(transaction.amount)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _inventoryReport() {
    final store = Store.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final lowStock = store.products
            .where((product) => product.stock <= product.reorder)
            .toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _summaryCard(
              'Products in stock',
              '${store.products.length} products',
              Icons.inventory_2_outlined,
            ),
            const SizedBox(height: 12),
            _summaryCard(
              'Low stock',
              '${lowStock.length} products need restocking',
              Icons.warning_amber_outlined,
            ),
            const SizedBox(height: 12),
            ...lowStock.map(
              (product) => Card(
                child: ListTile(
                  title: Text(product.name),
                  subtitle: Text('Reorder level: ${product.reorder}'),
                  trailing: Text('${product.stock} left'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _customerReport() {
    final store = Store.instance;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _summaryCard(
            'Customers',
            '${store.customers.length} registered',
            Icons.group_outlined,
          ),
          const SizedBox(height: 12),
          ...store.customers.map(
            (customer) => Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(customer.name),
                subtitle: Text(customer.phone),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1;
    for (int i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final data = [0.3, 0.4, 0.55, 0.5, 0.7, 0.62, 0.85];
    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = size.width * i / (data.length - 1);
      final y = size.height * (1 - data[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
