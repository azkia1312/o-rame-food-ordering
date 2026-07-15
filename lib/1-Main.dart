// 1-main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '2-welcome_screen.dart'; // Pastikan path ini benar
import '5-home_screen.dart'; // Pastikan path ini benar

// OPSI 1: Menggunakan FirebaseOptions yang di-hardcode
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      // TODO: GANTI DENGAN API KEY YANG VALID DARI PROYEK FIREBASE ANDA
      apiKey:
          "AIzaSyCATPps-IL2heR7NqPcNNOC0F0Y_hZ6bZI", // <--- GANTI INI JIKA PERLU
      authDomain: "uas-salaya.firebaseapp.com",
      projectId: "uas-salaya",
      storageBucket: "uas-salaya.firebasestorage.app",
      messagingSenderId: "455902212910",
      appId:
          "1:455902212910:web:a94f040a1b805a499240bf", // Pastikan App ID ini benar untuk platform target Anda
      measurementId: 'G-GTTMD9PKGC', // Opsional, untuk Firebase Analytics
    ),
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "O'Rame Online Store",
      theme: ThemeData(fontFamily: 'Inter', primarySwatch: Colors.amber),
      home: SplashScreen(), // Menggunakan SplashScreen
    );
  }
}

// Definisikan StatefulWidget untuk SplashScreen
class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

// State class untuk SplashScreen
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(Duration(seconds: 3));
    if (!mounted) return; // Pastikan widget masih ada

    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      String userName = user.displayName ?? 'Pengguna';
      String userEmail = user.email ?? 'Tidak ada email';

      // Coba ambil nama dari Firestore jika ada koleksi 'users'
      try {
        DocumentSnapshot userDoc =
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get();
        if (userDoc.exists && userDoc.data() != null) {
          var data = userDoc.data() as Map<String, dynamic>;
          userName = data['name'] ?? userName;
        }
      } catch (e) {
        print("Error fetching user data from Firestore on SplashScreen: $e");
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => HomeScreen(
                name: userName,
                email: userEmail,
                cart: [],
                orderHistory: [],
              ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9D33C),
      body: Center(
        child: CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white,
          child: Image.asset(
            'image/logo.png', // Pastikan path ini benar dan asset ada di pubspec.yaml
            width: 120,
            errorBuilder: (context, error, stackTrace) {
              print(
                "Error loading asset 'image/logo.png' in SplashScreen: $error",
              );
              return Icon(Icons.broken_image, size: 60, color: Colors.grey);
            },
          ),
        ),
      ),
    );
  }
}
