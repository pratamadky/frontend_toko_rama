import 'package:flutter/material.dart';
import 'api_service.dart';

class BobotPage extends StatefulWidget {
  @override
  _BobotPageState createState() => _BobotPageState();
}

class _BobotPageState extends State<BobotPage> with TickerProviderStateMixin {
  final _c1 = TextEditingController(text: "0.35");
  final _c2 = TextEditingController(text: "0.30");
  final _c3 = TextEditingController(text: "0.20");
  final _c4 = TextEditingController(text: "0.15");
  bool _isLoading = false;
  double _total = 1.0;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _loadBobot();
    for (final c in [_c1, _c2, _c3, _c4]) {
      c.addListener(_updateTotal);
    }
  }

  void _updateTotal() {
    final vals = [
      _c1,
      _c2,
      _c3,
      _c4,
    ].map((c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0.0).toList();
    setState(() => _total = vals.fold(0.0, (a, b) => a + b));
  }

  void _loadBobot() async {
    final data = await ApiService().getBobot();
    if (data.isNotEmpty) {
      setState(() {
        _c1.text = data['bobot_c1'].toString();
        _c2.text = data['bobot_c2'].toString();
        _c3.text = data['bobot_c3'].toString();
        _c4.text = data['bobot_c4'].toString();
      });
      _updateTotal();
      _fadeCtrl.forward();
    } else {
      _fadeCtrl.forward();
    }
  }

  void _simpan() async {
    final vals = [
      _c1,
      _c2,
      _c3,
      _c4,
    ].map((c) => double.tryParse(c.text.replaceAll(',', '.'))).toList();

    if (vals.any((v) => v == null)) {
      _showSnackbar("Semua bobot harus berupa angka", isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService().updateBobot({
      'bobot_c1': vals[0]!,
      'bobot_c2': vals[1]!,
      'bobot_c3': vals[2]!,
      'bobot_c4': vals[3]!,
    });
    setState(() => _isLoading = false);

    final isSuccess = result['status'] == 'success';
    _showSnackbar(
      result['message'] ?? (isSuccess ? "Bobot diperbarui" : "Gagal"),
      isError: !isSuccess,
    );
  }

  void _showSnackbar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 18,
            ),
            SizedBox(width: 8),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  bool get _isValid => (_total - 1.0).abs() < 0.001;

  Color get _totalColor {
    if (_isValid) return Colors.green.shade600;
    if ((_total - 1.0).abs() < 0.05) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  // ─── Drawer ───────────────────────────────────────────────────────────────
  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nama.substring(0, nama.length >= 2 ? 2 : 1).toUpperCase();
  }

  Drawer _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blue.shade700),
            accountName: Text(
              ApiService.currentUsername ?? 'Pengguna',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            accountEmail: Text(
              ApiService.currentRole ?? '',
              style: TextStyle(color: Colors.white70),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                _initials(ApiService.currentUsername ?? 'U'),
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 8),
              children: [
                _drawerItem(
                  Icons.inventory_2_outlined,
                  "Daftar Barang",
                  '/barang',
                ),
                _drawerItem(
                  Icons.receipt_long_outlined,
                  "Transaksi",
                  '/transaksi',
                ),
                _drawerItem(
                  Icons.trending_up_outlined,
                  "Peramalan SES",
                  '/peramalan',
                ),
                _drawerItem(Icons.star_outline, "Ranking TOPSIS", '/topsis'),
                _drawerItem(
                  Icons.tune_outlined,
                  "Bobot TOPSIS",
                  '/bobot',
                  isActive: true,
                ),
                Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    Icons.logout_outlined,
                    color: Colors.red.shade600,
                    size: 22,
                  ),
                  title: Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    ApiService().logout();
                    Navigator.pushReplacementNamed(context, '/');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    IconData icon,
    String title,
    String route, {
    bool isActive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? Colors.blue.shade700 : Colors.grey.shade600,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? Colors.blue.shade700 : Colors.grey.shade800,
          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      tileColor: isActive ? Colors.blue.shade50 : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onTap: () => Navigator.pushReplacementNamed(context, route),
    );
  }

  // ─── Kriteria Card ────────────────────────────────────────────────────────
  Widget _buildKriteriaCard({
    required String kode,
    required String label,
    required String deskripsi,
    required String tipe,
    required TextEditingController controller,
    required Color color,
    required IconData icon,
  }) {
    final isBenefit = tipe == 'Benefit';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Icon kriteria ──
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            SizedBox(width: 12),

            // ── Label & deskripsi ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          kode,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isBenefit
                              ? Colors.green.shade50
                              : Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isBenefit
                                ? Colors.green.shade200
                                : Colors.orange.shade200,
                          ),
                        ),
                        child: Text(
                          tipe,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isBenefit
                                ? Colors.green.shade700
                                : Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Text(
                    deskripsi,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12),

            // ── Input bobot ──
            SizedBox(
              width: 72,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: color.withOpacity(0.06),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: color.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: color.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: color, width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          "Bobot TOPSIS",
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade900,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.grey.shade700),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_outlined),
            tooltip: "Logout",
            onPressed: () {
              ApiService().logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
          SizedBox(width: 4),
        ],
      ),
      drawer: _buildDrawer(),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // ── Header info ──────────────────────────────────────────
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade600,
                    size: 18,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Atur bobot tiap kriteria untuk perhitungan TOPSIS. Total semua bobot harus sama dengan 1.0",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // ── Label section ─────────────────────────────────────────
            Padding(
              padding: EdgeInsets.only(left: 2, bottom: 10),
              child: Text(
                "Kriteria Penilaian",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),

            // ── 4 kartu kriteria ──────────────────────────────────────
            _buildKriteriaCard(
              kode: "C1",
              label: "Prediksi SES",
              deskripsi: "Hasil forecast penjualan ke depan",
              tipe: "Benefit",
              controller: _c1,
              color: Colors.blue.shade600,
              icon: Icons.trending_up_outlined,
            ),
            _buildKriteriaCard(
              kode: "C2",
              label: "Rata-rata Jual",
              deskripsi: "Total penjualan aktual bulan ini",
              tipe: "Benefit",
              controller: _c2,
              color: Colors.green.shade600,
              icon: Icons.shopping_bag_outlined,
            ),
            _buildKriteriaCard(
              kode: "C3",
              label: "MAD",
              deskripsi: "Mean Absolute Deviation (error rata-rata)",
              tipe: "Cost",
              controller: _c3,
              color: Colors.orange.shade600,
              icon: Icons.show_chart_outlined,
            ),
            _buildKriteriaCard(
              kode: "C4",
              label: "MSE",
              deskripsi: "Mean Squared Error (error kuadrat)",
              tipe: "Cost",
              controller: _c4,
              color: Colors.purple.shade600,
              icon: Icons.analytics_outlined,
            ),

            SizedBox(height: 16),

            // ── Total bobot indicator ──────────────────────────────────
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _isValid ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isValid ? Colors.green.shade200 : Colors.red.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isValid
                        ? Icons.check_circle_outline
                        : Icons.warning_amber_outlined,
                    color: _totalColor,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total Bobot",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          _isValid
                              ? "✓ Sudah benar (= 1.0)"
                              : "Total saat ini: ${_total.toStringAsFixed(3)} (harus = 1.0)",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _totalColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Visual bar
                  SizedBox(
                    width: 60,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _total.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _totalColor,
                          ),
                        ),
                        Text(
                          "/ 1.00",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ── Tombol simpan ──────────────────────────────────────────
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                icon: _isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(Icons.save_outlined, size: 20),
                label: Text(
                  _isLoading ? "Menyimpan..." : "Simpan Perubahan",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _isValid
                      ? Colors.blue.shade700
                      : Colors.grey.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: (_isLoading || !_isValid) ? null : _simpan,
              ),
            ),

            if (!_isValid) ...[
              SizedBox(height: 8),
              Center(
                child: Text(
                  "Sesuaikan bobot hingga totalnya = 1.0 sebelum menyimpan",
                  style: TextStyle(fontSize: 11, color: Colors.red.shade400),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    for (final c in [_c1, _c2, _c3, _c4]) {
      c.removeListener(_updateTotal);
      c.dispose();
    }
    super.dispose();
  }
}
