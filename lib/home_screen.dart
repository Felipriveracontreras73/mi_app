import 'package:flutter/material.dart';
import 'screens/harvest_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/report_screen.dart';
import 'screens/harvest_schedule_screen.dart';
import 'screens/harvest_analytics_screen.dart';
import 'screens/partner_analysis_screen.dart';
import 'models/user_role.dart';
import 'data/fake_data.dart';

class HomeScreen extends StatefulWidget {
  final User currentUser;

  const HomeScreen({Key? key, required this.currentUser}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("FLORICOOP - ${widget.currentUser.roleDisplayName}"),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              // TODO: Implementar notificaciones
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text(widget.currentUser.name),
                  subtitle: Text(widget.currentUser.roleDisplayName),
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar Sesión'),
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _buildBody(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: Color(0xFF2E7D32),
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  widget.currentUser.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.currentUser.roleDisplayName,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => setState(() => _selectedIndex = 0),
          ),
          if (widget.currentUser.isAdministrador || widget.currentUser.isPresidente)
            _buildDrawerItem(
              icon: Icons.agriculture,
              title: 'Cosechas',
              onTap: () => _navigateToScreen(HarvestScreen()),
            ),
          if (widget.currentUser.isAdministrador || widget.currentUser.isPresidente)
            _buildDrawerItem(
              icon: Icons.schedule,
              title: 'Horario de Cosechas',
              onTap: () => _navigateToScreen(HarvestScheduleScreen()),
            ),
          if (widget.currentUser.isAdministrador || widget.currentUser.isPresidente)
            _buildDrawerItem(
              icon: Icons.analytics,
              title: 'Análisis de Cosechas',
              onTap: () => _navigateToScreen(HarvestAnalyticsScreen()),
            ),
          _buildDrawerItem(
            icon: Icons.sell,
            title: 'Ventas',
            onTap: () => _navigateToScreen(SalesScreen()),
          ),
          if (widget.currentUser.isAdministrador || widget.currentUser.isPresidente)
            _buildDrawerItem(
              icon: Icons.warehouse,
              title: 'Inventario',
              onTap: () => _navigateToScreen(InventoryScreen()),
            ),
          _buildDrawerItem(
            icon: Icons.bar_chart,
            title: 'Reportes',
            onTap: () => _navigateToScreen(ReportScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.people_alt,
            title: 'Análisis de Socios',
            onTap: () => _navigateToScreen(PartnerAnalysisScreen()),
          ),
          if (widget.currentUser.isAdministrador)
            _buildDrawerItem(
              icon: Icons.people,
              title: 'Usuarios',
              onTap: () {
                // TODO: Implementar gestión de usuarios
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gestión de usuarios próximamente')),
                );
              },
            ),
          if (widget.currentUser.isAdministrador)
            _buildDrawerItem(
              icon: Icons.assessment,
              title: 'Auditorías',
              onTap: () {
                // TODO: Implementar auditorías
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Auditorías próximamente')),
                );
              },
            ),
          Divider(),
          _buildDrawerItem(
            icon: Icons.settings,
            title: 'Configuración',
            onTap: () {
              // TODO: Implementar configuración
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Configuración próximamente')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }

  void _navigateToScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget _buildBody() {
    if (_selectedIndex == 0) {
      return _buildDashboard();
    }
    return Center(child: Text('Sección en desarrollo'));
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen General',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
            ),
          ),
          SizedBox(height: 16),
          
          // Widgets de resumen
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Stock Actual',
                  '${FakeDatabase.inventory.length}',
                  'productos',
                  Icons.warehouse,
                  Colors.blue,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  'Cosechas',
                  '${FakeDatabase.harvests.length}',
                  'registros',
                  Icons.agriculture,
                  Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Ventas del Mes',
                  '\$${_getMonthlySales().toStringAsFixed(0)}',
                  'ingresos',
                  Icons.sell,
                  Colors.orange,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  'Socios Activos',
                  '${_getActivePartners()}',
                  'productores',
                  Icons.people,
                  Colors.purple,
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Recordatorios
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.schedule, color: Color(0xFF2E7D32)),
                      SizedBox(width: 8),
                      Text(
                        'Recordatorios',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _buildReminderItem(
                    'Próxima cosecha programada',
                    'Mañana - 8:00 AM',
                    Icons.agriculture,
                  ),
                  _buildReminderItem(
                    'Auditoría de inventario',
                    'Esta semana',
                    Icons.assessment,
                  ),
                  _buildReminderItem(
                    'Reunión de socios',
                    'Próximo viernes',
                    Icons.people,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderItem(String title, String time, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14),
                ),
                Text(
                  time,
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

  double _getMonthlySales() {
    final now = DateTime.now();
    return FakeDatabase.sales
        .where((s) => s.date.month == now.month && s.date.year == now.year)
        .fold(0.0, (sum, s) => sum + s.total);
  }

  int _getActivePartners() {
    final partners = <String>{};
    FakeDatabase.harvests.forEach((h) => partners.add(h.partner));
    FakeDatabase.sales.forEach((s) => partners.add(s.partner));
    return partners.length;
  }
}
