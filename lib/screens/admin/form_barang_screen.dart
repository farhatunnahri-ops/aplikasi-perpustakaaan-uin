// FILE: lib/screens/admin/form_barang_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/data_dummy.dart';
import '../../utils/image_store.dart';

class FormBarangScreen extends StatefulWidget {
  final Barang? barang; 

  const FormBarangScreen({super.key, this.barang});

  @override
  State<FormBarangScreen> createState() => _FormBarangScreenState();
}

class _FormBarangScreenState extends State<FormBarangScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _stockController = TextEditingController();
  String? _imageData; // foto baru dalam bentuk data URI (bisa disimpan permanen)

  @override
  void initState() {
    super.initState();
    if (widget.barang != null) {
      _nameController.text = widget.barang!.nama;
      _descController.text = widget.barang!.deskripsi;
      _stockController.text = widget.barang!.stok.toString();
    }
  }

  Future<void> _pickImage() async {
    try {
      final String? image = await ImageStore.pick();
      if (image != null) {
        setState(() {
          _imageData = image;
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _saveData() {
    if (_nameController.text.isEmpty || _stockController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nama dan Stok wajib diisi!")));
      return;
    }
    
    String finalImagePath;
    bool finalIsAsset;

    // LOGIKA SIMPAN GAMBAR
    if (_imageData != null) {
      finalImagePath = _imageData!;
      finalIsAsset = false; // Foto Galeri
    } else if (widget.barang != null) {
      finalImagePath = widget.barang!.imagePath;
      finalIsAsset = widget.barang!.isAsset;
    } else {
      // Default placeholder jika tambah baru tanpa foto
      finalImagePath = 'assets/images/uin_logo_circle.png';
      finalIsAsset = true;
    }

    if (widget.barang == null) {
      DummyDB.items.add(Barang(
        id: DateTime.now().toString(),
        nama: _nameController.text,
        deskripsi: _descController.text,
        stok: int.tryParse(_stockController.text) ?? 0,
        imagePath: finalImagePath,
        isAsset: finalIsAsset,
      ));
    } else {
      var item = DummyDB.items.firstWhere((element) => element.id == widget.barang!.id);
      item.nama = _nameController.text;
      item.deskripsi = _descController.text;
      item.stok = int.tryParse(_stockController.text) ?? 0;
      item.imagePath = finalImagePath;
      item.isAsset = finalIsAsset;
    }

    DummyDB.save(); // simpan permanen
    Navigator.pop(context, true); 
  }

  @override
  Widget build(BuildContext context) {
    // --- LOGIKA TAMPILAN GAMBAR (SUPPORT WEB & MOBILE) ---
    Widget imageWidget;
    
    // 1. Jika User baru pilih foto
    if (_imageData != null) {
      imageWidget = AppImage(_imageData!);
    } 
    // 2. Jika Mode Edit (Tampilkan gambar lama)
    else if (widget.barang != null) {
      imageWidget = AppImage(widget.barang!.imagePath, isAsset: widget.barang!.isAsset);
    } 
    // 3. Mode Tambah Baru (Polosan)
    else {
      imageWidget = Container(
        color: Colors.grey[200],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
            const SizedBox(height: 10),
            Text("Upload Foto", style: GoogleFonts.poppins(color: Colors.grey)),
          ],
        ),
      );
    }
    // ------------------------------------------------------------

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.barang == null ? "Tambah Item" : "Edit Item", style: GoogleFonts.poppins(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Nama Barang", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildTextField(_nameController, "Contoh: Spidol"),
            
            const SizedBox(height: 15),
            Text("Deskripsi", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildTextField(_descController, "Deskripsi singkat...", maxLines: 3),

            const SizedBox(height: 15),
            Text("Jumlah Stok", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            _buildTextField(_stockController, "Masukkan angka", isNumber: true),

            const SizedBox(height: 20),
            Text("Foto Barang", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.grey[50],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,
                    children: [
                      imageWidget, // Widget Aman
                      // Overlay agar ikon kamera tetap terlihat jika ganti foto
                      if (_imageData != null || widget.barang != null)
                        Container(color: Colors.black26),
                      
                      if (_imageData != null || widget.barang != null)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.camera_alt, size: 40, color: Colors.white),
                            Text("Ganti Foto", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF800000),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _saveData,
                child: Text(
                  widget.barang == null ? "Simpan Data" : "Update Data", 
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1, bool isNumber = false}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
    );
  }
}