import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mengambil ukuran lebar dan tinggi layar HP pengguna
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Hiasan Background Bulatan Pudar (Opsional)
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Color(0xFF800000).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Spacer atas dikurangi biar logo naik sedikit
                  Spacer(flex: 1),

                  // --- BAGIAN LOGO YANG DIPERBESAR ---
                  Hero(
                    tag: 'logo_uin',
                    child: Container(
                      // UPDATE DISINI: Ukuran diperbesar signifikan
                      height:
                          screenHeight *
                          0.45, // Menggunakan 45% dari tinggi layar
                      width:
                          screenWidth * 0.9, // Menggunakan 90% dari lebar layar
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/logo_uin.png'),
                          // BoxFit.contain memastikan gambar besar tapi tidak terpotong/gepeng
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  // ------------------------------------
                  SizedBox(height: 25),

                  // Judul Aplikasi
                  Text(
                    "UIN INVENTORY",
                    style: GoogleFonts.poppins(
                      fontSize: 30, // Font sedikit diperbesar
                      fontWeight: FontWeight.w900, // Lebih tebal
                      color: Color(0xFF800000),
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  Text(
                    "Campus Asset Management System",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 35),

                  // Kartu Filosofi
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 5),
                        ),
                      ],
                      border: Border.all(
                        color: Color(0xFF800000).withOpacity(0.05),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Filosofi Kami",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF800000),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Menghadirkan efisiensi, transparansi, dan akurasi dalam pengelolaan aset kampus secara digital.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Spacer(flex: 2), // Pendorong bawah
                  // Tombol Get Started
                  SizedBox(
                    width: double.infinity,
                    height: 60, // Tombol sedikit lebih tinggi
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF800000),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: Color(0xFF800000).withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoginScreen(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Get Started",
                            style: GoogleFonts.poppins(
                              fontSize: 20, // Font tombol diperbesar
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.arrow_forward_rounded, size: 24),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
