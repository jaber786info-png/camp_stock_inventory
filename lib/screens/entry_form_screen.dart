import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../providers/entry_provider.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({Key? key}) : super(key: key);

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _campController = TextEditingController();
  final _entryByController = TextEditingController();
  DateTime _entryDate = DateTime.now();
  String _inventoryType = 'Purchase';
  final _warehouseController = TextEditingController();
  final _supplierController = TextEditingController();
  final _poController = TextEditingController();
  final _grnController = TextEditingController();

  final List<ItemFormData> _items = [ItemFormData()];

  final List<String> _inventoryTypes = [
    'Purchase',
    'Transfer',
    'Return',
    'Adjustment'
  ];

  @override
  void dispose() {
    _campController.dispose();
    _entryByController.dispose();
    _warehouseController.dispose();
    _supplierController.dispose();
    _poController.dispose();
    _grnController.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add(ItemFormData());
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _entryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _entryDate = picked;
      });
    }
  }

  Future<void> _saveEntry() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item')),
      );
      return;
    }

    final items = _items
        .map((itemData) => Item(
              category: itemData.categoryController.text,
              name: itemData.nameController.text,
              unit: itemData.unitController.text,
              code: itemData.codeController.text,
              quantity: double.parse(itemData.quantityController.text),
              description: itemData.descriptionController.text.isEmpty
                  ? null
                  : itemData.descriptionController.text,
            ))
        .toList();

    final entry = Entry(
      camp: _campController.text,
      entryBy: _entryByController.text,
      entryDate: _entryDate,
      inventoryType: _inventoryType,
      warehouse: _warehouseController.text.isEmpty
          ? null
          : _warehouseController.text,
      supplier:
          _supplierController.text.isEmpty ? null : _supplierController.text,
      po: _poController.text.isEmpty ? null : _poController.text,
      grn: _grnController.text.isEmpty ? null : _grnController.text,
      items: items,
    );

    await Provider.of<EntryProvider>(context, listen: false).addEntry(entry);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry saved successfully')),
      );

      _formKey.currentState!.reset();
      _campController.clear();
      _entryByController.clear();
      _warehouseController.clear();
      _supplierController.clear();
      _poController.clear();
      _grnController.clear();
      setState(() {
        _entryDate = DateTime.now();
        _inventoryType = 'Purchase';
        _items.clear();
        _items.add(ItemFormData());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveEntry,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _campController,
              decoration: const InputDecoration(
                labelText: 'Camp *',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _entryByController,
              decoration: const InputDecoration(
                labelText: 'Entry By *',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Entry Date'),
              subtitle: Text(DateFormat('yyyy-MM-dd').format(_entryDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _selectDate,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _inventoryType,
              decoration: const InputDecoration(
                labelText: 'Inventory Type *',
                border: OutlineInputBorder(),
              ),
              items: _inventoryTypes
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _inventoryType = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            if (_inventoryType == 'Purchase' ||
                _inventoryType == 'Transfer') ...[
              TextFormField(
                controller: _warehouseController,
                decoration: const InputDecoration(
                  labelText: 'Warehouse',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_inventoryType == 'Purchase') ...[
              TextFormField(
                controller: _supplierController,
                decoration: const InputDecoration(
                  labelText: 'Supplier',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _poController,
                decoration: const InputDecoration(
                  labelText: 'PO Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _grnController,
                decoration: const InputDecoration(
                  labelText: 'GRN Number',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Items',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return ItemFormWidget(
                key: ValueKey(item.id),
                itemData: item,
                index: index,
                onRemove: () => _removeItem(index),
                canRemove: _items.length > 1,
              );
            }).toList(),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveEntry,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('Save Entry'),
            ),
          ],
        ),
      ),
    );
  }
}

class ItemFormData {
  final String id = DateTime.now().millisecondsSinceEpoch.toString();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController unitController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
}

class ItemFormWidget extends StatelessWidget {
  final ItemFormData itemData;
  final int index;
  final VoidCallback onRemove;
  final bool canRemove;

  const ItemFormWidget({
    Key? key,
    required this.itemData,
    required this.index,
    required this.onRemove,
    required this.canRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item ${index + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (canRemove)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: itemData.categoryController,
              decoration: const InputDecoration(
                labelText: 'Category *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: itemData.nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: itemData.unitController,
                    decoration: const InputDecoration(
                      labelText: 'Unit *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: itemData.codeController,
                    decoration: const InputDecoration(
                      labelText: 'Code *',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: (value) =>
                        value?.isEmpty ?? true ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: itemData.quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity *',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.isEmpty ?? true) return 'Required';
                if (double.tryParse(value!) == null) {
                  return 'Invalid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: itemData.descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}