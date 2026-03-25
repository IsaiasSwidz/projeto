import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state_card.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/inventory_item.dart';
import 'inventory_controller.dart';
import 'widgets/inventory_form_dialog.dart';
import 'widgets/inventory_item_tile.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    required this.authController,
    required this.inventoryController,
    required this.currentUserName,
    super.key,
  });

  final AuthController authController;
  final InventoryController inventoryController;
  final String currentUserName;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.inventoryController.addListener(_handleMessages);
  }

  @override
  void dispose() {
    widget.inventoryController.removeListener(_handleMessages);
    _searchController.dispose();
    super.dispose();
  }

  void _handleMessages() {
    if (!mounted) {
      return;
    }

    final controller = widget.inventoryController;
    final message = controller.errorMessage ?? controller.feedbackMessage;
    if (message == null) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    controller.consumeMessages();
  }

  Future<void> _openCreateDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return InventoryFormDialog(
          title: 'Novo item',
          onSubmit: (formData) {
            return widget.inventoryController.createItem(
              name: formData.name,
              quantity: formData.quantity,
              category: formData.category,
              description: formData.description,
            );
          },
        );
      },
    );
  }

  Future<void> _openEditDialog(InventoryItem item) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return InventoryFormDialog(
          title: 'Editar item',
          initialItem: item,
          onSubmit: (formData) {
            return widget.inventoryController.updateItem(
              item: item,
              name: formData.name,
              quantity: formData.quantity,
              category: formData.category,
              description: formData.description,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.inventoryController,
      builder: (context, _) {
        final controller = widget.inventoryController;
        final query = _searchController.text.trim().toLowerCase();
        final filteredItems = controller.items.where((item) {
          if (query.isEmpty) {
            return true;
          }

          return item.name.toLowerCase().contains(query) ||
              item.category.toLowerCase().contains(query) ||
              (item.description?.toLowerCase().contains(query) ?? false);
        }).toList();

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: controller.isLoading ? null : _openCreateDialog,
            label: const Text('Novo item'),
            icon: const Icon(Icons.add),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    SectionCard(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runSpacing: 20,
                        spacing: 20,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 520,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Olá, ${widget.currentUserName}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Gerencie o inventário por usuário, acompanhe quantidade total e mantenha os dados organizados.',
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              OutlinedButton.icon(
                                onPressed: widget.authController.isLoading
                                    ? null
                                    : widget.authController.logout,
                                icon: const Icon(Icons.logout),
                                label: const Text('Sair'),
                              ),
                              FilledButton.icon(
                                onPressed: controller.isLoading ? null : _openCreateDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Adicionar item'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        StatChip(
                          label: 'Itens cadastrados',
                          value: controller.items.length.toString(),
                          icon: Icons.inventory_2_outlined,
                        ),
                        StatChip(
                          label: 'Quantidade total',
                          value: controller.totalQuantity.toString(),
                          icon: Icons.stacked_bar_chart,
                        ),
                        StatChip(
                          label: 'Categorias',
                          value: controller.categoryCount.toString(),
                          icon: Icons.category_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionCard(
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 360,
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Buscar por nome, categoria ou descrição',
                                prefixIcon: Icon(Icons.search),
                              ),
                            ),
                          ),
                          if (controller.isLoading)
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 10),
                                Text('Sincronizando inventário...'),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (filteredItems.isEmpty)
                      const EmptyStateCard(
                        title: 'Nenhum item encontrado',
                        subtitle: 'Crie itens ou ajuste a busca para visualizar o inventário.',
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth > 1000 ? 2 : 1;

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredItems.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              childAspectRatio: columns == 2 ? 2.5 : 2.2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return InventoryItemTile(
                                item: item,
                                onEdit: () => _openEditDialog(item),
                                onDelete: () => widget.inventoryController.deleteItem(item.id),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
