import 'package:flutter/material.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/inventory_item.dart';

class InventoryFormData {
  const InventoryFormData({
    required this.name,
    required this.quantity,
    required this.category,
    this.description,
  });

  final String name;
  final int quantity;
  final String category;
  final String? description;
}

class InventoryFormDialog extends StatefulWidget {
  const InventoryFormDialog({
    required this.title,
    required this.onSubmit,
    this.initialItem,
    super.key,
  });

  final String title;
  final InventoryItem? initialItem;
  final Future<bool> Function(InventoryFormData formData) onSubmit;

  @override
  State<InventoryFormDialog> createState() => _InventoryFormDialogState();
}

class _InventoryFormDialogState extends State<InventoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item?.quantity.toString() ?? '',
    );
    _categoryController = TextEditingController(text: item?.category ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final success = await widget.onSubmit(
      InventoryFormData(
        name: _nameController.text,
        quantity: int.parse(_quantityController.text.trim()),
        category: _categoryController.text,
        description: _descriptionController.text,
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  validator: (value) => Validators.required(
                    value,
                    fieldName: 'Nome',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  validator: Validators.quantity,
                  decoration: const InputDecoration(
                    labelText: 'Quantidade',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _categoryController,
                  validator: (value) => Validators.required(
                    value,
                    fieldName: 'Categoria',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descrição (opcional)',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: Text(_isSaving ? 'Salvando...' : 'Salvar'),
        ),
      ],
    );
  }
}
