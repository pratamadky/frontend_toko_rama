// laporan_ses_page.dart
import 'package:flutter/material.dart';
import 'api_service.dart';

class LaporanSesPage extends StatefulWidget {
  @override
  _LaporanSesPageState createState() => _LaporanSesPageState();
}

class _LaporanSesPageState extends State<LaporanSesPage> {
  List<dynamic> listBarang = [];
  Map<String, dynamic>? laporanData;
  String? selectedKode;
  bool isLoadingBarang = true;
  bool isLoadingLaporan = false;

  @override
  void initState() {
    super.initState();
    _loadBarang();
  }

  void _loadBarang() async {
    final data = await ApiService().fetchBarang();
    setState(() {
      listBarang = data;
      isLoadingBarang = false;
    });
  }

  void _loadLaporan(String kode) async {
    setState(() {
      isLoadingLaporan = true;
      laporanData = null;
    });
    final data = await ApiService().fetchLaporanSes(kode);
    setState(() {
      laporanData = data;
      isLoadingLaporan = false;
    });
  }

  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              "Menu\n${ApiService.currentUsername ?? ''}",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text("Dashboard"),
            onTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
          ),
          ListTile(
            leading: Icon(Icons.trending_up),
            title: Text("Peramalan SES"),
            onTap: () => Navigator.pushReplacementNamed(context, '/peramalan'),
          ),
          ListTile(
            leading: Icon(Icons.analytics),
            title: Text("Laporan SES per Item"),
            onTap: () =>
                Navigator.pushReplacementNamed(context, '/laporan_ses'),
          ),
          ListTile(
            leading: Icon(Icons.star),
            title: Text("Ranking TOPSIS"),
            onTap: () => Navigator.pushReplacementNamed(context, '/topsis'),
          ),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text("Bobot TOPSIS"),
            onTap: () => Navigator.pushReplacementNamed(context, '/bobot'),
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
      appBar: AppBar(title: Text("Laporan SES per Item")),
      drawer: _buildDrawer(),
      body: isLoadingBarang
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ── Pilih Barang ──────────────────────
                Container(
                  padding: EdgeInsets.all(16),
                  color: Colors.blue.shade50,
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedKode,
                          decoration: InputDecoration(
                            labelText: "Pilih Barang",
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: listBarang
                              .map<DropdownMenuItem<String>>(
                                (item) => DropdownMenuItem(
                                  value: item['kode_barang'],
                                  child: Text(
                                    "${item['kode_barang']} - ${item['nama_barang']}",
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => selectedKode = val);
                            if (val != null) _loadLaporan(val);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Isi Laporan ───────────────────────
                Expanded(
                  child: isLoadingLaporan
                      ? Center(child: CircularProgressIndicator())
                      : laporanData == null
                      ? Center(
                          child: Text(
                            "Pilih barang untuk melihat laporan SES",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Info Barang
                              _infoCard(),
                              SizedBox(height: 16),

                              // Tabel Detail
                              Text(
                                "Detail per Bulan",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              _tabelDetail(),
                            ],
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _infoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            laporanData!['nama_barang'],
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            laporanData!['kode_barang'],
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _statItem(
                  "Alpha",
                  laporanData!['alpha'].toString(),
                  Colors.white,
                ),
              ),
              Expanded(
                child: _statItem(
                  "Rata-rata MAD",
                  laporanData!['avg_mad'].toString(),
                  Colors.yellow.shade200,
                ),
              ),
              Expanded(
                child: _statItem(
                  "Rata-rata MSE",
                  laporanData!['avg_mse'].toString(),
                  Colors.orange.shade200,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white60, fontSize: 11)),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _tabelDetail() {
    final detail = laporanData!['detail'] as List<dynamic>;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(Colors.blue.shade100),
        columns: [
          DataColumn(label: Text("Bulan")),
          DataColumn(label: Text("Aktual")),
          DataColumn(label: Text("Forecast")),
          DataColumn(label: Text("MAD")),
          DataColumn(label: Text("MSE")),
        ],
        rows: detail
            .map(
              (item) => DataRow(
                cells: [
                  DataCell(Text(item['bulan'])),
                  DataCell(Text(item['aktual'].toString())),
                  DataCell(Text(item['forecast'].toString())),
                  DataCell(Text(item['mad'].toString())),
                  DataCell(Text(item['mse'].toString())),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
