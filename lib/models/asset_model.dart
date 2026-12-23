class Asset {
  final String id;
  final String assetName;
  final int stockQuantity;
  final String category;

  const Asset({
    required this.id,
    required this.assetName,
    required this.stockQuantity,
    required this.category,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString().trim() ?? '';
    final name = json['asset_name']?.toString().trim() ?? '';
    final rawStock = json['stock_quantity'];
    final stock = switch (rawStock) {
      num v => v.toInt(),
      String v => int.tryParse(v.trim()),
      _ => null,
    };

    final rawCategory = json['category']?.toString().trim() ?? '';
    final category = switch (rawCategory.toLowerCase()) {
      'consumable' => 'Consumable',
      'non-consumable' => 'Non-Consumable',
      _ => '',
    };

    if (id.isEmpty ||
        name.isEmpty ||
        category.isEmpty ||
        stock == null ||
        stock < 0) {
      throw const FormatException('Format data aset dari server tidak valid.');
    }

    return Asset(
      id: id,
      assetName: name,
      stockQuantity: stock,
      category: category,
    );
  }

  Map<String, dynamic> toRequestJson() => {
    'asset_name': assetName.trim(),
    'stock_quantity': stockQuantity,
    'category': category,
  };

  Asset copyWith({
    String? id,
    String? assetName,
    int? stockQuantity,
    String? category,
  }) => Asset(
    id: id ?? this.id,
    assetName: assetName ?? this.assetName,
    stockQuantity: stockQuantity ?? this.stockQuantity,
    category: category ?? this.category,
  );

  @override
  bool operator ==(Object other) =>
      other is Asset &&
      other.id == id &&
      other.assetName == assetName &&
      other.stockQuantity == stockQuantity &&
      other.category == category;

  @override
  int get hashCode => Object.hash(id, assetName, stockQuantity, category);
} 
