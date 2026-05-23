import 'package:flutter/material.dart';
import 'api_service.dart';

class TopsisPage extends StatefulWidget {
  @override
  _TopsisPageState createState() => _TopsisPageState();
}

class _TopsisPageState extends State<TopsisPage> {
  List<dynamic> dataTopsis = [];
  bool isLoading = false;
  bool _hasHitung = false;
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

  // ─── Safe parse double (fix crash jika API return String) ────────────────
  double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is double) return val;
    if (val is int) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  void _hitung() async {
    setState(() {
      isLoading = true;
      _hasHitung = true;
    });
    try {
      final hasil = await ApiService().getTopsisRanking(selectedBulan);
      setState(() {
        dataTopsis = hasil;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(child: Text("$e")),
            ],
          ),
          backgroundColor: Colors.red.shade600,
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
      });
    }
  }

  // ─── Warna berdasarkan nilai CI ───────────────────────────────────────────
  Color _badgeColor(double val) {
    if (val >= 0.7) return Colors.green.shade600;
    if (val >= 0.4) return Colors.orange.shade600;
    return Colors.red.shade500;
  }

  Color _badgeBg(double val) {
    if (val >= 0.7) return Colors.green.shade50;
    if (val >= 0.4) return Colors.orange.shade50;
    return Colors.red.shade50;
  }

  Color _badgeBorder(double val) {
    if (val >= 0.7) return Colors.green.shade200;
    if (val >= 0.4) return Colors.orange.shade200;
    return Colors.red.shade200;
  }

  String _prioritasLabel(double val) {
    if (val >= 0.7) return 'Prioritas Tinggi';
    if (val >= 0.4) return 'Prioritas Sedang';
    return 'Prioritas Rendah';
  }

  // ─── Drawer ──────────────────────────────────────────────────────────────
  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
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
                ),
                _buildDrawerItem(
                  Icons.star_outline,
                  "Ranking TOPSIS",
                  '/topsis',
                  isActive: true,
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

  // ─── Medali rank 1-3 ─────────────────────────────────────────────────────
  Widget _rankBadge(int rank) {
    final medals = {
      1: {'color': Color(0xFFFFD700), 'icon': Icons.emoji_events_rounded},
      2: {'color': Color(0xFFB0BEC5), 'icon': Icons.emoji_events_rounded},
      3: {'color': Color(0xFFFF8C42), 'icon': Icons.emoji_events_rounded},
    };
    if (medals.containsKey(rank)) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (medals[rank]!['color'] as Color).withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(
          medals[rank]!['icon'] as IconData,
          color: medals[rank]!['color'] as Color,
          size: 22,
        ),
      );
    }
    return CircleAvatar(
      radius: 20,
      backgroundColor: Colors.blue.shade50,
      child: Text(
        '$rank',
        style: TextStyle(
          color: Colors.blue.shade700,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }

  // ─── Item card ────────────────────────────────────────────────────────────
  Widget _buildItemCard(dynamic item) {
    final rank = item['ranking'] is int
        ? item['ranking'] as int
        : int.tryParse(item['ranking'].toString()) ?? 0;
    final ci = _toDouble(item['nilai_ci']);
    final c1 = _toDouble(item['nilai_c1']);
    final c2 = _toDouble(item['nilai_c2']);

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          children: [
            _rankBadge(rank),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama_barang'] ?? '-',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      _metricChip(
                        'C1',
                        c1.toStringAsFixed(3),
                        Colors.blue.shade700,
                      ),
                      SizedBox(width: 6),
                      _metricChip(
                        'C2',
                        c2.toStringAsFixed(3),
                        Colors.purple.shade600,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _badgeBg(ci),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _badgeBorder(ci)),
                  ),
                  child: Text(
                    ci.toStringAsFixed(4),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _badgeColor(ci),
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _prioritasLabel(ci),
                  style: TextStyle(fontSize: 10, color: _badgeColor(ci)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricChip(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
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
          "Ranking TOPSIS",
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
          // ── Filter bulan ────────────────────────────────────────────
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
                        onChanged: (v) => selectedBulan = v,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    icon: Icon(Icons.calculate_outlined, size: 18),
                    label: Text("Hitung"),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isLoading ? null : _hitung,
                  ),
                ),
              ],
            ),
          ),

          // ── Legenda ─────────────────────────────────────────────────
          if (dataTopsis.isNotEmpty)
            Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  _legendDot(Colors.green.shade600, '≥ 0.7 Tinggi'),
                  SizedBox(width: 14),
                  _legendDot(Colors.orange.shade600, '≥ 0.4 Sedang'),
                  SizedBox(width: 14),
                  _legendDot(Colors.red.shade500, '< 0.4 Rendah'),
                ],
              ),
            ),

          // ── Body ────────────────────────────────────────────────────
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(strokeWidth: 2.5),
                        SizedBox(height: 12),
                        Text(
                          "Menghitung ranking...",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : !_hasHitung
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.leaderboard_outlined,
                          size: 52,
                          color: Colors.grey.shade300,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Tekan Hitung untuk melihat ranking",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Pilih bulan terlebih dahulu",
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  )
                : dataTopsis.isEmpty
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
                          "Tidak ada data untuk bulan ini",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: dataTopsis.length,
                    itemBuilder: (_, i) => _buildItemCard(dataTopsis[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
