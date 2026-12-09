// FILE: lib/screens/admin/dashboard_admin.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/data_dummy.dart';
import '../../utils/image_store.dart';
import '../login_screen.dart';
import 'form_barang_screen.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  int _selectedIndex = 0; 
  String _viewMode = 'item_view'; // Filter Tampilan

  // LOGIKA STATISTIK
  int get totalItem => DummyDB.items.length;
  int get totalStok => DummyDB.items.fold(0, (sum, item) => sum + item.stok);
  int get lowStok => DummyDB.items.where((item) => item.stok <= 2).length;

  List<Barang> get displayList {
    if (_viewMode == 'low_view') {
      return DummyDB.items.where((item) => item.stok <= 2).toList();
    }
    return DummyDB.items;
  }

  String get headerTitle {
    if (_viewMode == 'low_view') return "Low Stock Items";
    if (_viewMode == 'stock_view') return "Stok Inventaris";
    return "Daftar Jenis Item";
  }

  // Hapus Barang
  void _deleteItem(Barang item) {
    showDialog(
      context: context, 
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Barang?"),
        content: Text("Yakin ingin menghapus ${item.nama}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () {
              setState(() {
                DummyDB.items.removeWhere((element) => element.id == item.id);
              });
              DummyDB.save(); // simpan permanen
              Navigator.pop(ctx);
            }, 
            child: const Text("Hapus", style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );
  }

  // Navigasi ke Form (Tambah/Edit)
  void _navigateToAddOrEdit({Barang? barang}) async {
    final result = await Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => FormBarangScreen(barang: barang))
    );
    if (result == true) setState(() {}); 
  }

  // --- WIDGET HEADER (STATISTIK) ---
  Widget _buildDashboardHeader() {
    return Column(
      children: [
        const Divider(height: 1, thickness: 1, color: Color(0xFF800000)),
        const SizedBox(height: 20),

        // KARTU STATISTIK
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatCard("Total Item", "$totalItem", const Color(0xFFA52A2A), Icons.inventory_2, 
                onTap: () => setState(() => _viewMode = 'item_view'), isActive: _viewMode == 'item_view'),
              
              _buildStatCard("Total Stok", "$totalStok", Colors.orange, Icons.layers, 
                onTap: () => setState(() => _viewMode = 'stock_view'), isActive: _viewMode == 'stock_view'),
              
              _buildStatCard("Low Stok", "$lowStok", Colors.redAccent, Icons.warning_amber_rounded, isAlert: true,
                onTap: () => setState(() => _viewMode = 'low_view'), isActive: _viewMode == 'low_view'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        
        // JUDUL LIST
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFF800000), width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(headerTitle, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                if (_viewMode == 'low_view')
                   GestureDetector(
                     onTap: () => setState(() => _viewMode = 'item_view'),
                     child: Text("Lihat Semua", style: GoogleFonts.poppins(color: Colors.blue, fontSize: 12))
                   )
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // --- TAMPILAN HOME (SCROLL PENUH) ---
  Widget _buildHomeView() {
    // Gunakan ListView.builder untuk Scroll Penuh
    // Item ke-0 adalah Header Statistik, Item selanjutnya adalah Barang
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80), // Ruang untuk tombol FAB
      itemCount: displayList.length + 1, // +1 karena ada Header
      itemBuilder: (context, index) {
        
        // Jika index 0, tampilkan Header Statistik
        if (index == 0) return _buildDashboardHeader();

        // Jika index > 0, tampilkan Barang (Data ambil index-1)
        final item = displayList[index - 1];
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (_viewMode == 'low_view' || item.stok <= 2) ? Colors.red.shade50 : Colors.white,
            border: Border.all(color: const Color(0xFF800000).withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // RENDER GAMBAR AMAN (Support Web & Mobile)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 60, height: 60,
                  color: Colors.grey[200],
                  child: AppImage(item.imagePath, isAsset: item.isAsset), 
                ),
              ),
              const SizedBox(width: 15),
              
              // INFO BARANG
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.nama, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                    if (_viewMode == 'item_view') ...[
                        // Mode Item: Tampilkan Deskripsi
                        Text(item.deskripsi, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ] else ...[
                        // Mode Stok: Tampilkan Stok
                        Text("Stok: ${item.stok}", style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: item.stok == 0 ? Colors.red : Colors.black87)),
                    ]
                  ],
                ),
              ),
              
              // TOMBOL AKSI
              IconButton(icon: const Icon(Icons.edit, color: Colors.brown), onPressed: () => _navigateToAddOrEdit(barang: item)),
              IconButton(icon: const Icon(Icons.delete, color: Colors.brown), onPressed: () => _deleteItem(item)),
            ],
          ),
        );
      },
    );
  }

  // --- TAMPILAN DAFTAR PEMINJAM (SCROLL PENUH) ---
  Widget _buildPeminjamView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: DummyDB.transactions.length + 1, // +1 untuk Header
      itemBuilder: (context, index) {
        
        if (index == 0) {
          return Column(
            children: [
              const Divider(height: 1, thickness: 1, color: Color(0xFF800000)),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.history, color: Color(0xFF800000)),
                  const SizedBox(width: 8),
                  Text("Riwayat Peminjaman", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF800000))),
                ],
              ),
              const SizedBox(height: 15),
            ],
          );
        }

        final trx = DummyDB.transactions[index - 1];
        bool isReturned = trx.status == "Dikembalikan";
        
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15), 
            side: BorderSide(color: isReturned ? Colors.grey.shade300 : const Color(0xFF800000))
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trx.borrowerName, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text("${trx.itemName} - ${trx.room}", style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text("Pinjam: ${trx.timeBorrow} (${trx.date})", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700])),
                      if (isReturned && trx.timeReturn != null)
                        Text("Kembali: ${trx.timeReturn}", style: GoogleFonts.poppins(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Icon(isReturned ? Icons.check_circle_outline : Icons.cancel_outlined, color: isReturned ? Colors.blue : Colors.red, size: 35),
                    Text(isReturned ? "Selesai" : "Dipinjam", style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold, color: isReturned ? Colors.blue : Colors.red))
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Image.asset('assets/images/logo_uin.png', height: 40),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("UIN Inventory", style: GoogleFonts.poppins(color: const Color(0xFF800000), fontWeight: FontWeight.bold, fontSize: 16)),
                Text("Asset Management", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 10)),
              ],
            )
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("Halo, Admin", style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF800000))),
                    Text("Tata Usaha", style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.logout, color: Color(0xFF800000), size: 20),
                  ),
                )
              ],
            ),
          )
        ],
      ),
      
      body: _selectedIndex == 0 ? _buildHomeView() : _buildPeminjamView(),
      
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        backgroundColor: const Color(0xFF800000),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _navigateToAddOrEdit(),
      ) : null,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF800000),
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "Daftar Peminjam"),
        ],
      ),
    );
  }

  // WIDGET KARTU STATISTIK (Interaktif)
  Widget _buildStatCard(String title, String count, Color color, IconData icon, {bool isAlert = false, required VoidCallback onTap, bool isActive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 105,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isActive ? color : Colors.grey.shade300, width: isActive ? 2 : 1),
          boxShadow: [if (isActive) BoxShadow(color: color.withOpacity(0.2), blurRadius: 6)],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            Text(count, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(title, style: GoogleFonts.poppins(fontSize: 10, color: Colors.black54), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}