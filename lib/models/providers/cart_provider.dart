import 'package:flutter/material.dart';
import '../model/food.dart';
import '../model/order.dart';

class CartItem {
  final Food food;
  int quantity;

  CartItem({required this.food, this.quantity = 1});
}

class CartProvider with ChangeNotifier {
  // --- STATE KERANJANG ---
  Map<String, CartItem> _items = {};

  // --- STATE PEMBAYARAN & DETAIL ---
  String _selectedPaymentMethod = 'Tunai';
  String _deliveryAddress = "";
  String _notes = "";

  // --- STATE RIWAYAT PESANAN ---
  List<Order> _orders = [];

  // --- GETTERS ---
  Map<String, CartItem> get items => {..._items};
  int get itemCount => _items.length;
  String get selectedPaymentMethod => _selectedPaymentMethod;
  String get deliveryAddress => _deliveryAddress;
  String get notes => _notes;
  List<Order> get orders => [..._orders];

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.food.price * cartItem.quantity;
    });
    return total;
  }

  // --- LOGIKA KERANJANG ---
  void addItem(Food food) {
    if (_items.containsKey(food.id)) {
      _items.update(
        food.id,
        (existing) =>
            CartItem(food: existing.food, quantity: existing.quantity + 1),
      );
    } else {
      _items.putIfAbsent(food.id, () => CartItem(food: food));
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items = {};
    notifyListeners();
  }

  // --- LOGIKA FORM (ALAMAT, CATATAN, PEMBAYARAN) ---
  void setAddress(String addr) {
    _deliveryAddress = addr;
    notifyListeners();
  }

  void setNotes(String note) {
    _notes = note;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  // --- LOGIKA PESANAN (RIWAYAT & STATUS) ---
  void addOrder() {
    if (_items.isEmpty) return;

    // Menambahkan pesanan baru ke daftar riwayat
    _orders.insert(
      0,
      Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: _items.values.map((item) => item.food).toList(),
        totalAmount: totalAmount,
        dateTime: DateTime.now(),
        status: 'Menunggu Konfirmasi', // Status awal saat checkout
      ),
    );

    // Reset keranjang dan detail pengiriman setelah checkout
    _items = {};
    _deliveryAddress = "";
    _notes = "";
    notifyListeners();
  }

  // Fungsi yang dipanggil oleh Dashboard Admin untuk mengubah status pesanan
  void updateOrderStatus(String orderId, String newStatus) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      _orders[index] = Order(
        id: _orders[index].id,
        items: _orders[index].items,
        totalAmount: _orders[index].totalAmount,
        dateTime: _orders[index].dateTime,
        status: newStatus,
      );
      notifyListeners();
    }
  }
}
