import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import '7-profile_screen.dart';
import 'package:uas/custom_splash_screen.dart';

class OrderPage extends StatefulWidget {
  final List<Map<String, dynamic>> selectedCart;
  final List<Map<String, dynamic>> cart;
  final List<Map<String, dynamic>> orderHistory;
  final String name;
  final String email;

  const OrderPage({
    Key? key,
    required this.selectedCart,
    required this.cart, // ✅ Tambahan di konstruktor
    required this.name,
    required this.email,
    required this.orderHistory,
  }) : super(key: key);

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  String? _paymentMethod;
  LatLng? _selectedLocation;
  String? _selectedAddress;
  final MapController _mapController = MapController();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.name;
  }

  // Fungsi untuk mendapatkan alamat berdasarkan koordinat yang dipilih di peta
  Future<void> _getAddressFromLatLng(LatLng latlng) async {
    try {
      // Mengambil daftar tempat berdasarkan koordinat
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latlng.latitude,
        latlng.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          // Menyusun alamat lengkap dari data lokasi
          _selectedAddress =
              '${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
          _addressController.text = _selectedAddress!;
        });
      }
    } catch (e) {
      print('Gagal mengambil alamat: $e');
    }
  }

  void showConfirmationDialog(BuildContext context) {
    final name = _nameController.text.trim();
    final contact = _contactController.text.trim();

    if (name.isEmpty) {
      showMessage("Nama tidak boleh kosong!");
      return;
    }

    if (contact.isEmpty) {
      showMessage("Kontak tidak boleh kosong!");
      return;
    }

    if (_paymentMethod == null) {
      showMessage("Pilih metode pembayaran terlebih dahulu!");
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.black,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Pastikan semua informasi sudah benar sebelum melanjutkan!',
                    style: TextStyle(
                      color: Color(0xFFF9D33C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFFFC727),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          // ✅ Tambahkan ke order history
                          widget.orderHistory.addAll(widget.selectedCart);

                          // ✅ Hapus item yang dipesan dari cart
                          widget.cart.removeWhere(
                            (item) => widget.selectedCart.contains(item),
                          );

                          Navigator.pop(context); // Tutup dialog
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => CustomSplashScreen(
                                    // <-- Gunakan CustomSplashScreen
                                    nextScreen: ProfileScreen(
                                      // <-- Berikan ProfileScreen sebagai nextScreen
                                      cart:
                                          widget
                                              .cart, // Pastikan cart yang terupdate
                                      orderHistory:
                                          widget
                                              .orderHistory, // Pastikan history yang terupdate
                                    ),
                                  ),
                            ),
                          );
                        },
                        child: const Text('Konfirmasi Pesanan'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Kembali'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              height: 220,
              decoration: const BoxDecoration(
                color: Color(0xFFFFC727),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(80),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              height: 210,
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(topRight: Radius.circular(80)),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Order',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/logo 2.png',
                            width: 180,
                            height: 140,
                          ),
                          _buildLabel('Penerima'),
                          _buildTextField(
                            'Masukkan Nama',
                            icon: Icons.person,
                            controller: _nameController,
                          ),
                          const SizedBox(height: 12),
                          _buildLabel('Alamat'),
                          _buildTextField(
                            'Masukkan Alamat',
                            icon: Icons.location_on,
                            controller: _addressController,
                          ),
                          const SizedBox(height: 12),
                          _buildLabel('Pilih Lokasi di Peta'),
                          const SizedBox(height: 8),
                          // Jika sudah ada alamat yang diambil dari lokasi peta, tampilkan sebagai informasi
                          if (_selectedAddress != null) ...[
                            Container(
                              padding: const EdgeInsets.all(8),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Text(
                                _selectedAddress!,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                          // Widget FlutterMap untuk memilih lokasi pada peta
                          SizedBox(
                            height: 200,
                            child: FlutterMap(
                              mapController: _mapController,
                              options: MapOptions(
                                // Lokasi awal peta ditampilkan di Jakarta, atau lokasi yang sudah dipilih sebelumnya
                                center:
                                    _selectedLocation ??
                                    LatLng(-6.200000, 106.816666),
                                zoom: 13.0,
                                onTap: (tapPos, latlng) {
                                  setState(() {
                                    // Menyimpan lokasi yang dipilih
                                    _selectedLocation = latlng;
                                  });
                                  // Mendapatkan alamat berdasarkan lokasi yang dipilih
                                  _getAddressFromLatLng(latlng);
                                },
                              ),
                              children: [
                                // Layer untuk menampilkan peta dari OpenStreetMap
                                TileLayer(
                                  urlTemplate:
                                      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  subdomains: const ['a', 'b', 'c'],
                                ),
                                // Layer untuk menampilkan peta dari OpenStreetMap
                                if (_selectedLocation != null)
                                  MarkerLayer(
                                    markers: [
                                      Marker(
                                        point: _selectedLocation!,
                                        width: 40,
                                        height: 40,
                                        child: const Icon(
                                          Icons.location_pin,
                                          color: Colors.red,
                                          size: 40,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildLabel('Kontak'),
                          _buildTextField(
                            'Masukkan Kontak',
                            icon: Icons.phone,
                            controller: _contactController,
                          ),
                          const SizedBox(height: 12),
                          _buildLabel('Note'),
                          _buildTextField(
                            'Masukkan Note',
                            icon: Icons.note,
                            controller: _noteController,
                          ),
                          const SizedBox(height: 12),
                          _buildLabel('Pembayaran'),
                          Row(
                            children: [
                              Radio<String>(
                                value: 'COD',
                                groupValue: _paymentMethod,
                                onChanged: (value) {
                                  setState(() {
                                    _paymentMethod = value;
                                  });
                                },
                              ),
                              const Text('COD'),
                              const SizedBox(width: 20),
                              Radio<String>(
                                value: 'Transfer',
                                groupValue: _paymentMethod,
                                onChanged: (value) {
                                  setState(() {
                                    _paymentMethod = value;
                                  });
                                },
                              ),
                              const Text('Transfer'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC727),
                              minimumSize: const Size.fromHeight(45),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () {
                              showConfirmationDialog(context);
                            },
                            child: const Text(
                              'Order',
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTextField(
    String hint, {
    IconData? icon,
    TextEditingController? controller,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon) : null,
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade200,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
