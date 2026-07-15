import 'package:flutter/material.dart';
import '7-profile_screen.dart';
import '5-home_screen.dart';
import '9-order_form.dart';
import '8-tim.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  final String name;
  final String email;
  final List<Map<String, dynamic>> orderHistory;

  CheckoutScreen({
    required this.cart,
    required this.name,
    required this.email,
    required this.orderHistory,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<bool> checkedItems = [];

  @override
  void initState() {
    super.initState();
    checkedItems = List.generate(widget.cart.length, (_) => true);
  }

  int getTotal() {
    int total = 0;
    for (int i = 0; i < widget.cart.length; i++) {
      if (checkedItems[i]) {
        final price = widget.cart[i]['price'] as int? ?? 0;
        final quantity = widget.cart[i]['quantity'] as int? ?? 1;
        total += price * quantity;
      }
    }
    return total;
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.black,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          content: Container(
            width: 300,
            height: 150,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pastikan pesanan Anda sudah benar.\nLanjutkan pemesanan?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFF9D33C),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFF9D33C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);

                        List<Map<String, dynamic>> selectedItems = [];
                        List<Map<String, dynamic>> newCart = [];

                        for (int i = 0; i < widget.cart.length; i++) {
                          if (checkedItems[i]) {
                            selectedItems.add(widget.cart[i]);
                          } else {
                            newCart.add(widget.cart[i]);
                          }
                        }

                        if (selectedItems.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Pilih setidaknya satu item"),
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => OrderPage(
                                  selectedCart: selectedItems,
                                  name: widget.name,
                                  email: widget.email,
                                  cart: newCart,
                                  orderHistory: widget.orderHistory,
                                ),
                          ),
                        );
                      },
                      child: Text(
                        'Ya, Pesan Sekarang',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Batal',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Color(0xFFF9D33C),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        "CHECK OUT",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Image.asset('image/logo.png', height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: widget.cart.length,
              itemBuilder: (context, index) {
                final item = widget.cart[index];
                final int quantity = item['quantity'] as int? ?? 1;
                final int price = item['price'] as int? ?? 0;

                return Container(
                  margin: EdgeInsets.only(bottom: 16),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: checkedItems[index],
                        onChanged: (val) {
                          setState(() {
                            checkedItems[index] = val ?? false;
                          });
                        },
                        activeColor: Color(0xFFF9D33C),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          item['image'],
                          height: 120,
                          width: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'],
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text("Rp ${price}"),
                            Text("Kuantitas : $quantity"),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total :",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Rp.${getTotal()}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF9D33C),
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 4,
                    shadowColor: Colors.black,
                  ),
                  onPressed: _showConfirmationDialog,
                  child: Text(
                    "Order Now",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomAppBar(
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
      ),
    );
  }

  Widget _buildNavItem(IconData icon, BuildContext context) {
    return IconButton(
      icon: Icon(icon, color: Color(0xFFF9D33C)),
      onPressed: () {
        if (icon == Icons.person) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => ProfileScreen(
                    cart: widget.cart,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else if (icon == Icons.home) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => HomeScreen(
                    name: widget.name,
                    email: widget.email,
                    cart: widget.cart,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else if (icon == Icons.phone) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => TeamPage(
                    cart: widget.cart,
                    name: widget.name,
                    email: widget.email,
                    orderHistory: widget.orderHistory,
                  ),
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Menu: ${icon.toString()}")));
        }
      },
    );
  }
}
