// laporan_page.dart
import 'package:flutter/material.dart';
import 'api_service.dart';

class LaporanPage extends StatefulWidget {
  @override
  _LaporanPageState createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  List<dynamic> listTransaksi = [];
  List<dynamic> filteredTransaksi = [];
  bool isLoading = true;

  // Filter
  String? selectedBulan;
  String? selectedTahun;

  final List<String> bulanList = [
    '01',
    '02',
    '03',
    '04',
    '05',
    '06',
    '07',
    '08',
    '09',
    '10',
    '11',
    '12',
  ];

  final List<String> bulanNama = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final List<String> tahunList = ['2024', '2025', '2026', '2027'];

  @override
  void initState() {
    super.initState();
    // Default filter bulan & tahun sekarang
    final now = DateTime.now();
    selectedBulan = now.month.toString().padLeft(2, '0');
    selectedTahun = now.year.toString();
    _loadData();
  }

  void _loadData() async {
    setState(() => isLoading = true);
    final data = await ApiService().fetchTransaksi();
    setState(() {
      listTransaksi = data;
      isLoading = false;
    });
    _applyFilter();
  }

  void _applyFilter() {
    setState(() {
      filteredTransaksi = listTransaksi.where((item) {
        final tanggal = item['tanggal_penjualan'].toString();
        // format: YYYY-MM-DD
        final itemTahun = tanggal.substring(0, 4);
        final itemBulan = tanggal.substring(5, 7);
        final cocokTahun = selectedTahun == null || itemTahun == selectedTahun;
        final cocokBulan = selectedBulan == null || itemBulan == selectedBulan;
        return cocokTahun && cocokBulan;
      }).toList();
    });
  }

  // Total jumlah terjual
  int get totalTerjual => filteredTransaksi.fold(
    0,
    (sum, item) => sum + (item['jumlah_terjual'] as int),
  );

  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              "Menu Owner\n${ApiService.currentUsername ?? ''}",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text("Dashboard"),
            onTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
          ),
          ListTile(
            leading: Icon(Icons.bar_chart),
            title: Text("Laporan Transaksi"),
            onTap: () => Navigator.pushReplacementNamed(context, '/laporan'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              ApiService().logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Laporan Transaksi"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: _loadData,
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ── Filter Bulan & Tahun ──────────────
                Container(
                  padding: EdgeInsets.all(12),
                  color: Colors.blue.shade50,
                  child: Row(
                    children: [
                      // Dropdown Bulan
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedBulan,
                          decoration: InputDecoration(
                            labelText: "Bulan",
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: List.generate(12, (i) {
                            return DropdownMenuItem(
                              value: bulanList[i],
                              child: Text(bulanNama[i]),
                            );
                          }),
                          onChanged: (val) {
                            setState(() => selectedBulan = val);
                            _applyFilter();
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      // Dropdown Tahun
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedTahun,
                          decoration: InputDecoration(
                            labelText: "Tahun",
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: tahunList
                              .map(
                                (t) =>
                                    DropdownMenuItem(value: t, child: Text(t)),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => selectedTahun = val);
                            _applyFilter();
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      // Tombol Reset Filter
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedBulan = null;
                            selectedTahun = null;
                          });
                          _applyFilter();
                        },
                        child: Text("Semua"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Ringkasan ─────────────────────────
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Transaksi: ${filteredTransaksi.length}",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "Total Terjual: $totalTerjual pcs",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(height: 1),

                // ── Tabel Data ────────────────────────
                Expanded(
                  child: filteredTransaksi.isEmpty
                      ? Center(
                          child: Text("Tidak ada transaksi pada periode ini"),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.all(16),
                            child: DataTable(
                              headingRowColor: MaterialStateProperty.all(
                                Colors.blue.shade100,
                              ),
                              columns: [
                                DataColumn(label: Text("No")),
                                DataColumn(label: Text("Tanggal")),
                                DataColumn(label: Text("Kode Barang")),
                                DataColumn(label: Text("Nama Barang")),
                                DataColumn(label: Text("Jumlah Terjual")),
                              ],
                              rows: List.generate(filteredTransaksi.length, (
                                index,
                              ) {
                                final item = filteredTransaksi[index];
                                return DataRow(
                                  cells: [
                                    DataCell(Text("${index + 1}")),
                                    DataCell(
                                      Text(
                                        item['tanggal_penjualan'].toString(),
                                      ),
                                    ),
                                    DataCell(Text(item['kode_barang'])),
                                    DataCell(Text(item['nama_barang'])),
                                    DataCell(
                                      Text(item['jumlah_terjual'].toString()),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
