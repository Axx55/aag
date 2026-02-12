class StoreSettings {
  final String id;
  final String? storeName;
  final String? currency;
  final String? description;
  final String? googleMapUrl;
  final String? whatsapp;
  final String? instagram;
  final String? facebook;
  final String? currencyCode;
  final String? currencySymbol;
  final DateTime updatedAt;

  StoreSettings({
    required this.id,
    this.storeName,
    this.currency,
    this.description,
    this.googleMapUrl,
    this.whatsapp,
    this.instagram,
    this.facebook,
    this.currencyCode,
    this.currencySymbol,
    required this.updatedAt,
  });

  factory StoreSettings.fromJson(Map<String, dynamic> json) {
    return StoreSettings(
      id: json['id'],
      storeName: json['store_name'],
      currency: json['currency'],
      description: json['description'],
      googleMapUrl: json['google_map_url'],
      whatsapp: json['whatsapp'],
      instagram: json['instagram'],
      facebook: json['facebook'],
      currencyCode: json['currency_code'],
      currencySymbol: json['currency_symbol'],
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'store_name': storeName,
      'currency': currency,
      'description': description,
      'google_map_url': googleMapUrl,
      'whatsapp': whatsapp,
      'instagram': instagram,
      'facebook': facebook,
      'currency_code': currencyCode,
    };
  }

  StoreSettings copyWith({
    String? storeName,
    String? currency,
    String? description,
    String? googleMapUrl,
    String? whatsapp,
    String? instagram,
    String? facebook,
    String? currencyCode,
    String? currencySymbol,
  }) {
    return StoreSettings(
      id: id,
      storeName: storeName ?? this.storeName,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      googleMapUrl: googleMapUrl ?? this.googleMapUrl,
      whatsapp: whatsapp ?? this.whatsapp,
      instagram: instagram ?? this.instagram,
      facebook: facebook ?? this.facebook,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      updatedAt: updatedAt,
    );
  }
}

class Currency {
  final String code;
  final String name;
  final String symbol;

  Currency({required this.code, required this.name, required this.symbol});

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      code: json['code'],
      name: json['name'],
      symbol: json['symbol'],
    );
  }
}
