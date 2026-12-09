import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/data_dummy.dart';
import '../widgets/custom_textfield.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _identityController = TextEditingController(); // Bisa Email atau NIM
  final _passController = TextEditingController();

  void _handleRegister() {
    String name = _nameController.text.trim();
    String identity = _identityController.text
        .trim(); // Hapus spasi depan/belakang
    String pass = _passController.text.trim();

    // 1. Validasi Input Kosong
    if (name.isEmpty || identity.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Harap isi semua kolom!")));
      return;
    }

    // 2. Validasi Email (Jika pakai @ wajib gmail)
    if (identity.contains('@')) {
      if (!identity.endsWith('@gmail.com')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Email wajib menggunakan @gmail.com")),
        );
        return;
      }
    }

    // 3. SIMPAN KE DATABASE SEMENTARA
    // Kita gunakan 'add' agar data masuk ke list DummyDB
    DummyDB.users.add({
      'identity':
          identity, // PENTING: Kunci ini harus sama dengan di LoginScreen
      'pass': pass,
      'role': 'mahasiswa', // Pendaftar baru otomatis jadi Mahasiswa
      'name': name,
    });
    DummyDB.save(); // simpan permanen

    // 4. Berhasil
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Registrasi Berhasil! Silakan Login."),
        backgroundColor: Colors.green,
      ),
    );

    // Kembali ke Login Screen
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF800000),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 30),
            padding: EdgeInsets.symmetric(vertical: 30, horizontal: 25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo Bulat
                Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/uin_logo_circle.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Daftar Akun",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF800000),
                  ),
                ),
                SizedBox(height: 20),

                CustomTextField(
                  label: "Nama Lengkap",
                  controller: _nameController,
                ),
                CustomTextField(
                  label: "Email (@gmail.com) atau NIM",
                  controller: _identityController,
                ),
                CustomTextField(
                  label: "Password",
                  isPassword: true,
                  controller: _passController,
                ),

                SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF800000),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _handleRegister,
                    child: Text(
                      "Daftar Sekarang",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 15),

                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    "Kembali ke Login",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.grey,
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
