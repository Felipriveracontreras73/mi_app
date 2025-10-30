import 'package:flutter/material.dart';

class HarvestSchedule {
  final String id;
  final String name;
  final List<String> harvestDays; // Lista de días de la semana
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  HarvestSchedule({
    required this.id,
    required this.name,
    required this.harvestDays,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  // Días de la semana disponibles
  static const List<String> weekDays = [
    'lunes',
    'martes', 
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo'
  ];

  // Verificar si un día específico es día de cosecha
  bool isHarvestDay(String dayOfWeek) {
    return harvestDays.contains(dayOfWeek.toLowerCase());
  }

  // Obtener el siguiente día de cosecha
  String? getNextHarvestDay() {
    final now = DateTime.now();
    
    // Buscar el próximo día de cosecha en la semana actual
    for (int i = 0; i < 7; i++) {
      final checkDate = now.add(Duration(days: i));
      final dayName = Harvest.getDayOfWeek(checkDate);
      
      if (harvestDays.contains(dayName)) {
        return dayName;
      }
    }
    
    return null; // No hay más días de cosecha esta semana
  }

  // Obtener días de cosecha de la semana actual
  List<String> getCurrentWeekHarvestDays() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final currentWeekDays = <String>[];
    
    for (int i = 0; i < 7; i++) {
      final day = startOfWeek.add(Duration(days: i));
      final dayName = Harvest.getDayOfWeek(day);
      
      if (harvestDays.contains(dayName)) {
        currentWeekDays.add(dayName);
      }
    }
    
    return currentWeekDays;
  }

  // Obtener el color del día
  Color getDayColor(String dayOfWeek) {
    if (harvestDays.contains(dayOfWeek)) {
      return Colors.green;
    }
    return Colors.grey;
  }

  // Obtener el ícono del día
  IconData getDayIcon(String dayOfWeek) {
    if (harvestDays.contains(dayOfWeek)) {
      return Icons.eco;
    }
    return Icons.cancel;
  }

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'harvestDays': harvestDays,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Crear desde Map
  factory HarvestSchedule.fromMap(Map<String, dynamic> map) {
    return HarvestSchedule(
      id: map['id'],
      name: map['name'],
      harvestDays: List<String>.from(map['harvestDays']),
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }
}

// Clase auxiliar para métodos estáticos
class Harvest {
  static String getDayOfWeek(DateTime date) {
    const days = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
    return days[date.weekday - 1];
  }
}
