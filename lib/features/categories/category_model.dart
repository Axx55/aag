class Category {
  final String id;
  final String name;
  final String? icon;
  final String? color;
  final int productCount;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    this.icon,
    this.color,
    this.productCount = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {'name': name, 'icon': icon, 'color': color};
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      icon: map['icon'],
      color: map['color'],
      productCount: map['product_count']?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
