import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uts_klinik_mutia/screen/list_employees.dart';
import 'package:uts_klinik_mutia/screen/register_employees.dart';
import '../model/ModelLogin.dart';

class LoginEmployees extends StatefulWidget {
  const LoginEmployees({Key? key}) : super(key: key);

  @override
  State<LoginEmployees> createState() => _LoginEmployeesState();
}

class _LoginEmployeesState extends State<LoginEmployees> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameC = TextEditingController();
  final TextEditingController _passwordC = TextEditingController();

  bool _isLoading = false;
  bool _obscure = true;

  // Definisikan warna-warna utama untuk tema elegan
  static const Color primaryColor = Color(0xFF06579E); // Biru yang lebih cerah
  static const Color accentColor = Color(0xFF027E67); // Biru muda untuk aksen
  static const Color textColor = Color(0xFF333333); // Warna teks gelap

  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Pastikan URL sudah benar sebelum deployment
      var url = Uri.parse("http://10.146.159.20:8086/login.php");

      var response = await http.post(
        url,
        body: {
          "username": _usernameC.text,
          "password": _passwordC.text,
        },
      );

      if (response.statusCode == 200) {
        var data = modelLoginFromJson(response.body);

        if (data.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login berhasil! Selamat datang ${data.data.username}")),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ListEmployeesPage()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data.message)),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Terjadi kesalahan server")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header/Logo
                Icon(
                  Icons.lock_person_sharp,
                  size: 80,
                  color: primaryColor,
                ),
                const SizedBox(height: 10),
                const Text(
                  "Selamat Datang",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const Text(
                  "Akses Pegawai",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600, // Sedikit lebih tebal
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 50),

                // Input Username
                TextFormField(
                  controller: _usernameC,
                  decoration: InputDecoration(
                    labelText: "Username",
                    labelStyle: const TextStyle(color: primaryColor),
                    prefixIcon: const Icon(Icons.person_outline, color: primaryColor),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10), // Radius lebih lembut
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: primaryColor, width: 2), // Garis fokus lebih menonjol
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Username tidak boleh kosong";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 25),

                // Input Password
                TextFormField(
                  controller: _passwordC,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: "Password",
                    labelStyle: const TextStyle(color: primaryColor),
                    prefixIcon: const Icon(Icons.lock_outline, color: primaryColor),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        color: primaryColor,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Password tidak boleh kosong";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),

                // Tombol Login
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 5, // Tambah sedikit bayangan untuk efek elegan
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                        : const Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Pemanis: Divider dengan teks "Atau"
                const Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text("Belum punya akun?", style: TextStyle(color: Colors.grey)),
                    ),
                    Expanded(child: Divider(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 20),

                // Tombol Register
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton( // Gunakan OutlinedButton untuk register agar tidak terlalu menonjol
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterEmployeesPage()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Daftar Akun Baru",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}