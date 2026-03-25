import 'package:flutter/material.dart';

import '../data/inventory_repository.dart';
import '../domain/inventory_item.dart';

class InventoryController extends ChangeNotifier {
  InventoryController({required InventoryRepository repository})
      : _repository = repository;

  final InventoryRepository _repository;

  List<InventoryItem> items = const [];
  bool isLoading = false;
  String? currentUserId;
  String? feedbackMessage;
  String? errorMessage;

  int get totalQuantity =>
      items.fold(0, (total, item) => total + item.quantity);

  int get categoryCount =>
      items.map((item) => item.category.toLowerCase()).toSet().length;

  Future<void> loadForUser(String userId) async {
    currentUserId = userId;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      items = await _repository.fetchItems(userId);
    } catch (_) {
      errorMessage = 'Falha ao carregar o inventário.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearSession() {
    currentUserId = null;
    items = const [];
    feedbackMessage = null;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> createItem({
    required String name,
    required int quantity,
    required String category,
    String? description,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      errorMessage = 'Sessão inválida.';
      notifyListeners();
      return false;
    }

    return _runMutation(() async {
      await _repository.createItem(
        userId: userId,
        name: name,
        quantity: quantity,
        category: category,
        description: description,
      );
      items = await _repository.fetchItems(userId);
      feedbackMessage = 'Item criado com sucesso.';
      return true;
    });
  }

  Future<bool> updateItem({
    required InventoryItem item,
    required String name,
    required int quantity,
    required String category,
    String? description,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      errorMessage = 'Sessão inválida.';
      notifyListeners();
      return false;
    }

    return _runMutation(() async {
      await _repository.updateItem(
        userId: userId,
        item: item.copyWith(
          ownerId: userId,
          name: name.trim(),
          quantity: quantity,
          category: category.trim(),
          description: description?.trim().isEmpty ?? true ? null : description?.trim(),
        ),
      );
      items = await _repository.fetchItems(userId);
      feedbackMessage = 'Item atualizado com sucesso.';
      return true;
    });
  }

  Future<bool> deleteItem(String itemId) async {
    final userId = currentUserId;
    if (userId == null) {
      errorMessage = 'Sessão inválida.';
      notifyListeners();
      return false;
    }

    return _runMutation(() async {
      await _repository.deleteItem(userId: userId, itemId: itemId);
      items = await _repository.fetchItems(userId);
      feedbackMessage = 'Item removido com sucesso.';
      return true;
    });
  }

  void consumeMessages() {
    feedbackMessage = null;
    errorMessage = null;
  }

  Future<bool> _runMutation(Future<bool> Function() action) async {
    isLoading = true;
    errorMessage = null;
    feedbackMessage = null;
    notifyListeners();

    try {
      return await action();
    } catch (_) {
      errorMessage = 'Não foi possível concluir a operação.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
