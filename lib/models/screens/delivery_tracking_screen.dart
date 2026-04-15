import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class DeliveryTrackingScreen extends StatefulWidget {
  const DeliveryTrackingScreen({super.key});

  @override
  State<DeliveryTrackingScreen> createState() => _DeliveryTrackingScreenState();
}

class _DeliveryTrackingScreenState extends State<DeliveryTrackingScreen> {
  // Koordinat dummy (Area Tegal)
  static const LatLng _center = LatLng(-6.8676, 109.1371);
  static const LatLng _driverPos = LatLng(-6.8690, 109.1400);

  // --- FUNGSI TELEPON (SUDAH DIPERBAIKI) ---
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      debugPrint('Tidak dapat melakukan panggilan ke $phoneNumber');
    }
  }

  // --- FUNGSI CHAT WHATSAPP ---
  Future<void> _openChat(String phoneNumber) async {
    final Uri whatsappUri = Uri.parse("https://wa.me/$phoneNumber");
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Tidak dapat membuka WhatsApp');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    // Ambil pesanan terakhir dari riwayat untuk ditampilkan di rincian
    final lastOrder = cart.orders.isNotEmpty ? cart.orders.first : null;

    return Scaffold(
      body: Stack(
        children: [
          // 1. MAPS ASLI (Google Maps)
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 15.0),
            myLocationButtonEnabled: false,
            markers: {
              Marker(
                markerId: MarkerId('driver'),
                position: _driverPos,
                infoWindow: InfoWindow(title: 'Driver (Agus)'),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueGreen,
                ),
              ),
              Marker(
                markerId: MarkerId('destination'),
                position: _center,
                infoWindow: InfoWindow(title: 'Lokasi Kamu'),
              ),
            },
          ),

          // 2. TOMBOL KEMBALI (SUDAH DIPERBAIKI SINTAKSNYA)
          Positioned(
            top: 40,
            left: 20,
            child: Material(
              // Tambahkan Material di sini
              elevation: 4, // Sekarang elevation bisa digunakan
              shape: const CircleBorder(), // Agar bentuk bayangannya bulat
              clipBehavior: Clip.antiAlias,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          // 3. DRAGGABLE SHEET (Panel Rincian Pesanan)
          DraggableScrollableSheet(
            initialChildSize: 0.35,
            minChildSize: 0.35,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Handle Bar Atas
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Info Driver & Tombol Interaksi
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 25,
                          backgroundImage: NetworkImage(
                            'https://i.pravatar.cc/150?u=driver',
                          ),
                        ),
                        const SizedBox(width: 15),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Agus Supriatna",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                "Sedang menuju lokasimu • G-1234-XYZ",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildActionButton(
                          Icons.chat,
                          Colors.green,
                          () => _openChat("628123456789"),
                        ),
                        const SizedBox(width: 10),
                        _buildActionButton(
                          Icons.phone,
                          Colors.blue,
                          () => _makePhoneCall("08123456789"),
                        ),
                      ],
                    ),
                    const Divider(height: 40),

                    // RINCIAN PESANAN
                    const Text(
                      "Rincian Pesanan",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 15),

                    if (lastOrder != null) ...[
                      // Daftar Item
                      ...lastOrder.items.map(
                        (food) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  food.imageUrl,
                                  width: 45,
                                  height: 45,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  food.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              Text(
                                "Rp ${food.price.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(),
                      ),

                      // Informasi Pembayaran & Lokasi
                      _buildInfoRow(
                        "Metode Pembayaran",
                        cart.selectedPaymentMethod,
                      ),
                      _buildInfoRow(
                        "Alamat Pengiriman",
                        cart.deliveryAddress.isEmpty
                            ? "Di tempat / Meja"
                            : cart.deliveryAddress,
                      ),

                      const Divider(height: 30),

                      // TOTAL AKHIR
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Pembayaran",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "Rp ${lastOrder.totalAmount.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ] else
                      const Center(child: Text("Data pesanan tidak ditemukan")),

                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Widget pendukung untuk tombol bulat (Chat/Phone)
  Widget _buildActionButton(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  // Widget pendukung untuk baris informasi rincian
  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
