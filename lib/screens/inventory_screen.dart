import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../services/local_inventory_service.dart';

class InventoryScreen extends StatefulWidget {
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  String _category = "planta";
  List<InventoryItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await LocalInventoryService().getAll();
    setState(() {
      _items = items;
    });
  }

  Future<void> _addItem() async {
    if (_nameController.text.isEmpty || _quantityController.text.isEmpty || _unitController.text.isEmpty) return;

    final item = InventoryItem(
      name: _nameController.text,
      quantity: double.tryParse(_quantityController.text) ?? 0,
      unit: _unitController.text,
      category: _category,
    );

    await LocalInventoryService().add(item);
    await _loadItems();
    _nameController.clear();
    _quantityController.clear();
    _unitController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final list = _items;

    return Scaffold(
      appBar: AppBar(title: Text("Inventario")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: "Nombre del ítem")),
            TextField(controller: _quantityController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Cantidad")),
            TextField(controller: _unitController, decoration: InputDecoration(labelText: "Unidad (kg, lt, etc.)")),
            DropdownButton<String>(
              value: _category,
              onChanged: (val) => setState(() => _category = val!),
              items: ["planta", "fertilizante", "pesticida"].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            ),
            ElevatedButton(onPressed: _addItem, child: Text("Agregar al inventario")),
            Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final item = list[i];
                  return ListTile(
                    title: Text("${item.name} (${item.category})"),
                    subtitle: Text("Cantidad: ${item.quantity} ${item.unit}"),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red[700]),
                      tooltip: 'Eliminar',
                      onPressed: () async {
                        if (item.id != null) {
                          await LocalInventoryService().delete(item.id!);
                          await _loadItems();
                        }
                      },
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}