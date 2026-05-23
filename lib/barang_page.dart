import 'package:flutter/material.dart';
import 'api_service.dart';

class BarangPage extends StatefulWidget {
  @override
  _BarangPageState createState() => _BarangPageState();
}

class _BarangPageState extends State<BarangPage> {
  List<dynamic> listBarang = [];
  List<dynamic> filteredBarang = [];
  bool isLoading = true;
  final _searchController = TextEditingController();

  // ─── Stats ────────────────────────────────
  int get _totalStok =>
      filteredBarang.fold(0, (sum, item) => sum + (item['jumlah_stok'] as int));
  int get _stokRendah =>
      filteredBarang.where((item) => item['jumlah_stok'] < 10).length;

  @override
  void initState() {
    super.initState();
    _loadBarang();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadBarang() async {
    setState(() => isLoading = true);
    final data = await ApiService().fetchBarang();
    setState(() {
      listBarang = data;
      filteredBarang = data;
      isLoading = false;
    });
  }

  void _onSearch(String query) {
    setState(() {
      filteredBarang = listBarang.where((item) {
        final nama = item['nama_barang'].toString().toLowerCase();
        final kode = item['kode_barang'].toString().toLowerCase();
        return nama.contains(query.toLowerCase()) ||
            kode.contains(query.toLowerCase());
      }).toList();
    });
  }

  // ─── Ambil 2 inisial huruf untuk avatar ──
  String _initials(String nama) {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return nama.substring(0, nama.length >= 2 ? 2 : 1).toUpperCase();
  }

  // ─── DIALOG TAMBAH / EDIT ─────────────────
  void _showFormDialog({Map<String, dynamic>? barang}) {
    final isEdit = barang != null;
    final _kodeController = TextEditingController(
      text: isEdit ? barang['kode_barang'] : '',
    );
    final _namaController = TextEditingController(
      text: isEdit ? barang['nama_barang'] : '',
    );
    final _stokController = TextEditingController(
      text: isEdit ? barang['jumlah_stok'].toString() : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              isEdit ? Icons.edit_outlined : Icons.add_box_outlined,
              color: Colors.blue.shade700,
            ),
            SizedBox(width: 8),
            Text(
              isEdit ? "Edit Barang" : "Tambah Barang",
              style: TextStyle(fontSize: 17),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(
                controller: _kodeController,
                label: "Kode Barang",
                hint: "Contoh: KLG-011",
                icon: Icons.qr_code_outlined,
                enabled: !isEdit,
              ),
              SizedBox(height: 12),
              _buildTextField(
                controller: _namaController,
                label: "Nama Barang",
                icon: Icons.inventory_2_outlined,
              ),
              SizedBox(height: 12),
              _buildTextField(
                controller: _stokController,
                label: "Jumlah Stok",
                icon: Icons.numbers_outlined,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Batal", style: TextStyle(color: Colors.grey.shade600)),
          ),
          FilledButton.icon(
            icon: Icon(isEdit ? Icons.save_outlined : Icons.add, size: 18),
            label: Text(isEdit ? "Simpan" : "Tambah"),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              if (_kodeController.text.isEmpty ||
                  _namaController.text.isEmpty ||
                  _stokController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text("Semua field harus diisi"),
                      ],
                    ),
                    backgroundColor: Colors.orange.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
                return;
              }

              Navigator.pop(ctx);
              final result = isEdit
                  ? await ApiService().editBarang(
                      kode: _kodeController.text,
                      nama: _namaController.text,
                      stok: int.parse(_stokController.text),
                    )
                  : await ApiService().tambahBarang(
                      kode: _kodeController.text,
                      nama: _namaController.text,
                      stok: int.parse(_stokController.text),
                    );

              final isSuccess = result['status'] == 'success';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(
                        isSuccess
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(result['message'] ?? "Berhasil"),
                    ],
                  ),
                  backgroundColor: isSuccess
                      ? Colors.green.shade600
                      : Colors.red.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
              if (isSuccess) _loadBarang();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: !enabled,
        fillColor: enabled ? null : Colors.grey.shade100,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  // ─── DIALOG KONFIRMASI HAPUS ──────────────
  void _konfirmasiHapus(String kode, String nama) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.red.shade700,
                size: 22,
              ),
            ),
            SizedBox(width: 10),
            Text("Hapus Barang", style: TextStyle(fontSize: 17)),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
              height: 1.5,
            ),
            children: [
              TextSpan(text: "Yakin ingin menghapus "),
              TextSpan(
                text: '"$nama"',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade900,
                ),
              ),
              TextSpan(text: "?\nTindakan ini tidak dapat dibatalkan."),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Batal", style: TextStyle(color: Colors.grey.shade600)),
          ),
          FilledButton.icon(
            icon: Icon(Icons.delete_outline, size: 18),
            label: Text("Hapus"),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await ApiService().hapusBarang(kode);
              final isSuccess = result['status'] == 'success';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(
                        isSuccess
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        color: Colors.white,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(result['message'] ?? "Berhasil dihapus"),
                    ],
                  ),
                  backgroundColor: isSuccess
                      ? Colors.green.shade600
                      : Colors.red.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
              if (isSuccess) _loadBarang();
            },
          ),
        ],
      ),
    );
  }

  // ─── DRAWER ───────────────────────────────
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
                  isActive: true,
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

  // ─── STAT CARD ────────────────────────────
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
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
    final role = ApiService.currentRole;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          "Daftar Barang",
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade900,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.grey.shade700),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_outlined),
            onPressed: _loadBarang,
            tooltip: "Refresh",
          ),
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
      floatingActionButton: role == 'admin'
          ? FloatingActionButton.extended(
              onPressed: () => _showFormDialog(),
              icon: Icon(Icons.add),
              label: Text("Tambah"),
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              elevation: 2,
            )
          : null,
      body: Column(
        children: [
          // ── Search bar ───────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: "Cari nama atau kode barang...",
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: Icon(
                  Icons.search_outlined,
                  color: Colors.grey.shade400,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.grey.shade500,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _onSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.blue.shade400,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // ── Stat cards ───────────────────
          if (!isLoading)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  _buildStatCard(
                    "Barang",
                    "${filteredBarang.length}",
                    Icons.inventory_2_outlined,
                    Colors.blue.shade600,
                  ),
                  SizedBox(width: 8),
                  _buildStatCard(
                    "Total Stok",
                    "$_totalStok",
                    Icons.layers_outlined,
                    Colors.teal.shade600,
                  ),
                  SizedBox(width: 8),
                  _buildStatCard(
                    "Stok Rendah",
                    "$_stokRendah",
                    Icons.warning_amber_outlined,
                    _stokRendah > 0
                        ? Colors.red.shade600
                        : Colors.grey.shade500,
                  ),
                ],
              ),
            ),

          SizedBox(height: 8),

          // ── List ─────────────────────────
          Expanded(
            child: isLoading
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(strokeWidth: 2.5),
                        SizedBox(height: 12),
                        Text(
                          "Memuat data...",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredBarang.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_outlined,
                          size: 48,
                          color: Colors.grey.shade300,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "Tidak ada barang ditemukan",
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filteredBarang.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filteredBarang[index];
                      final stok = item['jumlah_stok'] as int;
                      final isLow = stok < 10;

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isLow
                                ? Colors.red.shade100
                                : Colors.grey.shade100,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.blue.shade50,
                            child: Text(
                              _initials(item['nama_barang']),
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          title: Text(
                            item['nama_barang'],
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Text(
                              item['kode_barang'],
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Stok badge
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isLow
                                      ? Colors.red.shade50
                                      : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isLow
                                        ? Colors.red.shade200
                                        : Colors.green.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isLow) ...[
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        size: 12,
                                        color: Colors.red.shade600,
                                      ),
                                      SizedBox(width: 3),
                                    ],
                                    Text(
                                      "$stok",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isLow
                                            ? Colors.red.shade700
                                            : Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Tombol edit & hapus (admin only)
                              if (role == 'admin') ...[
                                SizedBox(width: 4),
                                IconButton(
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: Colors.orange.shade600,
                                  ),
                                  tooltip: "Edit",
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      _showFormDialog(barang: item),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: Colors.red.shade500,
                                  ),
                                  tooltip: "Hapus",
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _konfirmasiHapus(
                                    item['kode_barang'],
                                    item['nama_barang'],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
