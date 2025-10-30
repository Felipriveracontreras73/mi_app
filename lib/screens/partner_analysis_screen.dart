import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/fake_data.dart';
import '../models/harvest.dart';
import '../models/sale.dart';

class PartnerAnalysisScreen extends StatefulWidget {
  @override
  State<PartnerAnalysisScreen> createState() => _PartnerAnalysisScreenState();
}

class _PartnerAnalysisScreenState extends State<PartnerAnalysisScreen> {
  String _selectedPeriod = 'mes';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Análisis de Socios"),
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
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedPeriod,
                      decoration: InputDecoration(
                        labelText: "Período de Análisis",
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
                ],
              ),
            ),
          ),
          
          // Contenido
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildPartnerSummary(),
                  SizedBox(height: 16),
                  _buildPartnerRanking(),
                  SizedBox(height: 16),
                  _buildProductionAnalysis(),
                  SizedBox(height: 16),
                  _buildSalesAnalysis(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getPartnerData() {
    final now = DateTime.now();
    List<Harvest> filteredHarvests;
    List<Sale> filteredSales;

    // Filtrar por período
    switch (_selectedPeriod) {
      case 'semana':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        filteredHarvests = FakeDatabase.harvests.where((h) => h.date.isAfter(startOfWeek)).toList();
        filteredSales = FakeDatabase.sales.where((s) => s.date.isAfter(startOfWeek)).toList();
        break;
      case 'mes':
        filteredHarvests = FakeDatabase.harvests.where((h) => 
          h.date.month == now.month && h.date.year == now.year).toList();
        filteredSales = FakeDatabase.sales.where((s) => 
          s.date.month == now.month && s.date.year == now.year).toList();
        break;
      case 'año':
        filteredHarvests = FakeDatabase.harvests.where((h) => h.date.year == now.year).toList();
        filteredSales = FakeDatabase.sales.where((s) => s.date.year == now.year).toList();
        break;
      default:
        filteredHarvests = FakeDatabase.harvests;
        filteredSales = FakeDatabase.sales;
    }

    // Obtener todos los socios únicos
    final partners = <String>{};
    filteredHarvests.forEach((h) => partners.add(h.partner));
    filteredSales.forEach((s) => partners.add(s.partner));

    // Calcular métricas por socio
    final partnerData = <Map<String, dynamic>>[];
    
    for (final partner in partners) {
      final partnerHarvests = filteredHarvests.where((h) => h.partner == partner).toList();
      final partnerSales = filteredSales.where((s) => s.partner == partner).toList();
      
      final totalProduction = partnerHarvests.fold(0.0, (sum, h) => sum + h.quantity);
      final totalSales = partnerSales.fold(0.0, (sum, s) => sum + s.total);
      final salesQuantity = partnerSales.fold(0.0, (sum, s) => sum + s.quantity);
      
      // Calcular eficiencia de ventas
      final salesEfficiency = totalProduction > 0 ? (salesQuantity / totalProduction) * 100 : 0;
      
      // Calcular calidad promedio
      final qualityScores = <String, int>{
        'excelente': 4,
        'buena': 3,
        'regular': 2,
        'mala': 1,
      };
      
      double qualitySum = 0;
      int qualityCount = 0;
      partnerHarvests.forEach((h) {
        if (qualityScores.containsKey(h.quality)) {
          qualitySum += qualityScores[h.quality]!;
          qualityCount++;
        }
      });
      
      final averageQuality = qualityCount > 0 ? qualitySum / qualityCount : 0;
      
      partnerData.add({
        'partner': partner,
        'totalProduction': totalProduction,
        'totalSales': totalSales,
        'salesQuantity': salesQuantity,
        'salesEfficiency': salesEfficiency,
        'averageQuality': averageQuality,
        'harvestCount': partnerHarvests.length,
        'salesCount': partnerSales.length,
      });
    }

    // Ordenar por producción total
    partnerData.sort((a, b) => (b['totalProduction'] as double).compareTo(a['totalProduction'] as double));
    
    return partnerData;
  }

  Widget _buildPartnerSummary() {
    final partnerData = _getPartnerData();
    final totalProduction = partnerData.fold(0.0, (sum, p) => sum + (p['totalProduction'] as double));
    final totalSales = partnerData.fold(0.0, (sum, p) => sum + (p['totalSales'] as double));
    final averageEfficiency = partnerData.isNotEmpty 
        ? partnerData.fold(0.0, (sum, p) => sum + (p['salesEfficiency'] as double)) / partnerData.length
        : 0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Resumen General",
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
                  child: _buildSummaryCard(
                    "Total Producción",
                    "${totalProduction.toStringAsFixed(1)} kg",
                    Icons.agriculture,
                    Colors.green,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    "Total Ventas",
                    _formatCLP(totalSales),
                    Icons.sell,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    "Socios Activos",
                    "${partnerData.length}",
                    Icons.people,
                    Colors.purple,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryCard(
                    "Eficiencia Promedio",
                    "${averageEfficiency.toStringAsFixed(1)}%",
                    Icons.trending_up,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerRanking() {
    final partnerData = _getPartnerData();
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Ranking de Socios por Producción",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...partnerData.take(10).toList().asMap().entries.map((entry) {
              final index = entry.key;
              final partner = entry.value;
              final rank = index + 1;
              
              Color rankColor;
              IconData rankIcon;
              if (rank == 1) {
                rankColor = Colors.amber;
                rankIcon = Icons.emoji_events;
              } else if (rank == 2) {
                rankColor = Colors.grey[600]!;
                rankIcon = Icons.workspace_premium;
              } else if (rank == 3) {
                rankColor = Colors.orange[700]!;
                rankIcon = Icons.workspace_premium;
              } else {
                rankColor = Colors.grey[400]!;
                rankIcon = Icons.person;
              }
              
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: rankColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(rankIcon, color: rankColor, size: 16),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner['partner'].toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "${partner['harvestCount']} cosechas",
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
                          "${partner['totalProduction'].toStringAsFixed(1)} kg",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                        Text(
                          "${partner['salesEfficiency'].toStringAsFixed(1)}% eficiencia",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[600],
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
    );
  }

  Widget _buildProductionAnalysis() {
    final partnerData = _getPartnerData();
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Análisis de Producción",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...partnerData.take(5).map((partner) {
              final production = partner['totalProduction'] as double;
              final quality = partner['averageQuality'] as double;
              final maxProduction = partnerData.isNotEmpty 
                  ? partnerData.first['totalProduction'] as double
                  : 1;
              final percentage = (production / maxProduction) * 100;
              
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            partner['partner'].toString(),
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Text(
                          "${production.toStringAsFixed(1)} kg",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Calidad: ${_getQualityText(quality)}",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          "${percentage.toStringAsFixed(1)}% del máximo",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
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
    );
  }

  Widget _buildSalesAnalysis() {
    final partnerData = _getPartnerData();
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Análisis de Ventas",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            SizedBox(height: 16),
            ...partnerData.take(5).map((partner) {
              final sales = partner['totalSales'] as double;
              final efficiency = partner['salesEfficiency'] as double;
              final salesCount = partner['salesCount'] as int;
              
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.sell, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner['partner'].toString(),
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            "$salesCount ventas",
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
                          _formatCLP(sales),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getEfficiencyColor(efficiency).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${efficiency.toStringAsFixed(1)}%",
                            style: TextStyle(
                              fontSize: 12,
                              color: _getEfficiencyColor(efficiency),
                              fontWeight: FontWeight.bold,
                            ),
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
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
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

  String _formatCLP(double value) {
    final clp = NumberFormat.simpleCurrency(locale: 'es_CL', name: 'CLP');
    return clp.format(value);
  }

  String _getQualityText(double quality) {
    if (quality >= 3.5) return "Excelente";
    if (quality >= 2.5) return "Buena";
    if (quality >= 1.5) return "Regular";
    return "Mala";
  }

  Color _getEfficiencyColor(double efficiency) {
    if (efficiency >= 80) return Colors.green;
    if (efficiency >= 60) return Colors.orange;
    return Colors.red;
  }
}
