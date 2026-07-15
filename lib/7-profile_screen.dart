import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Kita akan gunakan User dari sini
import 'firebase_service.dart'; // Impor FirebaseService Anda
import '2-welcome_screen.dart';
import '5-home_screen.dart';
import '6-checkout.dart';
import '8-tim.dart';

// OrderHistory class tetap sama jika Anda masih menggunakannya secara statis
class OrderHistory {
  static List<Map<String, dynamic>> history = [];
}

class ProfileScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  final List<Map<String, dynamic>>
  orderHistory; // Atau ambil ini dari Firebase juga

  ProfileScreen({
    required this.cart,
    required this.orderHistory, // Anda bisa memodifikasi ini untuk diambil dari Firebase
  });

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseService _firebaseService =
      FirebaseService(); // Instance FirebaseService
  User? _currentUser; // Untuk menyimpan objek User Firebase
  Map<String, dynamic>?
  _userDataFromFirestore; // Untuk menyimpan data dari Firestore

  String _displayName = 'Loading...'; // Default value saat loading
  String _displayEmail = 'Loading...'; // Default value saat loading

  int _currentPage = 0;
  final int _itemsPerPage = 3;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    _currentUser =
        _firebaseService.currentUser; // Dapatkan pengguna Firebase saat ini
    if (_currentUser != null) {
      // Ambil data tambahan dari Firestore jika ada
      _userDataFromFirestore = await _firebaseService.getUserData(
        _currentUser!.uid,
      );

      if (mounted) {
        // Pastikan widget masih ada di tree
        setState(() {
          // Prioritaskan nama dari Firestore jika ada, lalu dari Firebase Auth, lalu dari email
          _displayName =
              _userDataFromFirestore?['name'] ??
              _currentUser?.displayName ??
              _currentUser?.email?.split('@').first ??
              'User';
          _displayEmail = _currentUser?.email ?? 'Tidak ada email';
        });
      }
    } else {
      // Handle jika tidak ada pengguna yang login (seharusnya tidak terjadi jika layar ini dilindungi)
      print("Tidak ada pengguna yang login untuk ditampilkan di profil.");
      if (mounted) {
        setState(() {
          _displayName = 'Error: Tidak Login';
          _displayEmail = 'N/A';
        });
        // Anda mungkin ingin mengarahkan kembali ke halaman login di sini
        // Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  List<Map<String, dynamic>> getPaginatedOrders() {
    // Logika paginasi tetap sama
    int startIndex = _currentPage * _itemsPerPage;
    int endIndex = startIndex + _itemsPerPage;
    if (widget.orderHistory.isEmpty || startIndex >= widget.orderHistory.length)
      return [];
    return widget.orderHistory.sublist(
      startIndex,
      endIndex > widget.orderHistory.length
          ? widget.orderHistory.length
          : endIndex,
    );
  }

  Future<void> _handleLogout() async {
    await _firebaseService.signOut();
    if (mounted) {
      // Arahkan ke WelcomeScreen atau LoginScreen setelah logout
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => WelcomeScreen(),
        ), // atau LoginScreen()
        (Route<dynamic> route) => false, // Hapus semua rute sebelumnya
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9D33C),
      // Gunakan _displayEmail dan _displayName yang diambil dari Firebase
      bottomNavigationBar: _buildBottomNavigationBar(
        context,
        _displayName,
        _displayEmail,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(60),
                bottomRight: Radius.circular(60),
              ),
              child: Container(
                color: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                        SizedBox(width: 10),
                        Text('Profile', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                    SizedBox(height: 10),
                    Center(
                      child: Image.asset(
                        'image/logo2.png', // Pastikan path aset benar
                        height: 80,
                        errorBuilder:
                            (context, error, stackTrace) => Icon(
                              Icons.error,
                              size: 50,
                            ), // Fallback jika gambar gagal
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 70),

            // Stack Avatar + Info
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 30),
                  padding: EdgeInsets.only(top: 70, bottom: 30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          "Nama Pengguna",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                            fontSize: 16,
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      // Gunakan _displayName yang diambil dari Firebase
                      buildInfoField(Icons.person, _displayName),
                      SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          "Email",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                            fontSize: 16,
                          ),
                        ),
                      ),
                      SizedBox(height: 5),
                      // Gunakan _displayEmail yang diambil dari Firebase
                      buildInfoField(Icons.email, _displayEmail),
                      SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: ElevatedButton.icon(
                          onPressed:
                              _handleLogout, // Panggil fungsi logout yang benar
                          icon: Icon(Icons.logout),
                          label: Text(
                            "Logout",
                            style: TextStyle(fontFamily: 'Inter'),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFF9D33C),
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            minimumSize: Size(double.infinity, 45),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -40,
                  left: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    // Tampilkan foto profil dari Firebase jika ada, jika tidak, gunakan gambar default
                    child: CircleAvatar(
                      radius: 40,
                      backgroundImage:
                          _currentUser?.photoURL != null
                              ? NetworkImage(_currentUser!.photoURL!)
                              : AssetImage('image/profile.png')
                                  as ImageProvider, // Fallback
                      onBackgroundImageError: (_, __) {
                        // Handle error memuat NetworkImage
                        print(
                          "Error memuat foto profil dari URL: ${_currentUser?.photoURL}",
                        );
                        // Anda bisa menampilkan placeholder atau ikon di sini jika error
                      },
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 40),

            // Riwayat Pembelian
            // ... (Sisa kode untuk Riwayat Pembelian tetap sama, menggunakan widget.orderHistory)
            // ... (pastikan getPaginatedOrders() juga benar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Riwayat Pembelian",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child:
                    widget.orderHistory.isEmpty
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.restaurant_menu_outlined,
                              size: 40,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Kamu belum melakukan pembelian",
                              style: TextStyle(
                                color: Colors.grey,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        )
                        : Column(
                          children: [
                            ...getPaginatedOrders().map((item) {
                              // Pastikan 'price' dan 'quantity' ada dan bertipe numerik
                              int price =
                                  (item['price'] is String
                                      ? int.tryParse(item['price'])
                                      : item['price']) ??
                                  0;
                              int quantity =
                                  (item['quantity'] is String
                                      ? int.tryParse(item['quantity'])
                                      : item['quantity']) ??
                                  0;
                              int total = price * quantity;
                              return Container(
                                margin: EdgeInsets.only(bottom: 12),
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      item['image'] ??
                                          'image/placeholder.png', // Fallback jika image null
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) => Icon(
                                            Icons.broken_image,
                                            size: 80,
                                          ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'] ??
                                                'Nama Produk Tidak Ada',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Inter',
                                            ),
                                          ),
                                          Text(
                                            "Qty: $quantity",
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                            ),
                                          ),
                                          Text(
                                            "Total: Rp $total",
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              color: Colors.green[800],
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            // Pagination controls
                            if (widget.orderHistory.isNotEmpty &&
                                (widget.orderHistory.length / _itemsPerPage)
                                        .ceil() >
                                    1)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed:
                                        _currentPage > 0
                                            ? () =>
                                                setState(() => _currentPage--)
                                            : null,
                                    icon: Icon(Icons.arrow_back_ios),
                                  ),
                                  ...List.generate(
                                    (widget.orderHistory.length / _itemsPerPage)
                                        .ceil(),
                                    (index) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            _currentPage = index;
                                          });
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              _currentPage == index
                                                  ? Colors.black
                                                  : Colors.grey[300],
                                          foregroundColor:
                                              _currentPage == index
                                                  ? Colors.white
                                                  : Colors.black,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          minimumSize: Size(40, 40),
                                          padding: EdgeInsets.zero,
                                        ),
                                        child: Text("${index + 1}"),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed:
                                        (_currentPage + 1) * _itemsPerPage <
                                                widget.orderHistory.length
                                            ? () =>
                                                setState(() => _currentPage++)
                                            : null,
                                    icon: Icon(Icons.arrow_forward_ios),
                                  ),
                                ],
                              ),
                          ],
                        ),
              ),
            ),
            SizedBox(height: 20), // Padding tambahan di bawah
          ],
        ),
      ),
    );
  }

  Widget buildInfoField(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: TextField(
        // controller: TextEditingController(text: value), // Jika ingin bisa diedit (tapi enabled: false)
        enabled: false, // Tetap false jika hanya untuk tampilan
        readOnly: true, // Tambahkan ini untuk kejelasan
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.grey),
          filled: true,
          fillColor: Colors.grey[200],
          disabledBorder: OutlineInputBorder(
            // Atau gunakan 'border' jika enabled:false
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
        controller: TextEditingController(
          text: value,
        ), // Ini akan menampilkan value
        style: TextStyle(
          color: Colors.black,
          fontFamily: 'Inter',
        ), // Pastikan teksnya terlihat
      ),
    );
  }

  // Modifikasi _buildBottomNavigationBar untuk menerima nama dan email
  Widget _buildBottomNavigationBar(
    BuildContext context,
    String currentUserName,
    String currentUserEmail,
  ) {
    return BottomAppBar(
      color: Colors.transparent, // Membuat background BottomAppBar transparan
      elevation: 0, // Menghilangkan bayangan bawaan BottomAppBar
      child: Padding(
        padding: const EdgeInsets.all(
          8.0,
        ), // Padding di sekitar container utama
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black, // Warna background BottomNavigationBar
            borderRadius: BorderRadius.circular(30), // Membuat sudut melengkung
            // boxShadow: [ // Bayangan opsional
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.15),
            //     blurRadius: 8,
            //     offset: Offset(0, -2),
            //   ),
            // ],
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceAround, // Distribusi item merata
            children: [
              _buildNavItem(
                Icons.phone,
                "Tim",
                context,
                currentUserName,
                currentUserEmail,
              ),
              _buildNavItem(
                Icons.home,
                "Home",
                context,
                currentUserName,
                currentUserEmail,
              ),
              _buildNavItem(
                Icons.shopping_cart,
                "Keranjang",
                context,
                currentUserName,
                currentUserEmail,
              ),
              _buildNavItem(
                Icons.person,
                "Profil",
                context,
                currentUserName,
                currentUserEmail,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Modifikasi _buildNavItem untuk menerima nama dan email
  Widget _buildNavItem(
    IconData icon,
    String label,
    BuildContext context,
    String currentUserName,
    String currentUserEmail,
  ) {
    // Tentukan apakah item ini adalah halaman saat ini (untuk styling aktif)
    // Ini contoh sederhana, Anda mungkin punya cara yang lebih baik untuk state management navigasi
    bool isActive = false;
    if (icon == Icons.person &&
        ModalRoute.of(context)?.settings.name == '/profile') {
      // Asumsi Anda menggunakan named routes
      isActive = true;
    } else if (icon == Icons.home &&
        ModalRoute.of(context)?.settings.name == '/home') {
      isActive = true;
    } // Tambahkan kondisi lain jika perlu

    return IconButton(
      icon: Icon(
        icon,
        color:
            isActive
                ? Colors.white
                : Color(0xFFF9D33C), // Warna ikon berbeda jika aktif
        size: 28, // Ukuran ikon sedikit lebih besar
      ),
      tooltip: label, // Tooltip untuk aksesibilitas
      onPressed: () {
        // Hindari navigasi ke halaman yang sama
        if (icon == Icons.person) {
          // Jika sudah di ProfileScreen, tidak perlu navigasi lagi, mungkin refresh data.
          // Untuk contoh ini, kita tetap push, tapi idealnya ada pengecekan.
          Navigator.pushReplacement(
            // Gunakan pushReplacement jika ingin mengganti stack
            context,
            MaterialPageRoute(
              builder:
                  (_) => ProfileScreen(
                    // name: currentUserName, // Tidak perlu lagi karena ProfileScreen akan load sendiri
                    // email: currentUserEmail, // Tidak perlu lagi
                    cart: widget.cart, // cart masih dilempar
                    orderHistory:
                        widget.orderHistory, // orderHistory masih dilempar
                  ),
            ),
          );
        } else if (icon == Icons.home) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (_) => HomeScreen(
                    name: currentUserName,
                    email: currentUserEmail,
                    cart: widget.cart,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else if (icon == Icons.shopping_cart) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (_) => CheckoutScreen(
                    // Pastikan CheckoutScreen menerima parameter ini
                    cart: widget.cart,
                    name: currentUserName,
                    email: currentUserEmail,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else if (icon == Icons.phone) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (_) => TeamPage(
                    // Pastikan TeamPage menerima parameter ini
                    cart: widget.cart,
                    name: currentUserName,
                    email: currentUserEmail,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        }
      },
    );
  }
}
