import 'package:flutter/material.dart';
import 'api_service.dart';

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final role = ApiService.currentRole;
  final username = ApiService.currentUsername ?? '';

  int totalBarang = 0;
  int totalTransaksi = 0;
  int stokRendah = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  void _loadSummary() async {
    final barang = await ApiService().fetchBarang();
    final transaksi = await ApiService().fetchTransaksi();
    setState(() {
      totalBarang = barang.length;
      totalTransaksi = transaksi.length;
      stokRendah = barang.where((b) => b['jumlah_stok'] < 10).length;
      isLoading = false;
    });
  }

  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return nama.substring(0, nama.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  // ─── Menu items per role ─────────────────────────────────────────────────
  List<Map<String, dynamic>> get _menuItems {
    if (role == 'admin') {
      return [
        {
          'title': 'Daftar Barang',
          'icon': Icons.inventory_2_outlined,
          'color': Colors.blue,
          'route': '/barang',
          'desc': 'Kelola data barang',
        },
        {
          'title': 'Transaksi',
          'icon': Icons.receipt_long_outlined,
          'color': Colors.green,
          'route': '/transaksi',
          'desc': 'Catat transaksi',
        },
      ];
    } else if (role == 'karyawan') {
      return [
        {
          'title': 'Daftar Barang',
          'icon': Icons.inventory_2_outlined,
          'color': Colors.blue,
          'route': '/barang',
          'desc': 'Lihat stok barang',
        },
        {
          'title': 'Peramalan SES',
          'icon': Icons.trending_up_outlined,
          'color': Colors.purple,
          'route': '/peramalan',
          'desc': 'Hasil peramalan',
        },
        {
          'title': 'Ranking TOPSIS',
          'icon': Icons.star_outline,
          'color': Colors.orange,
          'route': '/topsis',
          'desc': 'Ranking barang',
        },
        {
          'title': 'Laporan SES',
          'icon': Icons.analytics_outlined,
          'color': Colors.indigo,
          'route': '/laporan_ses',
          'desc': 'Laporan SES',
        },
        {
          'title': 'Bobot TOPSIS',
          'icon': Icons.tune_outlined,
          'color': Colors.teal,
          'route': '/bobot',
          'desc': 'Atur bobot kriteria',
        },
      ];
    } else if (role == 'owner') {
      return [
        {
          'title': 'Laporan Transaksi',
          'icon': Icons.bar_chart_outlined,
          'color': Colors.blue,
          'route': '/laporan',
          'desc': 'Lihat laporan',
        },
      ];
    }
    return [];
  }

  // ─── Summary card ────────────────────────────────────────────────────────
  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Menu card ───────────────────────────────────────────────────────────
  Widget _menuCard(Map<String, dynamic> item) {
    final color = item['color'] as Color;
    return InkWell(
      onTap: () => Navigator.pushNamed(context, item['route']),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
        ),
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item['icon'] as IconData, color: color, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'],
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.grey.shade900,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  item['desc'],
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = _menuItems;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 28,
              errorBuilder: (_, __, ___) => Icon(
                Icons.store_rounded,
                color: Colors.blue.shade700,
                size: 26,
              ),
            ),
            SizedBox(width: 8),
            Text(
              "Toko Rama",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade900,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_outlined, color: Colors.grey.shade600),
            tooltip: "Logout",
            onPressed: () {
              ApiService().logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
          SizedBox(width: 4),
        ],
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(strokeWidth: 2.5),
                  SizedBox(height: 12),
                  Text(
                    "Memuat data...",
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Welcome Banner ──────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.blue.shade700, Colors.blue.shade500],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting(),
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                username,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                child: Text(
                                  role?.toUpperCase() ?? '-',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Text(
                            _initials(username),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // ── Ringkasan (admin & karyawan) ────────────────────
                  if (role == 'admin' || role == 'karyawan') ...[
                    Text(
                      "Ringkasan",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        _summaryCard(
                          "Total Barang",
                          "$totalBarang",
                          Icons.inventory_2_outlined,
                          Colors.blue.shade600,
                        ),
                        SizedBox(width: 10),
                        _summaryCard(
                          "Transaksi",
                          "$totalTransaksi",
                          Icons.receipt_long_outlined,
                          Colors.green.shade600,
                        ),
                        SizedBox(width: 10),
                        _summaryCard(
                          "Stok Rendah",
                          "$stokRendah",
                          Icons.warning_amber_outlined,
                          stokRendah > 0
                              ? Colors.red.shade600
                              : Colors.grey.shade400,
                        ),
                      ],
                    ),

                    // Alert stok rendah
                    if (stokRendah > 0) ...[
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red.shade100),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.red.shade600,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "$stokRendah barang memiliki stok di bawah 10. Segera restok!",
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/barang'),
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                              child: Text(
                                "Lihat",
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    SizedBox(height: 20),
                  ],

                  // ── Menu ────────────────────────────────────────────
                  Text(
                    "Menu",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: menus.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (_, i) => _menuCard(menus[i]),
                  ),
                ],
              ),
            ),
    );
  }
}
