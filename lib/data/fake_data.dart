import '../models/harvest.dart';
import '../models/sale.dart';
import '../models/inventory_item.dart';
import '../models/harvest_schedule.dart' as schedule;

class FakeDatabase {
  static List<Harvest> harvests = [];
  static List<Sale> sales = [];
  static List<InventoryItem> inventory = [
    InventoryItem(name: "Fertilizante A", quantity: 10, unit: "kg", category: "fertilizante"),
    InventoryItem(name: "Pesticida X", quantity: 5, unit: "lt", category: "pesticida"),
  ];
  static List<schedule.HarvestSchedule> harvestSchedules = [
    schedule.HarvestSchedule(
      id: "default_schedule",
      name: "Horario Semanal Estándar",
      harvestDays: ["lunes", "miércoles", "viernes"],
      isActive: true,
      createdAt: DateTime.now().subtract(Duration(days: 30)),
    ),
  ];
}