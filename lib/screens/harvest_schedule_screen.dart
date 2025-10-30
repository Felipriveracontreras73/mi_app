import 'package:flutter/material.dart';
import '../models/harvest_schedule.dart';
import '../data/fake_data.dart';

class HarvestScheduleScreen extends StatefulWidget {
  @override
  State<HarvestScheduleScreen> createState() => _HarvestScheduleScreenState();
}

class _HarvestScheduleScreenState extends State<HarvestScheduleScreen> {
  final _nameController = TextEditingController();
  List<String> _selectedDays = [];
  HarvestSchedule? _currentSchedule;

  @override
  void initState() {
    super.initState();
    _loadCurrentSchedule();
  }

  void _loadCurrentSchedule() {
    // Cargar el horario actual (en una app real vendría de la base de datos)
    if (FakeDatabase.harvestSchedules.isNotEmpty) {
      _currentSchedule = FakeDatabase.harvestSchedules.first;
      _selectedDays = List.from(_currentSchedule!.harvestDays);
      _nameController.text = _currentSchedule!.name;
    } else {
      // Crear horario por defecto
      _selectedDays = ['lunes', 'miércoles', 'viernes'];
      _nameController.text = 'Horario Semanal Estándar';
    }
  }

  void _saveSchedule() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("El nombre del horario es obligatorio"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Debe seleccionar al menos un día de cosecha"),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    if (_selectedDays.length > 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Máximo 3 días de cosecha por semana"),
          backgroundColor: Colors.orange[600],
        ),
      );
      return;
    }

    final now = DateTime.now();
    final schedule = HarvestSchedule(
      id: _currentSchedule?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      harvestDays: _selectedDays,
      isActive: true,
      createdAt: _currentSchedule?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() {
      if (_currentSchedule == null) {
        FakeDatabase.harvestSchedules.add(schedule);
      } else {
        final index = FakeDatabase.harvestSchedules.indexWhere((s) => s.id == _currentSchedule!.id);
        if (index != -1) {
          FakeDatabase.harvestSchedules[index] = schedule;
        }
      }
      _currentSchedule = schedule;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Horario de cosecha guardado exitosamente"),
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _toggleDay(String day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        if (_selectedDays.length < 3) {
          _selectedDays.add(day);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Máximo 3 días de cosecha por semana"),
              backgroundColor: Colors.orange[600],
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Horario de Cosechas"),
        backgroundColor: Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Información del horario actual
            Card(
              elevation: 4,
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
                          "Configuración Semanal",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Selecciona hasta 3 días de la semana para las cosechas:",
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    SizedBox(height: 16),
                    
                    // Campo de nombre
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: "Nombre del horario",
                        prefixIcon: Icon(Icons.label),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Días de la semana
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: HarvestSchedule.weekDays.map((day) {
                        final isSelected = _selectedDays.contains(day);
                        final isDisabled = !isSelected && _selectedDays.length >= 3;
                        
                        return FilterChip(
                          label: Text(day.toUpperCase()),
                          selected: isSelected,
                          onSelected: isDisabled ? null : (_) => _toggleDay(day),
                          selectedColor: Colors.green[100],
                          checkmarkColor: Colors.green[700],
                          backgroundColor: Colors.grey[200],
                          disabledColor: Colors.grey[100],
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.green[700] : 
                                   isDisabled ? Colors.grey[400] : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          avatar: isSelected 
                              ? Icon(Icons.eco, size: 16, color: Colors.green[700])
                              : Icon(Icons.cancel, size: 16, color: Colors.grey[400]),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 16),
                    
                    // Botón guardar
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveSchedule,
                        icon: Icon(Icons.save),
                        label: Text("Guardar Horario"),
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
            
            // Vista de la semana actual
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, color: Color(0xFF2E7D32)),
                        SizedBox(width: 8),
                        Text(
                          "Vista de la Semana Actual",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    
                    // Calendario semanal
                    Container(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 7,
                        itemBuilder: (context, index) {
                          final now = DateTime.now();
                          final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
                          final day = startOfWeek.add(Duration(days: index));
                          final dayName = Harvest.getDayOfWeek(day);
                          final isHarvestDay = _selectedDays.contains(dayName);
                          final isToday = day.day == now.day && day.month == now.month;
                          
                          return Container(
                            width: 80,
                            margin: EdgeInsets.only(right: 8),
                            child: Card(
                              color: isToday ? Color(0xFF2E7D32) : 
                                     isHarvestDay ? Colors.green[50] : Colors.grey[50],
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dayName.substring(0, 3).toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isToday ? Colors.white : 
                                             isHarvestDay ? Colors.green[700] : Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    day.day.toString(),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isToday ? Colors.white : 
                                             isHarvestDay ? Colors.green[700] : Colors.grey[600],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Icon(
                                    isHarvestDay ? Icons.eco : Icons.cancel,
                                    color: isToday ? Colors.white : 
                                           isHarvestDay ? Colors.green[700] : Colors.grey[400],
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    // Resumen
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Resumen:",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Días de cosecha: ${_selectedDays.length}/3",
                            style: TextStyle(color: Colors.blue[700]),
                          ),
                          if (_selectedDays.isNotEmpty)
                            Text(
                              "Días seleccionados: ${_selectedDays.join(', ')}",
                              style: TextStyle(color: Colors.blue[700]),
                            ),
                        ],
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
