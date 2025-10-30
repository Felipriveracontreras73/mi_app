import 'package:flutter/material.dart';
import '../models/harvest.dart';
import '../data/fake_data.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class HarvestScreen extends StatefulWidget {
  @override
  State<HarvestScreen> createState() => _HarvestScreenState();
}

class _HarvestScreenState extends State<HarvestScreen> {
  final _cropController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _partnerController = TextEditingController();
  final _observationsController = TextEditingController();
  final _socioIdController = TextEditingController();
  final _tipoCultivoIdController = TextEditingController();
  final _categoriaIdController = TextEditingController();
  String _category = "primera";
  String _quality = "buena";
  DateTime _selectedDate = DateTime.now();

  List<Map<String, dynamic>> _harvestRows = [];

  @override
  void initState() {
    super.initState();
    _refreshFromApi();
  }

  Future<void> _refreshFromApi() async {
    try {
      final data = await ApiService.getHarvests();
      setState(() {
        _harvestRows = data;
      });
    } catch (e) {
      // fallback a datos locales si no hay backend
      setState(() {
        _harvestRows = FakeDatabase.harvests.map((h) => {
          'tipo_cultivo': h.crop,
          'categoria': h.category,
          'cantidad': h.quantity,
          'unidad': h.unit,
          'fecha_cosecha': h.date.toIso8601String(),
          'socio_nombre': h.partner,
          'calidad': h.quality,
        }).toList();
      });
    }
  }

  Future<void> _addHarvest() async {
    // Validación para verificar que los campos no estén vacíos
    if (_cropController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _unitController.text.isEmpty ||
        _partnerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Cultivo, cantidad, unidad y socio son obligatorios"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    // Intentar convertir la cantidad a un número y manejar posibles errores
    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Cantidad debe ser un número positivo"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    // IDs necesarios para backend
    final socioId = _socioIdController.text.trim();
    final tipoId = int.tryParse(_tipoCultivoIdController.text.trim());
    final categoriaId = int.tryParse(_categoriaIdController.text.trim());

    if (socioId.isEmpty || tipoId == null || categoriaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Ingresa socio_id, tipo_cultivo_id y categoria_id"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    try {
      await ApiService.createHarvest({
        'socio_id': socioId,
        'tipo_cultivo_id': tipoId,
        'categoria_id': categoriaId,
        'cantidad': quantity,
        'unidad': _unitController.text,
        'fecha_cosecha': _selectedDate.toIso8601String().substring(0, 10),
        'dia_semana': Harvest.getDayOfWeek(_selectedDate),
        'calidad': _quality,
        'observaciones': _observationsController.text,
      });

      _cropController.clear();
      _quantityController.clear();
      _unitController.clear();
      _partnerController.clear();
      _observationsController.clear();
      _socioIdController.clear();
      _tipoCultivoIdController.clear();
      _categoriaIdController.clear();
      _selectedDate = DateTime.now();

      await _refreshFromApi();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Cosecha registrada en servidor"),
          backgroundColor: Colors.green[600],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al crear cosecha: $e"), backgroundColor: Colors.red[600]),
      );
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = FakeDatabase.harvests;

    return Scaffold(
      appBar: AppBar(
        title: Text("Cosechas"),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Formulario de cosecha
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Registrar Nueva Cosecha",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Fila 1: Cultivo y Cantidad
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _cropController,
                            decoration: InputDecoration(
                              labelText: "Cultivo",
                              prefixIcon: Icon(Icons.eco),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _quantityController,
                            decoration: InputDecoration(
                              labelText: "Cantidad",
                              prefixIcon: Icon(Icons.scale),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    // Fila 2: Unidad y Socio
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _unitController,
                            decoration: InputDecoration(
                              labelText: "Unidad (kg, lt, etc.)",
                              prefixIcon: Icon(Icons.straighten),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _partnerController,
                            decoration: InputDecoration(
                              labelText: "Socio",
                              prefixIcon: Icon(Icons.person),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    // IDs requeridos por backend
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _socioIdController,
                            decoration: InputDecoration(
                              labelText: "socio_id (backend)",
                              prefixIcon: Icon(Icons.badge),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _tipoCultivoIdController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: "tipo_cultivo_id",
                              prefixIcon: Icon(Icons.tag),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _categoriaIdController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: "categoria_id",
                              prefixIcon: Icon(Icons.layers),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    // Fila 3: Categoría y Calidad
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _category,
                            decoration: InputDecoration(
                              labelText: "Categoría",
                              prefixIcon: Icon(Icons.category),
                            ),
                            onChanged: (val) => setState(() => _category = val!),
                            items: ["primera", "segunda", "tercera"]
                                .map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase())))
                                .toList(),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _quality,
                            decoration: InputDecoration(
                              labelText: "Calidad",
                              prefixIcon: Icon(Icons.star),
                            ),
                            onChanged: (val) => setState(() => _quality = val!),
                            items: [
                              DropdownMenuItem(value: "excelente", child: Row(
                                children: [
                                  Icon(Icons.star, color: Colors.green, size: 16),
                                  SizedBox(width: 8),
                                  Text("Excelente"),
                                ],
                              )),
                              DropdownMenuItem(value: "buena", child: Row(
                                children: [
                                  Icon(Icons.thumb_up, color: Colors.blue, size: 16),
                                  SizedBox(width: 8),
                                  Text("Buena"),
                                ],
                              )),
                              DropdownMenuItem(value: "regular", child: Row(
                                children: [
                                  Icon(Icons.help_outline, color: Colors.orange, size: 16),
                                  SizedBox(width: 8),
                                  Text("Regular"),
                                ],
                              )),
                              DropdownMenuItem(value: "mala", child: Row(
                                children: [
                                  Icon(Icons.thumb_down, color: Colors.red, size: 16),
                                  SizedBox(width: 8),
                                  Text("Mala"),
                                ],
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    // Fecha de cosecha
                    InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: "Fecha de Cosecha",
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Observaciones
                    TextField(
                      controller: _observationsController,
                      decoration: InputDecoration(
                        labelText: "Observaciones (opcional)",
                        prefixIcon: Icon(Icons.note),
                      ),
                      maxLines: 2,
                    ),
                    SizedBox(height: 16),
                    
                    // Botón para agregar
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _addHarvest,
                        icon: Icon(Icons.add),
                        label: Text("Registrar Cosecha"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 16),
            
            // Listado de cosechas
            Expanded(
              child: Card(
                elevation: 4,
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.list, color: Color(0xFF2E7D32)),
                          SizedBox(width: 8),
                          Text(
                            "Historial de Cosechas (${_harvestRows.isEmpty ? list.length : _harvestRows.length})",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: (_harvestRows.isEmpty && list.isEmpty)
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.eco, size: 64, color: Colors.grey[400]),
                                  SizedBox(height: 16),
                                  Text(
                                    "No hay cosechas registradas",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _refreshFromApi,
                              child: ListView.builder(
                                itemCount: _harvestRows.isNotEmpty ? _harvestRows.length : list.length,
                                itemBuilder: (_, i) {
                                  if (_harvestRows.isNotEmpty) {
                                    final r = _harvestRows[i];
                                    return Card(
                                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: Colors.green.withOpacity(0.2),
                                          child: Icon(Icons.grass, color: Colors.green),
                                        ),
                                        title: Text(
                                          (r['tipo_cultivo'] ?? r['crop'] ?? '').toString(),
                                          style: TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("${r['cantidad']} ${r['unidad']} - ${(r['categoria'] ?? '').toString().toUpperCase()}"),
                                            if (r['socio_nombre'] != null) Text("Socio: ${r['socio_nombre']}")
                                          ],
                                        ),
                                      ),
                                    );
                                  } else {
                                    final h = list[i];
                                    return Card(
                                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: h.getQualityColor().withOpacity(0.2),
                                          child: Icon(
                                            h.getQualityIcon(),
                                            color: h.getQualityColor(),
                                          ),
                                        ),
                                        title: Text(
                                          h.crop,
                                          style: TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text("${h.quantity} ${h.unit} - ${h.category.toUpperCase()}"),
                                            Text("Socio: ${h.partner}"),
                                            Text("${DateFormat('dd/MM/yyyy').format(h.date)} (${h.dayOfWeek})"),
                                            if (h.observations != null)
                                              Text("Obs: ${h.observations}", style: TextStyle(fontStyle: FontStyle.italic)),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
