// FILE: lib/models/data_dummy.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Barang {
  String id;
  String nama;
  String deskripsi;
  int stok;
  String imagePath;
  bool isAsset; 

  Barang({
    required this.id, 
    required this.nama, 
    required this.deskripsi, 
    required this.stok, 
    required this.imagePath,
    this.isAsset = true, 
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'nama': nama, 'deskripsi': deskripsi, 'stok': stok,
    'imagePath': imagePath, 'isAsset': isAsset,
  };

  factory Barang.fromJson(Map<String, dynamic> j) => Barang(
    id: j['id'] as String,
    nama: j['nama'] as String,
    deskripsi: j['deskripsi'] as String,
    stok: j['stok'] as int,
    imagePath: j['imagePath'] as String,
    isAsset: j['isAsset'] as bool? ?? true,
  );
}

class Transaction {
  String id;
  String borrowerName;
  String itemName;
  String room;
  String status; // "Dipinjam" atau "Dikembalikan"
  String date;
  String timeBorrow;
  String? timeReturn;
  String? ktpPath; // Foto KTP Peminjam
  String? proofPath; // Foto Bukti Pengembalian

  Transaction({
    required this.id,
    required this.borrowerName,
    required this.itemName,
    required this.room,
    required this.status,
    required this.date,
    required this.timeBorrow,
    this.timeReturn,
    this.ktpPath,
    this.proofPath,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'borrowerName': borrowerName, 'itemName': itemName, 'room': room,
    'status': status, 'date': date, 'timeBorrow': timeBorrow,
    'timeReturn': timeReturn, 'ktpPath': ktpPath, 'proofPath': proofPath,
  };

  factory Transaction.fromJson(Map<String, dynamic> j) => Transaction(
    id: j['id'] as String,
    borrowerName: j['borrowerName'] as String,
    itemName: j['itemName'] as String,
    room: j['room'] as String,
    status: j['status'] as String,
    date: j['date'] as String,
    timeBorrow: j['timeBorrow'] as String,
    timeReturn: j['timeReturn'] as String?,
    ktpPath: j['ktpPath'] as String?,
    proofPath: j['proofPath'] as String?,
  );
}

class DummyDB {
  static const String _key = 'inventory_db_v1';

  /// Panggil sekali di main() sebelum runApp.
  /// Kalau sudah ada data tersimpan -> dipakai. Kalau belum -> pakai data awal di bawah.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return; // pertama kali jalan: pakai data awal
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      items = (data['items'] as List)
          .map((e) => Barang.fromJson(e as Map<String, dynamic>)).toList();
      transactions = (data['transactions'] as List)
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
      users = (data['users'] as List)
          .map((e) => Map<String, String>.from(e as Map)).toList();
    } catch (_) {
      // data rusak -> abaikan, pakai data awal
    }
  }

  /// Panggil setiap kali data berubah (tambah/edit/hapus barang, pinjam,
  /// kembalikan, daftar akun).
  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({
      'items': items.map((e) => e.toJson()).toList(),
      'transactions': transactions.map((e) => e.toJson()).toList(),
      'users': users,
    }));
  }

  static List<Barang> items = [
    Barang(
      id: '1', 
      nama: 'Proyektor ViewSonic', 
      deskripsi: '4000 Lumens, Full HD', 
      stok: 5, 
      imagePath: 'assets/images/proyektor.png',
      isAsset: true,
    ),
    Barang(
      id: '2', 
      nama: 'Kabel HDMI', 
      deskripsi: 'Support 4K @120Hz', 
      stok: 4, 
      imagePath: 'assets/images/kabel_hdmi.png',
      isAsset: true,
    ),
    Barang(
      id: '3', 
      nama: 'Spidol Whiteboard', 
      deskripsi: 'Warna Hitam (Snowman)', 
      stok: 2, 
      imagePath: 'assets/images/uin_logo_circle.png', 
      isAsset: true,
    ),
  ];

  static List<Transaction> transactions = [];

  static List<Map<String, String>> users = [
    {
      'identity': 'admin@gmail.com', 
      'pass': 'admin123', 
      'role': 'admin', 
      'name': 'Admin Tata Usaha'
    },
    {
      'identity': '2417020075', 
      'pass': 'mhs123', 
      'role': 'mahasiswa', 
      'name': 'Farhatun Nahri'
    },
  ];
}