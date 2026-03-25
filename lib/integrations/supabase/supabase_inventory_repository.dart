import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../features/inventory/data/inventory_repository.dart';
import '../../features/inventory/domain/inventory_item.dart';

class SupabaseInventoryRepository implements InventoryRepository {
  SupabaseInventoryRepository({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<InventoryItem> createItem({
    required String userId,
    required String name,
    required int quantity,
    required String category,
    String? description,
  }) async {
    final response = await _client
        .from('inventory_items')
        .insert({
          'owner_id': userId,
          'name': name.trim(),
          'quantity': quantity,
          'category': category.trim(),
          'description': _normalizeDescription(description),
        })
        .select()
        .single();

    return _mapItem(Map<String, dynamic>.from(response));
  }

  @override
  Future<void> deleteItem({
    required String userId,
    required String itemId,
  }) async {
    await _client
        .from('inventory_items')
        .delete()
        .eq('id', itemId)
        .eq('owner_id', userId);
  }

  @override
  Future<List<InventoryItem>> fetchItems(String userId) async {
    final response = await _client
        .from('inventory_items')
        .select()
        .eq('owner_id', userId)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => _mapItem(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  @override
  Future<InventoryItem> updateItem({
    required String userId,
    required InventoryItem item,
  }) async {
    final response = await _client
        .from('inventory_items')
        .update({
          'name': item.name.trim(),
          'quantity': item.quantity,
          'category': item.category.trim(),
          'description': _normalizeDescription(item.description),
        })
        .eq('id', item.id)
        .eq('owner_id', userId)
        .select()
        .single();

    return _mapItem(Map<String, dynamic>.from(response));
  }

  InventoryItem _mapItem(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'].toString(),
      ownerId: json['owner_id'].toString(),
      name: json['name'].toString(),
      quantity: json['quantity'] as int,
      category: json['category'].toString(),
      description: json['description'] as String?,
      createdAt: DateTime.tryParse(json['created_at'].toString()) ??
          DateTime.now(),
    );
  }

  String? _normalizeDescription(String? description) {
    final value = description?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}
