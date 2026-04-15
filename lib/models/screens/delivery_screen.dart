import 'dart:async';
import 'package:flutter/material.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  // Variabel untuk simulasi status
  String _statusMessage = "Pesanan sedang disiapkan...";
  String _subStatus = "Warung sedang memproses pesananmu";
  double _progressValue = 0.2;
  IconData _statusIcon = Icons.restaurant;

  @override
  void initState() {
    super.initState();
    _startDeliverySimulasi();
  }

  void _startDeliverySimulasi() {
    // Menit ke-0: Pesanan disiapkan (sudah di set di awal)

    // Simulasi Menit ke-2: Driver mengambil pesanan
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _statusMessage = "Driver sudah mengambil pesanan";
          _subStatus = "Bpk. Agus sedang menuju lokasimu";
          _progressValue = 0.6;
          _statusIcon = Icons.moped;
        });
      }
    });

    // Simulasi Menit ke-5: Driver mendekati lokasi
    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {
          _statusMessage = "Driver mendekati lokasimu";
          _subStatus = "Siapkan diri untuk menjemput makanan";
          _progressValue = 0.9;
          _statusIcon = Icons.near_me;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Lacak Pesanan",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // 1. SIMULASI PETA (Visual Top)
          Container(
            height: 300,
            width: double.infinity,
            color: Colors.grey[200],
            child: Stack(
              children: [
                // Background Peta Dummy
                Image.network(
                  'https://img.freepik.com/free-vector/map-road-navigation-with-pins_23-2148301149.jpg',
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
                // Icon Driver (Simulasi Posisi)
                AnimatedAlign(
                  duration: const Duration(seconds: 10),
                  alignment: _progressValue < 0.6
                      ? Alignment.centerLeft
                      : Alignment.center,
                  child: const Padding(
                    padding: EdgeInsets.all(50.0),
                    child: Icon(Icons.moped, color: Colors.green, size: 50),
                  ),
                ),
                const Positioned(
                  bottom: 20,
                  right: 20,
                  child: FloatingActionButton.small(
                    onPressed: null,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.my_location, color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),

          // 2. STATUS INFO (Bottom Sheet Style)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.withOpacity(0.1),
                      child: Icon(_statusIcon, color: Colors.green),
                    ),
                    title: Text(
                      _statusMessage,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(_subStatus),
                    trailing: const CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Icon(Icons.phone, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Progress Bar Real-time
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _progressValue,
                      minHeight: 8,
                      color: Colors.green,
                      backgroundColor: Colors.grey[200],
                    ),
                  ),

                  const SizedBox(height: 15),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Estimasi Tiba",
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        "10 - 15 Menit",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Tombol Kembali
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.green),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((route) => route.isFirst),
                      child: const Text(
                        "KEMBALI KE BERANDA",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
