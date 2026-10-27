import 'package:flutter/foundation.dart';

import 'models.dart';

class Store extends ChangeNotifier {
  static final Store instance = Store._();
  Store._();

  String businessName = 'My Store';
  String businessType = 'Retail Store';
  String userName = '';
  final Set<String> _enabledPaymentMethods = {
    'Card',
    'Mobile Money',
    'Bank Transfer',
  };

  final List<Product> products = [
    Product(
      name: 'Coca Cola 500ml',
      emoji: '🥤',
      category: 'Beverages',
      price: 2500,
      stock: 58,
    ),
    Product(
      name: 'Sprite 500ml',
      emoji: '🧃',
      category: 'Beverages',
      price: 2500,
      stock: 45,
    ),
    Product(
      name: 'Water 500ml',
      emoji: '💧',
      category: 'Beverages',
      price: 1000,
      stock: 100,
    ),
    Product(
      name: 'Bread',
      emoji: '🍞',
      category: 'Groceries',
      price: 3000,
      stock: 30,
    ),
    Product(
      name: 'Chips',
      emoji: '🍟',
      category: 'Snacks',
      price: 2000,
      stock: 45,
    ),
  ];

  final List<Customer> customers = [
    Customer(name: 'John Mwungi', phone: '+256 700 123 456'),
    Customer(name: 'Sarah Nakato', phone: '+256 772 987 654'),
    Customer(name: 'David Kato', phone: '+256 703 456 789'),
    Customer(name: 'Aisha Namulindwa', phone: '+256 751 234 567'),
    Customer(name: 'Peter Ssemanda', phone: '+256 787 654 321'),
  ];

  final List<Txn> transactions = [
    Txn(title: 'Cash Sale', amount: 45000, time: '10:24 AM'),
    Txn(title: 'Card Payment', amount: 120000, time: '09:50 AM', emoji: '💳'),
    Txn(title: 'Mobile Money', amount: 80000, time: '09:15 AM', emoji: '📱'),
  ];

  final List<CartItem> cart = [];
  Customer? selectedCustomer;

  bool addToCart(Product product) {
    final index = cart.indexWhere((item) => item.product == product);
    final quantity = index < 0 ? 0 : cart[index].qty;
    if (quantity >= product.stock) return false;
    if (index >= 0) {
      cart[index].qty++;
    } else {
      cart.add(CartItem(product, 1));
    }
    notifyListeners();
    return true;
  }

  bool changeQty(int index, int delta) {
    if (index < 0 || index >= cart.length) return false;
    final item = cart[index];
    final quantity = item.qty + delta;
    if (quantity > item.product.stock) return false;
    if (quantity <= 0) {
      cart.removeAt(index);
    } else {
      item.qty = quantity;
    }
    notifyListeners();
    return true;
  }

  void addCustomer(Customer customer) {
    customers.add(customer);
    notifyListeners();
  }

  void selectCustomer(Customer? customer) {
    selectedCustomer = customer;
    notifyListeners();
  }

  void addProduct(Product product) {
    products.add(product);
    notifyListeners();
  }

  void updateStock(Product product, int quantity) {
    product.stock += quantity;
    notifyListeners();
  }

  void updateBusinessProfile({required String name, required String type}) {
    businessName = name;
    businessType = type;
    notifyListeners();
  }

  bool isPaymentMethodEnabled(String method) =>
      method == 'Cash' || _enabledPaymentMethods.contains(method);

  bool togglePaymentMethod(String method) {
    final enabled = _enabledPaymentMethods.contains(method);
    if (enabled) {
      _enabledPaymentMethods.remove(method);
    } else {
      _enabledPaymentMethods.add(method);
    }
    notifyListeners();
    return !enabled;
  }

  bool completeSale({required String paymentMethod}) {
    if (cart.isEmpty || cart.any((item) => item.qty > item.product.stock)) {
      return false;
    }

    for (final item in cart) {
      item.product.stock -= item.qty;
    }
    final now = DateTime.now();
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final time =
        '$hour:${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'AM' : 'PM'}';
    transactions.insert(
      0,
      Txn(
        title: selectedCustomer == null
            ? '$paymentMethod Sale'
            : '$paymentMethod Sale - ${selectedCustomer!.name}',
        amount: total,
        time: time,
        paymentMethod: paymentMethod,
        emoji: switch (paymentMethod) {
          'Card' => '💳',
          'Mobile Money' => '📱',
          'Bank Transfer' => '🏦',
          _ => '💵',
        },
      ),
    );
    cart.clear();
    selectedCustomer = null;
    notifyListeners();
    return true;
  }

  double get subtotal => cart.fold(0.0, (sum, item) => sum + item.total);
  double get tax => subtotal * 0.16;
  double get total => subtotal + tax;
}
