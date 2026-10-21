class Product {
  final String name, emoji, category;
  final double price;
  int stock, reorder;

  Product({
    required this.name,
    required this.emoji,
    required this.category,
    required this.price,
    required this.stock,
    this.reorder = 20,
  });
}

class Customer {
  final String name, phone;

  Customer({required this.name, required this.phone});
}

class CartItem {
  final Product product;
  int qty;

  CartItem(this.product, this.qty);

  double get total => product.price * qty;
}

class Txn {
  final String title, time, emoji, paymentMethod;
  final double amount;

  Txn({
    required this.title,
    required this.amount,
    required this.time,
    this.emoji = '💵',
    this.paymentMethod = 'Cash',
  });
}
