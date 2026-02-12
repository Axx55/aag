class Product {
  final String id;
  final String? description;
  final String name;
  final String? categoryId;
  final String? categoryName; // For convenience in lists
  final double? price;
  final int stock;
  final String? sku;
  final String status;
  final String? imageUrl;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    this.description,
    this.categoryId,
    this.categoryName,
    this.price,
    this.stock = 0,
    this.sku,
    this.status = 'available',
    this.imageUrl,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      categoryId: json['category_id'],
      categoryName:
          json['category_name'] ??
          json['categories']?['name'], // Support both RPC and Join
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      stock: json['stock'] ?? 0,
      sku: json['sku'],
      status: json['status'] ?? 'available',
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category_id': categoryId,
      'price': price,
      'stock': stock,
      'sku': sku,
      'status': status,
      'image_url': imageUrl,
    };
  }
}
