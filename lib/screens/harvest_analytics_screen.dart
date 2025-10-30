import 'package:flutter/material.dart';
import '../models/harvest.dart';
import '../data/fake_data.dart';

class HarvestAnalyticsScreen extends StatefulWidget {
  @override
  State<HarvestAnalyticsScreen> createState() => _HarvestAnalyticsScreenState();
}

class _HarvestAnalyticsScreenState extends State<HarvestAnalyticsScreen> {
  String _selectedPeriod = 'mes';
  String _selectedCrop = 'todos';
  List<String> _availableCrops = ['todos'];

  @override
  void initState() {
    super.initState();
    _loadAvailableCrops();
  }

  void _loadAvailableCrops() {
    final crops = <String>{'todos'};
    FakeDatabase.harvests.forEach((harvest) {
      crops.add(harvest.crop);
    });
    _availableCrops = crops.toList();
  }

  List<Harvest> _getFilteredHarvests() {
    var filtered = FakeDatabase.harvests;
    
    // Filtrar por período
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'semana':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        filtered = filtered.where((h) => h.date.isAfter(startOfWeek)).toList();
        break;
      case 'mes':
        filtered = filtered.where((h) => 
          h.date.month == now.month && h.date.year == now.year).toList();
        break;
      case 'año':
        filtered = filtered.where((h) => h.date.year == now.year).toList();
        break;
      case 'todo':
        // No filtrar por fecha
        break;
    }
    
    // Filtrar por cultivo
    if (_selectedCrop != 'todos') {
      filtered = filtered.where((h) => h.crop == _selectedCrop).toList();
    }
    
    return filtered;
  }

  Map<String, dynamic> _calculateAnalytics(List<Harvest> harvests) {
    if (harvests.isEmpty) {
      return {
        'totalQuantity': 0.0,
        'averageQuantity': 0.0,
        'qualityDistribution': <String, int>{},
        'categoryDistribution': <String, int>{},
        'topCrops': <Map<String, dynamic>>[],
        'productivityTrend': <Map<String, dynamic>>[],
        'partnerPerformance': <Map<String, dynamic>>[],
      };
    }

    // Cantidad total y promedio
    final totalQuantity = harvests.fold(0.0, (sum, h) => sum + h.quantity);
    final averageQuantity = totalQuantity / harvests.length;

    // Distribución por calidad
    final qualityDistribution = <String, int>{};
    harvests.forEach((h) {
      qualityDistribution[h.quality] = (qualityDistribution[h.quality] ?? 0) + 1;
    });

    // Distribución por categoría
    final categoryDistribution = <String, int>{};
    harvests.forEach((h) {
      categoryDistribution[h.category] = (categoryDistribution[h.category] ?? 0) + 1;
    });

    // Top cultivos
    final cropQuantities = <String, double>{};
    harvests.forEach((h) {
      cropQuantities[h.crop] = (cropQuantities[h.crop] ?? 0) + h.quantity;
    });
    
    final topCrops = cropQuantities.entries
        .map((e) => {'crop': e.key, 'quantity': e.value})
        .toList()
      ..sort((a, b) => (b['quantity'] as double).compareTo(a['quantity'] as double));

    // Tendencia de productividad (últimas 4 semanas)
    final productivityTrend = <Map<String, dynamic>>[];
    final now = DateTime.now();
    for (int i = 3; i >= 0; i--) {
      final weekStart = now.subtract(Duration(days: (now.weekday - 1) + (i * 7)));
      final weekEnd = weekStart.add(Duration(days: 6));
      
      final weekHarvests = harvests.where((h) => 
        h.date.isAfter(weekStart.subtract(Duration(days: 1))) && 
        h.date.isBefore(weekEnd.add(Duration(days: 1)))).toList();
      
      final weekQuantity = weekHarvests.fold(0.0, (sum, h) => sum + h.quantity);
      
      productivityTrend.add({
        'week': 'Semana ${4 - i}',
        'quantity': weekQuantity,
        'date': weekStart,
      });
    }

    // Rendimiento por socio
    final partnerQuantities = <String, double>{};
    harvests.forEach((h) {
      partnerQuantities[h.partner] = (partnerQuantities[h.partner] ?? 0) + h.quantity;
    });
    
    final partnerPerformance = partnerQuantities.entries
        .map((e) => {'partner': e.key, 'quantity': e.value})
        .toList()
      ..sort((a, b) => (b['quantity'] as double).compareTo(a['quantity'] as double));

    return {
      'totalQuantity': totalQuantity,
      'averageQuantity': averageQuantity,
      'qualityDistribution': qualityDistribution,
      'categoryDistribution': categoryDistribution,
      'topCrops': topCrops,
      'productivityTrend': productivityTrend,
      'partnerPerformance': partnerPerformance,
    };
  }

  @override
  Widget build(BuildContext context) {
    final filteredHarvests = _getFilteredHarvests();
    final analytics = _calculateAnalytics(filteredHarvests);

    return Scaffold(
      appBar: AppBar(
        title: Text("Análisis de Cosechas"),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filtros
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
                          value: _selectedPeriod,
                          decoration: InputDecoration(
                            labelText: "Período",
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          items: [
                            DropdownMenuItem(value: 'semana', child: Text('Esta Semana')),
                            DropdownMenuItem(value: 'mes', child: Text('Este Mes')),
                            DropdownMenuItem(value: 'año', child: Text('Este Año')),
                            DropdownMenuItem(value: 'todo', child: Text('Todo el Historial')),
                          ],
                          onChanged: (value) => setState(() => _selectedPeriod = value!),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCrop,
                          decoration: InputDecoration(
                            labelText: "Cultivo",
                            prefixIcon: Icon(Icons.eco),
                          ),
                          items: _availableCrops.map((crop) => 
                            DropdownMenuItem(value: crop, child: Text(crop.toUpperCase()))
                          ).toList(),
                          onChanged: (value) => setState(() => _selectedCrop = value!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Contenido
          Expanded(
            child: filteredHarvests.isEmpty
                ? _buildEmptyState()
                : SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummaryCards(analytics),
                        SizedBox(height: 16),
                        _buildQualityDistribution(analytics['qualityDistribution']),
                        SizedBox(height: 16),
                        _buildTopCrops(analytics['topCrops']),
                        SizedBox(height: 16),
                        _buildProductivityTrend(analytics['productivityTrend']),
                        SizedBox(height: 16),
                        _buildPartnerPerformance(analytics['partnerPerformance']),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            "No hay datos de cosechas",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Registra algunas cosechas para ver el análisis",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> analytics) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            "Total Producido",
            "${analytics['totalQuantity'].toStringAsFixed(1)} kg",
            Icons.scale,
            Colors.blue,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _buildSummaryCard(
            "Promedio por Cosecha",
            "${analytics['averageQuantity'].toStringAsFixed(1)} kg",
            Icons.trending_up,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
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

  Widget _buildQualityDistribution(Map<String, int> distribution) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Distribución por Calidad",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...distribution.entries.map((entry) {
              final quality = entry.key;
              final count = entry.value;
              final total = distribution.values.fold(0, (sum, val) => sum + val);
              final percentage = (count / total * 100);
              
              Color color;
              IconData icon;
              switch (quality) {
                case 'excelente':
                  color = Colors.green;
                  icon = Icons.star;
                  break;
                case 'buena':
                  color = Colors.blue;
                  icon = Icons.thumb_up;
                  break;
                case 'regular':
                  color = Colors.orange;
                  icon = Icons.help_outline;
                  break;
                case 'mala':
                  color = Colors.red;
                  icon = Icons.thumb_down;
                  break;
                default:
                  color = Colors.grey;
                  icon = Icons.help;
              }
              
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(icon, color: color, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        quality.toUpperCase(),
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      "$count cosechas",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    SizedBox(width: 8),
                    Text(
                      "${percentage.toStringAsFixed(1)}%",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCrops(List<Map<String, dynamic>> topCrops) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Top Cultivos",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...topCrops.take(5).map((crop) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.eco, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        crop['crop'].toString().toUpperCase(),
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      "${crop['quantity'].toStringAsFixed(1)} kg",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildProductivityTrend(List<Map<String, dynamic>> trend) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tendencia de Productividad",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...trend.map((week) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.timeline, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        week['week'].toString(),
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      "${week['quantity'].toStringAsFixed(1)} kg",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerPerformance(List<Map<String, dynamic>> partners) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Rendimiento por Socio",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...partners.take(5).map((partner) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.person, color: Colors.purple, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        partner['partner'].toString(),
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      "${partner['quantity'].toStringAsFixed(1)} kg",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple[700],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
