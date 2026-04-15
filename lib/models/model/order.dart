import 'food.dart';

class Order {
  final String id;
  final List<Food> items;
  final double totalAmount;
  final DateTime dateTime;
  final String status; // 'Diproses', 'Dimasak', 'Dikirim', 'Selesai'

  Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.dateTime,
    required this.status,
  });
}
