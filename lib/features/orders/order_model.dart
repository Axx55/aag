class Order {
  final String id;
  final String? customerId;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItem>? items;

  Order({
    required this.id,
    this.customerId,
    this.totalAmount = 0.0,
    this.status = 'pending',
    required this.createdAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customerId: json['customer_id'],
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
      items: json['order_items'] != null
          ? (json['order_items'] as List)
                .map((e) => OrderItem.fromJson(e))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customer_id': customerId,
      'total_amount': totalAmount,
      'status': status,
    };
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String? productId;
  final int quantity;
  final double price;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    this.quantity = 1,
    this.price = 0.0,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      quantity: json['quantity'] ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
