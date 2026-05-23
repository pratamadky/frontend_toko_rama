// api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      "https://backend-toko-rama-production.up.railway.app";
  static const Duration _timeout = Duration(seconds: 15);

  static String? currentRole;
  static String? currentUsername;
  static int? currentId;

  // ─────────────────────────────────────────
  // 1. LOGIN
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> login(String user, String pass) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/login"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "username": user.trim(),
              "password": pass.trim(),
            }),
          )
          .timeout(_timeout);

      final decoded = jsonDecode(res.body);

      if (res.statusCode == 200) {
        currentRole = decoded['role'];
        currentUsername = decoded['username'];
        currentId = decoded['id'];
        return decoded;
      } else {
        return {
          'status': 'error',
          'message': decoded['detail'] ?? 'Username atau Password salah',
        };
      }
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 2. LOGOUT
  // ─────────────────────────────────────────
  void logout() {
    currentRole = null;
    currentUsername = null;
    currentId = null;
  }

  // ─────────────────────────────────────────
  // 3. AMBIL DAFTAR BARANG
  // ─────────────────────────────────────────
  Future<List<dynamic>> fetchBarang() async {
    try {
      final res = await http
          .get(Uri.parse("$baseUrl/barang"))
          .timeout(_timeout);
      if (res.statusCode == 200) return jsonDecode(res.body);
      return [];
    } on Exception catch (e) {
      print("Error fetchBarang: $e");
      return [];
    }
  }

  // ─────────────────────────────────────────
  // 4. TAMBAH BARANG
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> tambahBarang({
    required String kode,
    required String nama,
    required int stok,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/barang"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "kode_barang": kode,
              "nama_barang": nama,
              "jumlah_stok": stok,
            }),
          )
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal tambah barang: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 5. EDIT BARANG
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> editBarang({
    required String kode,
    required String nama,
    required int stok,
  }) async {
    try {
      final res = await http
          .put(
            Uri.parse("$baseUrl/barang/$kode"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"nama_barang": nama, "jumlah_stok": stok}),
          )
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal edit barang: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 6. HAPUS BARANG
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> hapusBarang(String kode) async {
    try {
      final res = await http
          .delete(Uri.parse("$baseUrl/barang/$kode"))
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal hapus barang: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 7. HITUNG PERAMALAN SES (BARU)
  //    Panggil ini sebelum fetchPeramalan dan getTopsisRanking
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> hitungPeramalan(String bulan) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/peramalan/hitung?bulan=$bulan"),
            headers: {"Content-Type": "application/json"},
          )
          .timeout(const Duration(seconds: 30)); // lebih lama karena komputasi
      final decoded = jsonDecode(res.body);
      if (res.statusCode == 200) return decoded;
      return {
        'status': 'error',
        'message': decoded['detail'] ?? 'Gagal menghitung peramalan',
      };
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Error hitung peramalan: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 8. AMBIL HASIL PERAMALAN SES
  // ─────────────────────────────────────────
  Future<List<dynamic>> fetchPeramalan(String bulan) async {
    try {
      final res = await http
          .get(Uri.parse("$baseUrl/peramalan?bulan=$bulan"))
          .timeout(_timeout);
      if (res.statusCode == 200) return jsonDecode(res.body);
      return [];
    } on Exception catch (e) {
      print("Error fetchPeramalan: $e");
      return [];
    }
  }

  // LAPORAN SES PER ITEM
  Future<Map<String, dynamic>> fetchLaporanSes(String kodeBarang) async {
    try {
      final res = await http
          .get(Uri.parse("$baseUrl/peramalan/laporan?kode_barang=$kodeBarang"))
          .timeout(_timeout);
      if (res.statusCode == 200) return jsonDecode(res.body);
      final err = jsonDecode(res.body);
      return {
        'status': 'error',
        'message': err['detail'] ?? 'Gagal ambil laporan',
      };
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Error: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 9. HITUNG TOPSIS
  // ─────────────────────────────────────────
  Future<List<dynamic>> getTopsisRanking(String bulan) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/topsis/hitung?bulan=$bulan"),
            headers: {"Content-Type": "application/json"},
          )
          .timeout(_timeout);

      final decoded = jsonDecode(res.body);

      if (res.statusCode == 200) return decoded;
      throw Exception(decoded['detail'] ?? "Gagal memuat ranking TOPSIS");
    } on Exception catch (e) {
      throw Exception("Error TOPSIS: $e");
    }
  }

  // ─────────────────────────────────────────
  // 10. AMBIL BOBOT AKTIF
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> getBobot() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/bobot")).timeout(_timeout);
      if (res.statusCode == 200) return jsonDecode(res.body);
      return {};
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal ambil bobot: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 11. UPDATE BOBOT
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> updateBobot(Map<String, double> data) async {
    try {
      final total = data.values.fold(0.0, (sum, v) => sum + v);
      if ((total - 1.0).abs() > 0.001) {
        return {
          'status': 'error',
          'message':
              'Total bobot harus = 1.0 (sekarang ${total.toStringAsFixed(2)})',
        };
      }

      final res = await http
          .post(
            Uri.parse("$baseUrl/bobot/update"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(data),
          )
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal update bobot: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 12. TAMBAH TRANSAKSI
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> tambahTransaksi({
    required String kodeBarang,
    required int jumlah,
    required String tanggal,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse("$baseUrl/transaksi"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "kode_barang": kodeBarang,
              "jumlah_terjual": jumlah,
              "tanggal_penjualan": tanggal,
              "id_admin": currentId,
            }),
          )
          .timeout(_timeout);
      return jsonDecode(res.body);
    } on Exception catch (e) {
      return {'status': 'error', 'message': 'Gagal simpan transaksi: $e'};
    }
  }

  // ─────────────────────────────────────────
  // 13. AMBIL SEMUA TRANSAKSI
  // ─────────────────────────────────────────
  Future<List<dynamic>> fetchTransaksi() async {
    try {
      final res = await http
          .get(Uri.parse("$baseUrl/transaksi"))
          .timeout(_timeout);
      if (res.statusCode == 200) return jsonDecode(res.body);
      return [];
    } on Exception catch (e) {
      print("Error fetchTransaksi: $e");
      return [];
    }
  }
}
