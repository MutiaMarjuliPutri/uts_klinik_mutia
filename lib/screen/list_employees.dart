import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uts_klinik_mutia/screen/edit_employees.dart';
import 'package:uts_klinik_mutia/screen/tambah_employees.dart';

// Import model yang Anda sediakan
import '../model/ModelDeleteEmployees.dart';
import '../model/ModelListEmployees.dart';
// Asumsi ModelDeleteEmployees ada di sini, kita akan gunakan parsingnya

class ListEmployeesPage extends StatefulWidget {
  const ListEmployeesPage({super.key});

  @override
  State<ListEmployeesPage> createState() => _ListEmployeesPageState();
}

class _ListEmployeesPageState extends State<ListEmployeesPage> {
  ModelListEmployees? _listEmployeesData;
  bool _isLoading = true;
  String _errorMessage = '';

  final String _apiUrl = "http://10.146.159.20:8086/get_employees.php";
  // GANTI INI dengan endpoint DELETE API Anda yang sebenarnya
  final String _apiDeleteUrlBase = "http://10.146.159.20:8086/delete_employees.php";

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  // --- Fungsi Mengambil Data dari API (fetchEmployees) ---
  Future<void> _fetchEmployees() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await http.get(Uri.parse(_apiUrl));

      // DEBUG: Mencetak respon body untuk memeriksa struktur JSON
      // print('Raw API Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = modelListEmployeesFromJson(response.body);

        if (data.isSuccess) {
          setState(() {
            _listEmployeesData = data;
          });
        } else {
          setState(() {
            _errorMessage = 'Gagal memuat data: ${data.message}';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Server Error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        // Pesan error diubah agar lebih informatif
        _errorMessage = 'Terjadi kesalahan saat memproses data/jaringan: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

// --- Fungsi Hapus Pegawai --- //
  Future<void> _deleteEmployee(String employeeId, String employeeName) async {
    // 1. Konfirmasi dulu
    final bool? confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Apakah Anda yakin ingin menghapus pegawai "$employeeName"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm != true) return; // batal hapus

    // 2. Jalankan proses hapus
    setState(() {
      _isLoading = true;
    });

    try {
      // GUNAKAN POST AGAR KOMPATIBEL DENGAN PHP
      final response = await http.post(
        Uri.parse(_apiDeleteUrlBase),
        body: {'id': employeeId},
      );

      // Debug optional
      print('DELETE Response: ${response.body}');

      if (!mounted) return;

      if (response.statusCode == 200) {
        // Gunakan model langsung
        final deleteResult = modelDeleteEmployeesFromJson(response.body);

        if (deleteResult.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Pegawai $employeeName berhasil dihapus.'),
              backgroundColor: Colors.green,
            ),
          );
          await _fetchEmployees(); // Refresh data
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus: ${deleteResult.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server Error: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ------------------------------------

  // --- Fungsi Navigasi ke Halaman Tambah Pegawai ---
  void _navigateToAddEmployee() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEmployeesPage())).then((_) => _fetchEmployees());
  }

  // --- Fungsi Navigasi ke Halaman Edit Pegawai ---
  void _navigateToEditEmployee(Datum employee) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => EditEmployeesPage(employee: employee))).then((_) => _fetchEmployees());
  }

  // --- BUILDER UNTUK TAMPILAN KOSONG/ERROR/LOADING (Tidak Berubah) ---
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 50),
              const SizedBox(height: 10),
              // Menampilkan error dari catch
              Text(_errorMessage, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _fetchEmployees,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_listEmployeesData == null || _listEmployeesData!.data.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada data pegawai.',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }


    return RefreshIndicator(
      onRefresh: _fetchEmployees,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        itemCount: _listEmployeesData!.data.length,
        itemBuilder: (context, index) {
          final employee = _listEmployeesData!.data[index];
          return _buildEmployeeCard(employee);
        },
      ),
    );
  }

  // --- Widget Card Pegawai yang Elegan (TELAH DIPERBAIKI UNTUK NULL SAFETY) ---
  Widget _buildEmployeeCard(Datum employee) {
    // Memberi nilai default 'N/A' jika properti adalah null
    // Ini mengasumsikan Anda telah menerapkan perubahan di ModelListEmployees.dart
    final String employeeRole = employee.role ?? 'Tidak ada peran';
    final String employeeDept = employee.department ?? 'N/A';
    final String employeeEmail = employee.email ?? 'N/A';
    final String employeePhone = employee.phone ?? 'N/A';

    // Penanganan tampilan tanggal jika updateAt null
    final String lastUpdate = employee.updateAt == null
        ? 'Tidak diketahui'
        : '${employee.updateAt!.day}/${employee.updateAt!.month}/${employee.updateAt!.year}';

    // Penanganan inisial
    final String initial = employee.name.isNotEmpty ? employee.name[0].toUpperCase() : '?';


    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),

        leading: CircleAvatar(
          backgroundColor: Colors.blueGrey.shade700,
          child: Text(
            initial,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),

        title: Text(
          employee.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            // Menggunakan nilai fallback
            Text(employeeRole, style: TextStyle(color: Colors.blueAccent.shade700, fontWeight: FontWeight.w600)),
            // Menggunakan nilai fallback
            Text(employeeDept, style: const TextStyle(color: Colors.grey)),

            const Divider(height: 10),
            // Menggunakan nilai fallback
            Text('Email: $employeeEmail', style: const TextStyle(fontSize: 13)),
            // Menggunakan nilai fallback
            Text('Telepon: $employeePhone', style: const TextStyle(fontSize: 13)),

            const SizedBox(height: 5),
            Text(
              'Terakhir Diperbarui: $lastUpdate',
              style: const TextStyle(fontSize: 10, color: Colors.black54),
            ),
          ],
        ),

        // TRAILING DIMODIFIKASI untuk menampung Edit dan Delete
        trailing: Row(
          mainAxisSize: MainAxisSize.min, // Penting agar tidak memenuhi lebar ListTile
          children: [
            // Tombol Edit
            IconButton(
              icon: Icon(Icons.edit, color: Colors.orange.shade700),
              onPressed: () => _navigateToEditEmployee(employee),
            ),
            // Tombol Hapus (BARU)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              // Panggil fungsi delete dengan ID dan Nama pegawai
              onPressed: () => _deleteEmployee(employee.id, employee.name),
            ),
          ],
        ),

        // Aksi saat di-tap
        onTap: () {
          _navigateToEditEmployee(employee);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pegawai', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blueGrey.shade700,
        elevation: 0,
      ),

      body: _buildBody(),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: _navigateToAddEmployee,
        tooltip: 'Tambah Pegawai',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}