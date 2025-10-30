import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sale.dart';
import '../data/fake_data.dart';
import '../services/api_service.dart';

class SalesScreen extends StatefulWidget {
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> with TickerProviderStateMixin {
  final _cropController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _buyerController = TextEditingController();
  final _partnerController = TextEditingController();
  final _clienteIdController = TextEditingController();
  final _socioIdController = TextEditingController();
  final _tipoCultivoIdController = TextEditingController();
  late TabController _tabController;
  String _selectedFilter = 'todos';

  List<Map<String, dynamic>> _salesRows = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refreshFromApi();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshFromApi() async {
    try {
      final data = await ApiService.getSales();
      setState(() {
        _salesRows = data;
      });
    } catch (e) {
      // mantener fake si no hay backend
      setState(() {
        _salesRows = [];
      });
    }
  }

  void _addSale() {
    if (_cropController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _buyerController.text.isEmpty ||
        _partnerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Todos los campos son obligatorios"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    final quantity = double.tryParse(_quantityController.text);
    final price = double.tryParse(_priceController.text);
    
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("La cantidad debe ser un número positivo"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("El precio debe ser un número positivo"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    final clienteId = int.tryParse(_clienteIdController.text.trim());
    final socioId = _socioIdController.text.trim();
    final tipoId = int.tryParse(_tipoCultivoIdController.text.trim());

    if (clienteId == null || socioId.isEmpty || tipoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Ingresa cliente_id, socio_id y tipo_cultivo_id"), backgroundColor: Colors.red[600]),
      );
      return;
    }

    () async {
      try {
        await ApiService.createSale({
          'cliente_id': clienteId,
          'socio_id': socioId,
          'tipo_cultivo_id': tipoId,
          'cantidad': quantity,
          'precio_unitario': price,
          'total': quantity * price,
          'comision_socio': 0,
          'observaciones': '',
        });

        _cropController.clear();
        _quantityController.clear();
        _priceController.clear();
        _buyerController.clear();
        _partnerController.clear();
        _clienteIdController.clear();
        _socioIdController.clear();
        _tipoCultivoIdController.clear();

        await _refreshFromApi();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Venta registrada en servidor"), backgroundColor: Colors.green[600]),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al crear venta: $e"), backgroundColor: Colors.red[600]),
        );
      }
    }();
  }

  List<Sale> _getFilteredSales() {
    if (_selectedFilter == 'todos') {
      if (_salesRows.isNotEmpty) {
        // No aplicamos filtro adicional del lado cliente
        return _salesRows.map((r) => Sale(
          crop: (r['tipo_cultivo'] ?? r['crop'] ?? '').toString(),
          quantity: (r['cantidad'] as num).toDouble(),
          unitPrice: (r['precio_unitario'] as num).toDouble(),
          date: DateTime.parse(r['fecha_venta'] ?? DateTime.now().toIso8601String()),
          buyer: (r['cliente_nombre'] ?? r['buyer'] ?? '').toString(),
          partner: (r['socio_nombre'] ?? r['partner'] ?? '').toString(),
        )).toList();
      }
      return FakeDatabase.sales;
    }
    
    final now = DateTime.now();
    switch (_selectedFilter) {
      case 'hoy':
        return FakeDatabase.sales.where((s) => 
          s.date.day == now.day && s.date.month == now.month && s.date.year == now.year).toList();
      case 'semana':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return FakeDatabase.sales.where((s) => s.date.isAfter(startOfWeek)).toList();
      case 'mes':
        return FakeDatabase.sales.where((s) => 
          s.date.month == now.month && s.date.year == now.year).toList();
      default:
        return FakeDatabase.sales;
    }
  }

  double _getTotalSales() {
    return _getFilteredSales().fold(0.0, (sum, s) => sum + s.total);
  }

  String _formatCLP(double value) {
    final clp = NumberFormat.simpleCurrency(locale: 'es_CL', name: 'CLP');
    return clp.format(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ventas - Transparencia Total"),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.add), text: "Registrar Venta"),
            Tab(icon: Icon(Icons.list), text: "Historial"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAddSaleTab(),
          _buildSalesHistoryTab(),
        ],
      ),
    );
  }

  Widget _buildAddSaleTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Formulario de venta
          Card(
            elevation: 4,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Registrar Nueva Venta",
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
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Cantidad",
                            prefixIcon: Icon(Icons.scale),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // Fila 2: Precio y Comprador
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Precio Unitario (CLP)",
                            prefixIcon: Icon(Icons.attach_money),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _buyerController,
                          decoration: InputDecoration(
                            labelText: "Comprador",
                            prefixIcon: Icon(Icons.person),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // Socio productor
                  TextField(
                    controller: _partnerController,
                    decoration: InputDecoration(
                      labelText: "Socio Productor",
                      prefixIcon: Icon(Icons.agriculture),
                    ),
                  ),
                  SizedBox(height: 16),
                  // IDs backend
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _clienteIdController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "cliente_id",
                            prefixIcon: Icon(Icons.badge),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _socioIdController,
                          decoration: InputDecoration(
                            labelText: "socio_id",
                            prefixIcon: Icon(Icons.account_box),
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
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // Botón registrar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addSale,
                      icon: Icon(Icons.add),
                      label: Text("Registrar Venta"),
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
        ],
      ),
    );
  }

  Widget _buildSalesHistoryTab() {
    final filteredSales = _getFilteredSales();
    
    return Column(
      children: [
        // Filtros y resumen
        Card(
          margin: EdgeInsets.all(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedFilter,
                        decoration: InputDecoration(
                          labelText: "Filtrar por período",
                          prefixIcon: Icon(Icons.filter_list),
                        ),
                        items: [
                          DropdownMenuItem(value: 'todos', child: Text('Todas las ventas')),
                          DropdownMenuItem(value: 'hoy', child: Text('Hoy')),
                          DropdownMenuItem(value: 'semana', child: Text('Esta semana')),
                          DropdownMenuItem(value: 'mes', child: Text('Este mes')),
                        ],
                        onChanged: (value) => setState(() => _selectedFilter = value!),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                
                // Resumen
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.green[700], size: 32),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Total de Ventas",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                            Text(
                              _formatCLP(_getTotalSales()),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                            Text(
                              "${filteredSales.length} transacciones",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Lista de ventas
        Expanded(
          child: filteredSales.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sell, size: 64, color: Colors.grey[400]),
                      SizedBox(height: 16),
                      Text(
                        "No hay ventas registradas",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredSales.length,
                  itemBuilder: (context, index) {
                    final sale = filteredSales[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green[100],
                          child: Icon(Icons.sell, color: Colors.green[700]),
                        ),
                        title: Text(
                          sale.crop.toUpperCase(),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Comprador: ${sale.buyer}"),
                            Text("Socio: ${sale.partner}"),
                            Text("Fecha: ${DateFormat('dd/MM/yyyy').format(sale.date)}"),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatCLP(sale.total),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "${sale.quantity} kg × ${_formatCLP(sale.unitPrice)}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}