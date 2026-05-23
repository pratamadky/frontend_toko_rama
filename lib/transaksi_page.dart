import 'package:flutter/material.dart';
import 'api_service.dart';

class TransaksiPage extends StatefulWidget {
  @override
  _TransaksiPageState createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  List<dynamic> listBarang = [];
  List<dynamic> listTransaksi = [];
  String? selectedKode;
  final _jumlahController = TextEditingController();
  final _tanggalController = TextEditingController();
  bool _isLoading = false;
  bool _isLoadingTransaksi = false;

  @override
  void initState() {
    super.initState();
    _tanggalController.text = DateTime.now().toString().substring(0, 10);
    _loadBarang();
    _loadTransaksi();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  void _loadBarang() async {
    final data = await ApiService().fetchBarang();
    setState(() => listBarang = data);
  }

  void _loadTransaksi() async {
    setState(() => _isLoadingTransaksi = true);
    final data = await ApiService().fetchTransaksi();
    setState(() {
      listTransaksi = data;
      _isLoadingTransaksi = false;
    });
  }

  void _simpan() async {
    if (selectedKode == null || _jumlahController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Pilih barang dan isi jumlah terjual"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final jumlah = int.tryParse(_jumlahController.text);
    if (jumlah == null || jumlah <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Jumlah harus berupa angka lebih dari 0"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService().tambahTransaksi(
      kodeBarang: selectedKode!,
      jumlah: jumlah,
      tanggal: _tanggalController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? "Transaksi disimpan"),
        backgroundColor: result['status'] == 'success'
            ? Colors.green
            : Colors.red,
      ),
    );

    if (result['status'] == 'success') {
      _jumlahController.clear();
      setState(() => selectedKode = null);
      _loadTransaksi(); // refresh riwayat
    }
  }

  // ─── DRAWER ───────────────────────────────
  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade700, Colors.blue.shade400],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.blue),
                ),
                SizedBox(height: 8),
                Text(
                  ApiService.currentUsername ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "ADMIN",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard, color: Colors.blue),
            title: Text("Dashboard"),
            onTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
          ),
          ListTile(
            leading: Icon(Icons.inventory, color: Colors.blue),
            title: Text("Daftar Barang"),
            onTap: () => Navigator.pushReplacementNamed(context, '/barang'),
          ),
          ListTile(
            leading: Icon(Icons.receipt, color: Colors.green),
            title: Text("Transaksi"),
            selected: true,
            selectedTileColor: Colors.blue.shade50,
            onTap: () => Navigator.pushReplacementNamed(context, '/transaksi'),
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
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade700,
        title: Text("Input Transaksi", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadTransaksi,
            tooltip: "Refresh Riwayat",
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          // ── Form Input ─────────────────────
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.add_shopping_cart, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      "Form Transaksi Baru",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Divider(height: 20),

                // Dropdown Barang
                DropdownButtonFormField<String>(
                  value: selectedKode,
                  decoration: InputDecoration(
                    labelText: "Pilih Barang",
                    prefixIcon: Icon(Icons.inventory_2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  items: listBarang.map<DropdownMenuItem<String>>((item) {
                    return DropdownMenuItem(
                      value: item['kode_barang'],
                      child: Text(
                        "${item['nama_barang']} (Stok: ${item['jumlah_stok']})",
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedKode = val),
                ),
                SizedBox(height: 12),

                // Jumlah Terjual
                TextField(
                  controller: _jumlahController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Jumlah Terjual",
                    prefixIcon: Icon(Icons.numbers),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                ),
                SizedBox(height: 12),

                // Tanggal
                TextField(
                  controller: _tanggalController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "Tanggal Penjualan",
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      _tanggalController.text = picked.toString().substring(
                        0,
                        10,
                      );
                    }
                  },
                ),
                SizedBox(height: 16),

                // Tombol Simpan
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isLoading ? null : _simpan,
                    icon: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(Icons.save, color: Colors.white),
                    label: Text(
                      _isLoading ? "Menyimpan..." : "Simpan Transaksi",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Riwayat Transaksi ──────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.history, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  "Riwayat Transaksi",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),

          Expanded(
            child: _isLoadingTransaksi
                ? Center(child: CircularProgressIndicator())
                : listTransaksi.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 48,
                          color: Colors.grey.shade300,
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Belum ada transaksi",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: listTransaksi.length,
                    itemBuilder: (context, index) {
                      final item = listTransaksi[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.shopping_bag,
                              color: Colors.green,
                            ),
                          ),
                          title: Text(
                            item['nama_barang'],
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            item['tanggal_penjualan'].toString(),
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          trailing: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${item['jumlah_terjual']} pcs",
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
