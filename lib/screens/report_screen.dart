import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/fake_data.dart';

class ReportScreen extends StatefulWidget {
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatCLP(double value) {
    final clp = NumberFormat.simpleCurrency(locale: 'es_CL', name: 'CLP');
    return clp.format(value);
  }

  double _weeklySales() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return FakeDatabase.sales
        .where((s) => s.date.isAfter(startOfWeek))
        .fold(0.0, (sum, s) => sum + s.total);
  }

  double _monthlySales() {
    final now = DateTime.now();
    return FakeDatabase.sales
        .where((s) => s.date.month == now.month && s.date.year == now.year)
        .fold(0.0, (sum, s) => sum + s.total);
  }

  double _yearlySales() {
    final now = DateTime.now();
    return FakeDatabase.sales
        .where((s) => s.date.year == now.year)
        .fold(0.0, (sum, s) => sum + s.total);
  }

  // Calcular pérdidas estimadas
  double _calculateLosses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    // Obtener cosechas del mes
    final monthlyHarvests = FakeDatabase.harvests
        .where((h) => h.date.isAfter(startOfMonth.subtract(Duration(days: 1))))
        .toList();
    
    // Obtener ventas del mes
    final monthlySales = FakeDatabase.sales
        .where((s) => s.date.isAfter(startOfMonth.subtract(Duration(days: 1))))
        .toList();
    
    // Calcular cantidad total cosechada
    final totalHarvested = monthlyHarvests.fold(0.0, (sum, h) => sum + h.quantity);
    
    // Calcular cantidad total vendida
    final totalSold = monthlySales.fold(0.0, (sum, s) => sum + s.quantity);
    
    // Calcular pérdidas (diferencia entre cosechado y vendido)
    final losses = totalHarvested - totalSold;
    
    return losses > 0 ? losses : 0;
  }

  // Calcular eficiencia de ventas
  double _calculateSalesEfficiency() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    final monthlyHarvests = FakeDatabase.harvests
        .where((h) => h.date.isAfter(startOfMonth.subtract(Duration(days: 1))))
        .toList();
    
    final monthlySales = FakeDatabase.sales
        .where((s) => s.date.isAfter(startOfMonth.subtract(Duration(days: 1))))
        .toList();
    
    final totalHarvested = monthlyHarvests.fold(0.0, (sum, h) => sum + h.quantity);
    final totalSold = monthlySales.fold(0.0, (sum, s) => sum + s.quantity);
    
    if (totalHarvested == 0) return 0;
    
    return (totalSold / totalHarvested) * 100;
  }

  // Obtener productos con mayor pérdida
  List<Map<String, dynamic>> _getTopLosses() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    final monthlyHarvests = FakeDatabase.harvests
        .where((h) => h.date.isAfter(startOfMonth.subtract(Duration(days: 1))))
        .toList();
    
    final monthlySales = FakeDatabase.sales
        .where((s) => s.date.isAfter(startOfMonth.subtract(Duration(days: 1))))
        .toList();
    
    final cropHarvests = <String, double>{};
    final cropSales = <String, double>{};
    
    monthlyHarvests.forEach((h) {
      cropHarvests[h.crop] = (cropHarvests[h.crop] ?? 0) + h.quantity;
    });
    
    monthlySales.forEach((s) {
      cropSales[s.crop] = (cropSales[s.crop] ?? 0) + s.quantity;
    });
    
    final losses = <Map<String, dynamic>>[];
    
    cropHarvests.forEach((crop, harvested) {
      final sold = cropSales[crop] ?? 0;
      final loss = harvested - sold;
      if (loss > 0) {
        losses.add({
          'crop': crop,
          'harvested': harvested,
          'sold': sold,
          'loss': loss,
          'lossPercentage': (loss / harvested) * 100,
        });
      }
    });
    
    losses.sort((a, b) => (b['loss'] as double).compareTo(a['loss'] as double));
    return losses;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Reportes y Análisis"),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.sell), text: "Ventas"),
            Tab(icon: Icon(Icons.warning), text: "Pérdidas"),
            Tab(icon: Icon(Icons.analytics), text: "Análisis"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSalesTab(),
          _buildLossesTab(),
          _buildAnalyticsTab(),
        ],
      ),
    );
  }

  Widget _buildSalesTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Resumen de ventas
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Resumen de Ventas",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSalesCard(
                          "Esta Semana",
                          _formatCLP(_weeklySales()),
                          Icons.calendar_today,
                          Colors.blue,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: _buildSalesCard(
                          "Este Mes",
                          _formatCLP(_monthlySales()),
                          Icons.calendar_month,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  _buildSalesCard(
                    "Este Año",
                    _formatCLP(_yearlySales()),
                          Icons.calendar_today,
                    Colors.orange,
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Eficiencia de ventas
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Eficiencia de Ventas",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.green, size: 32),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Eficiencia del Mes",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                            ),
                            Text(
                              "${_calculateSalesEfficiency().toStringAsFixed(1)}%",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _calculateSalesEfficiency() > 80 ? Colors.green : 
                                       _calculateSalesEfficiency() > 60 ? Colors.orange : Colors.red,
                              ),
                            ),
                            Text(
                              "de la producción vendida",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLossesTab() {
    final losses = _getTopLosses();
    final totalLosses = _calculateLosses();
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Resumen de pérdidas
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Control de Pérdidas",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 32),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Pérdidas Totales del Mes",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                            ),
                            Text(
                              "${totalLosses.toStringAsFixed(1)} kg",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: totalLosses > 100 ? Colors.red : 
                                       totalLosses > 50 ? Colors.orange : Colors.green,
                              ),
                            ),
                            Text(
                              "productos no vendidos",
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Top pérdidas por cultivo
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Pérdidas por Cultivo",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  if (losses.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.check_circle, size: 64, color: Colors.green),
                          SizedBox(height: 16),
                          Text(
                            "¡Excelente! No hay pérdidas registradas",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.green[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...losses.take(5).map((loss) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(Icons.eco, color: Colors.red, size: 20),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loss['crop'].toString().toUpperCase(),
                                    style: TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    "Cosechado: ${loss['harvested'].toStringAsFixed(1)} kg | Vendido: ${loss['sold'].toStringAsFixed(1)} kg",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "${loss['loss'].toStringAsFixed(1)} kg",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red[700],
                                  ),
                                ),
                                Text(
                                  "${loss['lossPercentage'].toStringAsFixed(1)}%",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red[600],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Análisis de tendencias
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Análisis de Tendencias",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildAnalyticsItem(
                    "Ventas Semanales",
                    _formatCLP(_weeklySales()),
                    Icons.trending_up,
                    Colors.blue,
                  ),
                  _buildAnalyticsItem(
                    "Ventas Mensuales",
                    _formatCLP(_monthlySales()),
                    Icons.trending_up,
                    Colors.green,
                  ),
                  _buildAnalyticsItem(
                    "Ventas Anuales",
                    _formatCLP(_yearlySales()),
                    Icons.trending_up,
                    Colors.orange,
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Recomendaciones
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Recomendaciones",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildRecommendationItem(
                    Icons.lightbulb,
                    "Optimizar Inventario",
                    "Revisar productos con mayor pérdida y ajustar producción",
                    Colors.blue,
                  ),
                  _buildRecommendationItem(
                    Icons.schedule,
                    "Mejorar Planificación",
                    "Alinear cosechas con demanda del mercado",
                    Colors.green,
                  ),
                  _buildRecommendationItem(
                    Icons.analytics,
                    "Análisis Continuo",
                    "Monitorear métricas semanalmente para mejoras",
                    Colors.orange,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsItem(String title, String value, IconData icon, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(IconData icon, String title, String description, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}