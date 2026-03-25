import '../domain/inventory_item.dart';

abstract class InventoryRepository {
  Future<List<InventoryItem>> fetchItems(String userId);

  Future<InventoryItem> createItem({
    required String userId,
    required String name,
    required int quantity,
    required String category,
    String? description,
  });

  Future<InventoryItem> updateItem({
    required String userId,
    required InventoryItem item,
  });

  Future<void> deleteItem({
    required String userId,
    required String itemId,
  });
}
