 import 'package:flutter/material.dart';

class Harvest {
  final String crop;
  final String category; // primera, segunda, tercera
  final String quality; // excelente, buena, regular, mala
  final double quantity;
  final String unit; // kg, lt, etc.
  final DateTime date;
  final String dayOfWeek; // lunes, martes, miércoles, jueves, viernes, sábado, domingo
  final String partner;
  final String? observations;

  Harvest({
    required this.crop,
    required this.category,
    required this.quality,
    required this.quantity,
    required this.unit,
    required this.date,
    required this.dayOfWeek,
    required this.partner,
    this.observations,
  });

  // Método para obtener el día de la semana en español
  static String getDayOfWeek(DateTime date) {
    const days = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
    return days[date.weekday - 1];
  }

  // Método para obtener el color de la calidad
  Color getQualityColor() {
    switch (quality) {
      case 'excelente':
        return Colors.green;
      case 'buena':
        return Colors.blue;
      case 'regular':
        return Colors.orange;
      case 'mala':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Método para obtener el ícono de la calidad
  IconData getQualityIcon() {
    switch (quality) {
      case 'excelente':
        return Icons.star;
      case 'buena':
        return Icons.thumb_up;
      case 'regular':
        return Icons.help_outline;
      case 'mala':
        return Icons.thumb_down;
      default:
        return Icons.help;
    }
  }
}
