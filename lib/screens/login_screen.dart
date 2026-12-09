import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/data_dummy.dart';
import '../widgets/custom_textfield.dart';
import 'register_screen.dart';
import 'admin/dashboard_admin.dart';
import 'student/dashboard_student.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identityController = TextEditingController();
  final _passController = TextEditingController();

  void _handleLogin() {
    String inputIdentity = _identityController.text.trim();
    String inputPass = _passController.text.trim();

    // LOGIKA PENCARIAN DATA (Login Normal)
    // Mencari apakah ada user di database yang identity & password-nya cocok
    var user = DummyDB.users.firstWhere(
      (u) => u['identity'] == inputIdentity && u['pass'] == inputPass,
      orElse: () => {}, // Jika tidak ketemu, kembalikan map kosong
    );

    if (user.isNotEmpty) {
      // --- LOGIN BERHASIL ---
      // Cek Role: Apakah Admin atau Mahasiswa?
      if (user['role'] == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardAdmin()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardStudent(namaUser: user['name']!),
          ),
        );
      }
    } else {
      // --- LOGIN GAGAL ---
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Login Gagal! Akun tidak ditemukan atau Password salah.",
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/uin_logo_circle.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Login Account",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF800000),
                  ),
                ),
                SizedBox(height: 20),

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
                    onPressed: _handleLogin,
                    child: Text(
                      "Masuk",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Sudah Punya Akun? ",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RegisterScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "Daftar",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
