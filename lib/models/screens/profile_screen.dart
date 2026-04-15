// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
// Jangan lupa import Dashboard Admin agar navigasi tidak error
import 'admin_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Profil & Pesanan",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // TOMBOL ADMIN (Akses Dashboard Admin)
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Masuk sebagai Admin',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminDashboardScreen(),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.green,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Andra Developer",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            "andra.dev@example.com",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 15),
          const Divider(thickness: 1),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.history, color: Colors.green),
                SizedBox(width: 10),
                Text(
                  "Riwayat Pesanan Saya",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          Expanded(
            child: cart.orders.isEmpty
                ? _buildEmptyOrders()
                : ListView.builder(
                    itemCount: cart.orders.length,
                    itemBuilder: (ctx, i) {
                      final order = cart.orders[i];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: _buildStatusIcon(order.status),
                          title: Text(
                            "Order #${order.id.substring(order.id.length - 5)}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Status: ${order.status}"),
                              Text(
                                "Total: Rp ${order.totalAmount.toStringAsFixed(0)}",
                                style: const TextStyle(color: Colors.green),
                              ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                          ),
                          onTap: () {
                            // Navigasi ke pelacakan jika sudah di-ACC (Dikirim)
                            if (order.status == 'Dikirim') {
                              Navigator.pushNamed(context, '/delivery');
                            } else if (order.status == 'Menunggu Konfirmasi') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Mohon tunggu konfirmasi admin...",
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Widget pembantu untuk icon status di list
  Widget _buildStatusIcon(String status) {
    if (status == 'Menunggu Konfirmasi') {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange),
      );
    } else if (status == 'Dikirim') {
      return const Icon(Icons.local_shipping, color: Colors.blue);
    } else {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
  }

  // Tampilan jika belum pernah pesan
  Widget _buildEmptyOrders() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notes, size: 60, color: Colors.grey),
          SizedBox(height: 10),
          Text(
            "Belum ada riwayat pesanan",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
