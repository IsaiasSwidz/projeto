import '../domain/inventory_item.dart';
import 'inventory_repository.dart';

class InMemoryInventoryRepository implements InventoryRepository {
  final Map<String, List<InventoryItem>> _itemsByUser = {};

  @override
  Future<InventoryItem> createItem({
    required String userId,
    required String name,
    required int quantity,
    required String category,
    String? description,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final item = InventoryItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      ownerId: userId,
      name: name.trim(),
      quantity: quantity,
      category: category.trim(),
      description: description?.trim().isEmpty ?? true ? null : description?.trim(),
      createdAt: DateTime.now(),
    );

    final items = _itemsByUser.putIfAbsent(userId, _seedData);
    items.add(item);
    return item;
  }

  @override
  Future<void> deleteItem({
    required String userId,
    required String itemId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final items = _itemsByUser[userId];
    items?.removeWhere((item) => item.id == itemId);
  }

  @override
  Future<List<InventoryItem>> fetchItems(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return List<InventoryItem>.from(_itemsByUser.putIfAbsent(userId, _seedData))
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<InventoryItem> updateItem({
    required String userId,
    required InventoryItem item,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final items = _itemsByUser.putIfAbsent(userId, _seedData);
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) {
      throw StateError('Item não encontrado.');
    }

    items[index] = item;
    return item;
  }

  List<InventoryItem> _seedData() {
    return [
      InventoryItem(
        id: 'seed-1',
        ownerId: '',
        name: 'Teclado mecânico',
        quantity: 8,
        category: 'Periféricos',
        description: 'Lote de equipamentos para bancada de testes.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      InventoryItem(
        id: 'seed-2',
        ownerId: '',
        name: 'Monitor 24"',
        quantity: 3,
        category: 'Displays',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
