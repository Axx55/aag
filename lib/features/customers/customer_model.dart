class Customer {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final int ordersCount;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.ordersCount = 0,
    required this.createdAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      ordersCount: json['orders_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'orders_count': ordersCount,
    };
  }
}
