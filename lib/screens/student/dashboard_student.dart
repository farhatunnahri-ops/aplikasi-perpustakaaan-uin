import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/data_dummy.dart';
import '../../utils/image_store.dart';
import '../login_screen.dart';

class DashboardStudent extends StatefulWidget {
  final String namaUser;
  // Perbaikan: Pakai super.key agar kuning hilang
  const DashboardStudent({super.key, required this.namaUser});

  @override
  State<DashboardStudent> createState() => _DashboardStudentState();
}

class _DashboardStudentState extends State<DashboardStudent> {
  int _selectedIndex = 0; 

  Future<void> _refreshData() async {
    setState(() {});
  }

  // --- HALAMAN FORM PEMINJAMAN (FULL SCREEN) ---
  void _openBorrowPage(Barang item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BorrowFormScreen(
        item: item, 
        namaUser: widget.namaUser, 
        onSuccess: () {
          setState(() {
            _selectedIndex = 1; // Pindah ke tab Pengembalian setelah sukses
          });
        }
      )),
    );
  }

  // --- LOGIKA MENU PENGEMBALIAN ---
  void _showReturnDialog(Transaction trx) {
    String? buktiImage; // data URI (bisa disimpan permanen)
    final timeController = TextEditingController(text: "${DateTime.now().hour}:${DateTime.now().minute} WIB");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                Text("Form Pengembalian", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF800000))),
                
                const SizedBox(height: 15),
                Text("Barang: ${trx.itemName}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                Text("Ruang Awal: ${trx.room}", style: GoogleFonts.poppins(color: Colors.grey)),
                
                const SizedBox(height: 15),
                TextField(
                  controller: timeController,
                  decoration: InputDecoration(labelText: "Jam Pengembalian", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
                
                const SizedBox(height: 15),
                Text("Upload Bukti Pengembalian (Wajib)", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                
                GestureDetector(
                  onTap: () async {
                    final String? img = await ImageStore.pick();
                    if (img != null) setModalState(() { buktiImage = img; });
                  },
                  child: Container(
                    height: 120, width: double.infinity,
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12), color: Colors.grey[50]),
                    child: buktiImage == null
                        ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.camera_alt, size: 40, color: Colors.grey), Text("Foto Kondisi Barang", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12))])
                        : ClipRRect(borderRadius: BorderRadius.circular(12), child: AppImage(buktiImage!)),
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800000), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () {
                      if (buktiImage == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bukti foto wajib diupload!")));
                        return;
                      }

                      setState(() {
                        trx.status = "Dikembalikan";
                        trx.timeReturn = timeController.text;
                        trx.proofPath = buktiImage;
                        
                        // Kembalikan Stok
                        var item = DummyDB.items.firstWhere((i) => i.nama == trx.itemName, orElse: () => DummyDB.items[0]);
                        item.stok++;
                      });
                      DummyDB.save(); // simpan permanen

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Barang Berhasil Dikembalikan!"), backgroundColor: Colors.green));
                    },
                    child: Text("Kembalikan Sekarang", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                )
              ],
            ),
          );
        });
      }
    );
  }

  // --- VIEW 1: HOME ---
  Widget _buildHomeView() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: Column(
        children: [
          const Divider(height: 1, thickness: 1, color: Color(0xFF800000)),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Dashboard Mahasiswa", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF800000))),
                  Text("Cari dan Temukan Aset", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.70, crossAxisSpacing: 16, mainAxisSpacing: 16,
              ),
              itemCount: DummyDB.items.length,
              itemBuilder: (context, index) {
                final item = DummyDB.items[index];
                bool isAvailable = item.stok > 0;
                
                return GestureDetector(
                  onTap: isAvailable ? () => _openBorrowPage(item) : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white, 
                      borderRadius: BorderRadius.circular(15), 
                      // Perbaikan: Ganti withOpacity dengan warna solid transparan agar tidak kuning
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                            child: Container(
                              width: double.infinity, color: Colors.grey[100],
                              child: AppImage(item.imagePath, isAsset: item.isAsset),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.nama, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: isAvailable ? Colors.green[50] : Colors.red[50], borderRadius: BorderRadius.circular(4)),
                                child: Text(isAvailable ? "${item.stok} Available" : "Habis", style: GoogleFonts.poppins(color: isAvailable ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        )
                      ],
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

  // --- VIEW 2: PENGEMBALIAN ---
  Widget _buildReturnView() {
    final activeTrx = DummyDB.transactions.where((t) => t.borrowerName == widget.namaUser && t.status == "Dipinjam").toList();

    return Column(
      children: [
        const Divider(height: 1, thickness: 1, color: Color(0xFF800000)),
        const SizedBox(height: 20),
        activeTrx.isEmpty
        ? Expanded(child: Center(child: Text("Tidak ada barang dipinjam", style: GoogleFonts.poppins(color: Colors.grey))))
        : Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: activeTrx.length,
              itemBuilder: (context, index) {
                final trx = activeTrx[index];
                return Card(
                  elevation: 3, margin: const EdgeInsets.only(bottom: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFF800000))),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(trx.itemName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text("Ruang: ${trx.room}", style: GoogleFonts.poppins(fontSize: 12)),
                        Text("Dipinjam: ${trx.timeBorrow}", style: GoogleFonts.poppins(fontSize: 12)),
                        const SizedBox(height: 10),
                        Row(children: [const Icon(Icons.warning, size: 14, color: Colors.red), const SizedBox(width: 5), Text("Belum Dikembalikan", style: GoogleFonts.poppins(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))])
                      ],
                    ),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800000)),
                      onPressed: () => _showReturnDialog(trx),
                      child: const Text("Kembalikan", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // --- VIEW 3: HISTORY ---
  Widget _buildHistoryView() {
    final historyTrx = DummyDB.transactions.where((t) => t.borrowerName == widget.namaUser).toList();

    return Column(
      children: [
        const Divider(height: 1, thickness: 1, color: Color(0xFF800000)),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Align(alignment: Alignment.centerLeft, child: Text("Riwayat Peminjaman", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF800000)))),
        ),
        const SizedBox(height: 10),
        historyTrx.isEmpty
        ? Expanded(child: Center(child: Text("Belum ada riwayat.", style: GoogleFonts.poppins(color: Colors.grey))))
        : Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: historyTrx.length,
              itemBuilder: (context, index) {
                final trx = historyTrx[index];
                bool isDone = trx.status == "Dikembalikan";
                return Card(
                  elevation: 2, margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isDone ? Colors.blue[50] : Colors.red[50],
                      child: Icon(isDone ? Icons.check : Icons.access_time, color: isDone ? Colors.blue : Colors.red),
                    ),
                    title: Text(trx.itemName, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text("${trx.date} • ${trx.timeBorrow}", style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                    trailing: Text(isDone ? "Selesai" : "Aktif", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12, color: isDone ? Colors.blue : Colors.red)),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // BACKGROUND PUTIH
      
      // --- HEADER GANTENG (PUTIH) ---
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Image.asset('assets/images/logo_uin.png', height: 40),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("UIN Inventory", style: GoogleFonts.poppins(color: const Color(0xFF800000), fontWeight: FontWeight.w800, fontSize: 20)),
                Text("Asset Management", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
              ],
            )
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("Halo, ${widget.namaUser}", style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF800000))),
                    Text("Mahasiswa", style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen())),
                  child: const Icon(Icons.exit_to_app_rounded, color: Color(0xFF800000), size: 30),
                )
              ],
            ),
          )
        ],
      ),
      
      body: _selectedIndex == 0 
          ? _buildHomeView() 
          : (_selectedIndex == 1 ? _buildReturnView() : _buildHistoryView()),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF800000),
        selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.poppins(),
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_return), label: "Pengembalian"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
        ],
      ),
    );
  }
}

// --- CLASS SCREEN PEMINJAMAN (Diubah jadi Public agar bisa diakses) ---
class BorrowFormScreen extends StatefulWidget {
  final Barang item;
  final String namaUser;
  final VoidCallback onSuccess;

  // Perbaikan: Tambah super.key
  const BorrowFormScreen({super.key, required this.item, required this.namaUser, required this.onSuccess});

  @override
  State<BorrowFormScreen> createState() => _BorrowFormScreenState();
}

class _BorrowFormScreenState extends State<BorrowFormScreen> {
  final TextEditingController _roomController = TextEditingController();
  final TextEditingController _timeController = TextEditingController(text: "${DateTime.now().hour}:${DateTime.now().minute} WIB");
  String? _ktpImage; // data URI (bisa disimpan permanen)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Peminjaman Barang", style: GoogleFonts.poppins(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: SizedBox(
                height: 150,
                child: AppImage(widget.item.imagePath, isAsset: widget.item.isAsset, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 20),
            
            Text(widget.item.nama, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(widget.item.deskripsi, style: GoogleFonts.poppins(color: Colors.grey)),
            const SizedBox(height: 30),

            TextField(
              controller: TextEditingController(text: widget.namaUser),
              readOnly: true,
              decoration: InputDecoration(labelText: "Nama Peminjam", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), filled: true, fillColor: Colors.grey[100]),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _roomController,
              decoration: InputDecoration(labelText: "Ruangan / Kelas", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _timeController,
              decoration: InputDecoration(labelText: "Jam Peminjaman", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            ),
            
            const SizedBox(height: 25),
            Text("Identity Verification (Wajib)", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            Text("Silakan upload foto KTP/KTM sebagai jaminan.", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            
            GestureDetector(
              onTap: () async {
                final String? img = await ImageStore.pick();
                if (img != null) setState(() { _ktpImage = img; });
              },
              child: Container(
                height: 150, width: double.infinity,
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid), borderRadius: BorderRadius.circular(12), color: Colors.grey[50]),
                child: _ktpImage == null
                    ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.credit_card, size: 50, color: Colors.grey), Text("Tap untuk Upload KTP", style: GoogleFonts.poppins(color: Colors.grey))])
                    : ClipRRect(borderRadius: BorderRadius.circular(12), child: AppImage(_ktpImage!)),
              ),
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF800000), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: () {
                  if (_roomController.text.isEmpty || _ktpImage == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data belum lengkap! Isi ruangan dan upload KTP.")));
                    return;
                  }

                  widget.item.stok--; 
                  DummyDB.transactions.insert(0, Transaction(
                    id: "TRX${DateTime.now().millisecondsSinceEpoch}",
                    borrowerName: widget.namaUser,
                    itemName: widget.item.nama,
                    room: _roomController.text,
                    status: "Dipinjam",
                    date: "${DateTime.now().day} Des 2025",
                    timeBorrow: _timeController.text,
                    timeReturn: null,
                    ktpPath: _ktpImage, 
                  ));
                  DummyDB.save(); // simpan permanen

                  Navigator.pop(context); 
                  widget.onSuccess(); 
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Peminjaman Berhasil Diajukan!"), backgroundColor: Colors.green));
                },
                child: Text("PINJAM SEKARANG", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}