import 'package:flutter/material.dart';
import 'api_service.dart';

class PeramalanPage extends StatefulWidget {
  @override
  _PeramalanPageState createState() => _PeramalanPageState();
}

class _PeramalanPageState extends State<PeramalanPage> {
  List<dynamic> dataSes = [];
  bool isLoading = false;
  bool isHitung = false;
  String selectedBulan = DateTime.now().toString().substring(0, 7);
  late TextEditingController _bulanController;

  @override
  void initState() {
    super.initState();
    _bulanController = TextEditingController(text: selectedBulan);
  }

  @override
  void dispose() {
    _bulanController.dispose();
    super.dispose();
  }

  // ─── Hitung SES lalu tampilkan ────────────────────────────────────────────
  void _hitungDanTampilkan() async {
    setState(() {
      isLoading = true;
      isHitung = true;
    });

    // Langkah 1: Hitung & simpan SES ke database
    final hasil = await ApiService().hitungPeramalan(selectedBulan);

    if (hasil['status'] == 'error') {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(child: Text(hasil['message'] ?? 'Gagal menghitung')),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    // Langkah 2: Ambil hasil dari database
    final data = await ApiService().fetchPeramalan(selectedBulan);
    setState(() {
      dataSes = data;
      isLoading = false;
    });

    if (mounted && data.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text("Peramalan ${data.length} barang berhasil dihitung"),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Future<void> _pickBulan() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse('$selectedBulan-01') ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      helpText: "Pilih Bulan",
      fieldLabelText: "Bulan",
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: Colors.blue.shade700,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final bulan = '${picked.year}-${picked.month.toString().padLeft(2, '0')}';
      setState(() {
        selectedBulan = bulan;
        _bulanController.text = bulan;
        dataSes = []; // reset saat bulan berubah
        isHitung = false;
      });
    }
  }

  // ─── Stat summary ─────────────────────────────────────────────────────────
  double get _avgMad {
    if (dataSes.isEmpty) return 0;
    final sum = dataSes.fold<double>(
      0,
      (s, i) => s + (double.tryParse(i['mad'].toString()) ?? 0),
    );
    return sum / dataSes.length;
  }

  double get _avgMse {
    if (dataSes.isEmpty) return 0;
    final sum = dataSes.fold<double>(
      0,
      (s, i) => s + (double.tryParse(i['mse'].toString()) ?? 0),
    );
    return sum / dataSes.length;
  }

  double get _totalForecast {
    if (dataSes.isEmpty) return 0;
    return dataSes.fold<double>(
      0,
      (s, i) => s + (double.tryParse(i['forecast'].toString()) ?? 0),
    );
  }

  // ─── Drawer ──────────────────────────────────────────────────────────────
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
                _buildDrawerItem(
                  Icons.inventory_2_outlined,
                  "Daftar Barang",
                  '/barang',
                ),
                _buildDrawerItem(
                  Icons.receipt_long_outlined,
                  "Transaksi",
                  '/transaksi',
                ),
                _buildDrawerItem(
                  Icons.trending_up_outlined,
                  "Peramalan SES",
                  '/peramalan',
                  isActive: true,
                ),
                _buildDrawerItem(
                  Icons.star_outline,
                  "Ranking TOPSIS",
                  '/topsis',
                ),
                _buildDrawerItem(Icons.tune_outlined, "Bobot TOPSIS", '/bobot'),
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

  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nama.substring(0, nama.length >= 2 ? 2 : 1).toUpperCase();
  }

  Widget _buildDrawerItem(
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

  // ─── Stat card ────────────────────────────────────────────────────────────
  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Row card tiap barang ─────────────────────────────────────────────────
  Widget _buildItemCard(dynamic item, int index) {
    final aktual = double.tryParse(item['aktual'].toString()) ?? 0;
    final forecast = double.tryParse(item['forecast'].toString()) ?? 0;
    final mad = double.tryParse(item['mad'].toString()) ?? 0;
    final mse = double.tryParse(item['mse'].toString()) ?? 0;
    final alpha = double.tryParse(item['alpha']?.toString() ?? '0') ?? 0;
    final selisih = forecast - aktual;
    final isUp = selisih >= 0;

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.blue.shade50,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama_barang'] ?? '-',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          Text(
                            item['kode_barang'],
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.indigo.shade50,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'α=${alpha.toStringAsFixed(1)}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.indigo.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isUp ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isUp ? Colors.green.shade200 : Colors.red.shade200,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isUp
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 14,
                        color: isUp
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                      SizedBox(width: 3),
                      Text(
                        '${isUp ? '+' : ''}${selisih.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isUp
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey.shade100),
            SizedBox(height: 10),
            Row(
              children: [
                _buildMetric(
                  "Aktual",
                  aktual.toStringAsFixed(0),
                  Colors.grey.shade700,
                ),
                _buildMetric(
                  "Forecast",
                  forecast.toStringAsFixed(1),
                  Colors.blue.shade700,
                ),
                _buildMetric(
                  "MAD",
                  mad.toStringAsFixed(2),
                  Colors.orange.shade700,
                ),
                _buildMetric(
                  "MSE",
                  mse.toStringAsFixed(2),
                  Colors.purple.shade700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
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
          "Peramalan SES",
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
      body: Column(
        children: [
          // ── Filter bulan + tombol Hitung ──────────────────────────────
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _pickBulan,
                    child: AbsorbPointer(
                      child: TextField(
                        controller: _bulanController,
                        decoration: InputDecoration(
                          labelText: "Bulan",
                          hintText: "YYYY-MM",
                          prefixIcon: Icon(
                            Icons.calendar_month_outlined,
                            color: Colors.grey.shade400,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.blue.shade400,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    icon: Icon(
                      isLoading
                          ? Icons.hourglass_top_outlined
                          : Icons.calculate_outlined,
                      size: 18,
                    ),
                    label: Text(isLoading ? "Menghitung..." : "Hitung"),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isLoading ? null : _hitungDanTampilkan,
                  ),
                ),
              ],
            ),
          ),

          // ── Info banner ───────────────────────────────────────────────
          if (!isHitung)
            Container(
              margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade600,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Tekan Hitung untuk menjalankan algoritma SES dan melihat hasil peramalan.",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ── Body ─────────────────────────────────────────────────────
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(strokeWidth: 2.5),
                        SizedBox(height: 12),
                        Text(
                          "Menghitung peramalan SES...",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Mohon tunggu sebentar",
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : !isHitung
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bar_chart_outlined,
                          size: 52,
                          color: Colors.grey.shade300,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Pilih bulan lalu tekan Hitung",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : dataSes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_outlined,
                          size: 52,
                          color: Colors.grey.shade300,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Tidak ada data transaksi untuk bulan ini",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Pastikan ada transaksi sebelum bulan yang dipilih",
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      Row(
                        children: [
                          _buildStatCard(
                            "Total Forecast",
                            _totalForecast.toStringAsFixed(0),
                            Icons.trending_up_outlined,
                            Colors.blue.shade600,
                          ),
                          SizedBox(width: 8),
                          _buildStatCard(
                            "Rata-rata MAD",
                            _avgMad.toStringAsFixed(2),
                            Icons.show_chart_outlined,
                            Colors.orange.shade600,
                          ),
                          SizedBox(width: 8),
                          _buildStatCard(
                            "Rata-rata MSE",
                            _avgMse.toStringAsFixed(2),
                            Icons.analytics_outlined,
                            Colors.purple.shade600,
                          ),
                        ],
                      ),
                      SizedBox(height: 14),
                      Padding(
                        padding: EdgeInsets.only(bottom: 8, left: 2),
                        child: Text(
                          "${dataSes.length} barang · bulan $selectedBulan",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      ...dataSes.asMap().entries.map(
                        (e) => _buildItemCard(e.value, e.key),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
