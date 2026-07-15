import 'package:flutter/material.dart';
// Hapus 'package:url_launcher/url_launcher.dart'; jika tidak digunakan lagi di file ini
// import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart'; // Impor package YouTube Player

import '7-profile_screen.dart';
import 'detail.dart';
import '6-checkout.dart';
import '8-tim.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;
  final List<Map<String, dynamic>> cart;
  final List<Map<String, dynamic>> orderHistory;

  HomeScreen({
    required this.name,
    required this.email,
    required this.cart,
    required this.orderHistory,
  });

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Map<String, dynamic>> cart;
  String selectedCategory = 'Food';

  final Map<String, List<Map<String, dynamic>>> categoryProducts = {
    'Food': [
      {
        'name': 'Nasi Goreng Komplit',
        'price': 25000,
        'image': 'image/nasigoreng.png',
        'youtubeVideoId': 'EWQ_j_nsD84',
      },
      {
        'name': 'Bakso Aci',
        'price': 15000,
        'image': 'image/baksoaci.png',
        'youtubeVideoId': '-eUZaz9lyDU',
      },
      {
        'name': 'Nasi Campur',
        'price': 35000,
        'image': 'image/nasicampur.png',
        'youtubeVideoId': 'lAelENEQQoc',
      },
      {
        'name': 'Ayam Geprek',
        'price': 18000,
        'image': 'image/ayamgeprek.png',
        'youtubeVideoId': 'hZqK5k9b5-E',
      },
    ],
    'Cake': [
      {
        'name': 'Kue Coklat',
        'price': 35000,
        'image': 'image/kue coklat.png',
        'youtubeVideoId': 'wxeYBd4xo9M',
      },
      {
        'name': 'Brownies',
        'price': 25000,
        'image': 'image/brownie.png',
        'youtubeVideoId': 'nboOqeO99Fc',
      },
      {
        'name': 'Cheesecake',
        'price': 30000,
        'image': 'image/cheesecake.png',
        'youtubeVideoId': 'zRMfFLe-rVY',
      },
      {
        'name': 'Cake Redvelvet',
        'price': 40000,
        'image': 'image/kue redvelvet.png',
        'youtubeVideoId': 'KammhztJGnE',
      },
    ],
    'Drink': [
      {
        'name': 'Es Teh Manis',
        'price': 5000,
        'image': 'image/es teh.png',
        'youtubeVideoId': 'P8C3aDUg-6A',
      },
      {
        'name': 'Kopi Susu',
        'price': 15000,
        'image': 'image/kopi susu.png',
        'youtubeVideoId': 'CI_aHwY7_P0',
      },
      {
        'name': 'Milkshake',
        'price': 18000,
        'image': 'image/milkshake.png',
        'youtubeVideoId': '8toFcWhVbxI',
      },
      {
        'name': 'es jeruk',
        'price': 7000,
        'image': 'image/es jeruk.png',
        'youtubeVideoId': 'SU0gL66TVa8',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    cart = List<Map<String, dynamic>>.from(widget.cart);
  }

  void addToCart(Map<String, dynamic> item) {
    setState(() {
      cart.add(item);
    });
  }

  void changeCategory(String category) {
    setState(() {
      selectedCategory = category;
    });
  }

  // --- FUNGSI UNTUK MENAMPILKAN YOUTUBE PLAYER DI DIALOG ---
  void _showYouTubePlayerDialog(BuildContext context, String videoId) {
    YoutubePlayerController controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        autoPlay: true, // Putar otomatis
        mute: false, // Tidak di-mute
        // Anda bisa mengatur flags lain di sini sesuai kebutuhan
        // seperti: hideControls, controlsVisibleAtStart, forceHD, enableCaption, etc.
      ),
    );

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return YoutubePlayerBuilder(
          player: YoutubePlayer(
            controller: controller,
            showVideoProgressIndicator: true,
            progressIndicatorColor: Colors.amber,
            progressColors: ProgressBarColors(
              playedColor: Colors.amber,
              handleColor: Colors.amberAccent,
            ),
            onReady: () {
              // controller.addListener(listener); // Jika perlu listener
              print('Player is ready.');
            },
            // bottomActions: [ // Contoh menambahkan custom action
            //   CurrentPosition(),
            //   ProgressBar(isExpanded: true),
            //   RemainingDuration(),
            //   FullScreenButton(),
            // ],
          ),
          builder: (playerContext, player) {
            return AlertDialog(
              contentPadding:
                  EdgeInsets.zero, // Hapus padding default AlertDialog
              content: AspectRatio(
                // Menjaga rasio aspek video
                aspectRatio: 16 / 9,
                child: player,
              ),
              // Optional: Tombol tutup dialog
              actions: <Widget>[
                TextButton(
                  child: Text('Tutup'),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(); // Tutup dialog
                  },
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      // Penting: Pastikan controller di-dispose setelah dialog ditutup
      // untuk menghindari memory leak dan error jika dialog dibuka lagi.
      controller.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          SizedBox(height: 20),
          _buildCategorySection(),
          SizedBox(height: 10),
          Expanded(child: _buildProductGrid(context)),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        Container(
          height: 110,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              bottomRight: Radius.circular(50),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
          child: Container(
            height: 170,
            decoration: BoxDecoration(
              color: Color(0xFFF9D33C),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Image.asset('image/banner.png', fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Image.asset('image/logo.png', height: 50),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("KATEGORI"),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCategoryButton("Food"),
              _buildCategoryButton("Cake"),
              _buildCategoryButton("Drink"),
            ],
          ),
          SizedBox(height: 10),
          _buildSectionTitle("PRODUK"),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String category) {
    bool isSelected = selectedCategory == category;
    String emoji =
        category == "Food"
            ? "🍽"
            : category == "Cake"
            ? "🧁"
            : "🥤";
    return GestureDetector(
      onTap: () => changeCategory(category),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFFF9D33C) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.shade400,
            width: 2,
          ),
        ),
        child: Text(
          "$emoji $category",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid(BuildContext context) {
    List<Map<String, dynamic>> currentProducts =
        categoryProducts[selectedCategory] ?? [];

    return GridView.builder(
      padding: EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: currentProducts.length,
      itemBuilder: (context, index) {
        final product = currentProducts[index];
        final String? youtubeVideoId = product['youtubeVideoId'];

        return GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailScreen(product: product),
              ),
            );

            if (result != null && result is Map<String, dynamic>) {
              addToCart(result);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${product['name']} ditambahkan ke keranjang!'),
                ),
              );
            }
          },
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image.asset(product['image'], fit: BoxFit.contain),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    product['name'],
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    "Rp ${product['price']}",
                    style: TextStyle(color: Colors.orange, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (youtubeVideoId != null &&
                    youtubeVideoId.isNotEmpty &&
                    youtubeVideoId != 'VIDEO_ID_DISINI' &&
                    !youtubeVideoId.startsWith('VIDEO_ID_'))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                    child: TextButton.icon(
                      icon: Icon(
                        Icons.play_circle_fill_outlined,
                        size: 18,
                        color: Colors.red,
                      ),
                      label: Text(
                        'Tonton Review',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red.shade700,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        // Panggil fungsi untuk menampilkan player di dialog
                        _showYouTubePlayerDialog(context, youtubeVideoId);
                      },
                    ),
                  ),
                SizedBox(height: 4),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        title,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomAppBar(
      color: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.phone, context),
              _buildNavItem(Icons.home, context),
              _buildNavItem(Icons.shopping_cart, context),
              _buildNavItem(Icons.person, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, BuildContext context) {
    return IconButton(
      icon: Icon(icon, color: Color(0xFFF9D33C), size: 24),
      onPressed: () {
        if (icon == Icons.shopping_cart) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => CheckoutScreen(
                    cart: cart,
                    name: widget.name,
                    email: widget.email,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else if (icon == Icons.person) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => ProfileScreen(
                    cart: cart,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else if (icon == Icons.home) {
          if (ModalRoute.of(context)?.settings.name != '/') {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                settings: RouteSettings(name: '/'),
                builder:
                    (_) => HomeScreen(
                      name: widget.name,
                      email: widget.email,
                      cart: cart,
                      orderHistory: widget.orderHistory,
                    ),
              ),
              (route) => false,
            );
          }
        } else if (icon == Icons.phone) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => TeamPage(
                    cart: cart,
                    name: widget.name,
                    email: widget.email,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        }
      },
    );
  }
}
