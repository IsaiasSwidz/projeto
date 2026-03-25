class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.quantity,
    required this.category,
    required this.createdAt,
    this.description,
  });

  final String id;
  final String ownerId;
  final String name;
  final int quantity;
  final String category;
  final DateTime createdAt;
  final String? description;

  InventoryItem copyWith({
    String? id,
    String? ownerId,
    String? name,
    int? quantity,
    String? category,
    DateTime? createdAt,
    String? description,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
    );
  }
}
