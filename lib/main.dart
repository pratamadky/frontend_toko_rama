import 'package:flutter/material.dart';
import 'login_page.dart';
import 'dashboard_page.dart';
import 'barang_page.dart';
import 'peramalan_page.dart';
import 'topsis_page.dart';
import 'bobot_page.dart';
import 'transaksi_page.dart';
import 'laporan_page.dart';
import 'laporan_ses_page.dart'; // tambah import // ← tambahkan ini

void main() {
  runApp(TokoRamaApp());
}

class TokoRamaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toko Rama Collection',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginPage(),
        '/dashboard': (context) => DashboardPage(),
        '/barang': (context) => BarangPage(),
        '/transaksi': (context) => TransaksiPage(),
        '/peramalan': (context) => PeramalanPage(),
        '/topsis': (context) => TopsisPage(),
        '/bobot': (context) => BobotPage(),
        '/laporan': (context) => LaporanPage(),
        '/laporan_ses': (context) => LaporanSesPage(), // ← tambahkan ini
      },
    );
  }
}
