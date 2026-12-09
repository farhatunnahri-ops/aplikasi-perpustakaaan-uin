import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/data_dummy.dart';
import 'utils/image_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DummyDB.load(); // data aplikasi inventory (layar di folder screens)
  runApp(const BookLoanApp());
}

const maroon = Color(0xFF800000);
const cream = Color(0xFFFFF8F1);

class BookLoanApp extends StatefulWidget {
  const BookLoanApp({super.key});
  @override
  State<BookLoanApp> createState() => _BookLoanAppState();
}

class _BookLoanAppState extends State<BookLoanApp> {
  final List<AppUser> users = [
    AppUser(
      name: 'Admin Perpustakaan',
      identity: 'admin@gmail.com',
      password: 'admin123',
      role: 'admin',
    ),
    AppUser(
      name: 'farhatun nahri',
      identity: '2417020075',
      password: 'mhs123',
      role: 'mahasiswa',
    ),
  ];
  final List<Book> books = [
    Book(
      id: 1,
      title: 'Algoritma dan Pemrograman',
      author: 'Rinaldi Munir',
      category: 'Teknologi',
      year: 2022,
      stock: 5,
      description: 'Dasar algoritma, pemrograman, dan pemecahan masalah.',
    ),
    Book(
      id: 2,
      title: 'Basis Data',
      author: 'Abdul Kadir',
      category: 'Teknologi',
      year: 2021,
      stock: 4,
      description: 'Konsep basis data relasional dan implementasinya.',
    ),
    Book(
      id: 3,
      title: 'Pengantar Sistem Informasi',
      author: 'Tata Sutabri',
      category: 'Sistem Informasi',
      year: 2020,
      stock: 3,
      description: 'Dasar sistem informasi dalam organisasi.',
    ),
    Book(
      id: 4,
      title: 'Kecerdasan Buatan',
      author: 'Sri Kusumadewi',
      category: 'Teknologi',
      year: 2023,
      stock: 2,
      description: 'Pengantar metode dan penerapan kecerdasan buatan.',
    ),
    Book(
      id: 5,
      title: 'Metodologi Penelitian',
      author: 'Sugiyono',
      category: 'Referensi',
      year: 2022,
      stock: 6,
      description: 'Panduan penelitian kuantitatif, kualitatif, dan R&D.',
    ),
    Book(
      id: 6,
      title: 'Manajemen Perpustakaan',
      author: 'Ibrahim Bafadal',
      category: 'Referensi',
      year: 2019,
      stock: 0,
      description: 'Pengelolaan koleksi dan layanan perpustakaan.',
    ),
  ];
  final List<Loan> loans = [];
  AppUser? currentUser;
  int nextBookId = 7;
  int nextLoanId = 1;

  // ---- PENYIMPANAN PERMANEN ----
  static const _storageKey = 'book_loan_db_v1';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final d = jsonDecode(raw) as Map<String, dynamic>;
        users
          ..clear()
          ..addAll((d['users'] as List).map((e) => AppUser.fromJson(e)));
        books
          ..clear()
          ..addAll((d['books'] as List).map((e) => Book.fromJson(e)));
        loans
          ..clear()
          ..addAll((d['loans'] as List).map((e) => Loan.fromJson(e)));
        nextBookId = d['nextBookId'] as int;
        nextLoanId = d['nextLoanId'] as int;
      } catch (_) {
        /* data rusak: pakai data awal */
      }
    }
    _loaded = true;
    if (mounted) super.setState(() {});
  }

  Future<void> _save() async {
    if (!_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'users': users.map((e) => e.toJson()).toList(),
        'books': books.map((e) => e.toJson()).toList(),
        'loans': loans.map((e) => e.toJson()).toList(),
        'nextBookId': nextBookId,
        'nextLoanId': nextLoanId,
      }),
    );
  }

  // Setiap setState (tambah/edit/hapus buku, pinjam, setujui, daftar akun, dll) otomatis disimpan.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _save();
  }

  void notify() => setState(() {});
  void logout() => setState(() => currentUser = null);

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Perpustakaan UIN',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: maroon),
      scaffoldBackgroundColor: cream,
      textTheme: GoogleFonts.poppinsTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: maroon,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    ),
    home: currentUser == null
        ? WelcomePage(
            onLogin: (u) => setState(() => currentUser = u),
            users: users,
          )
        : currentUser!.role == 'admin'
        ? AdminHome(
            user: currentUser!,
            books: books,
            loans: loans,
            onChanged: notify,
            onLogout: logout,
            onAddBook: (b) => setState(() => books.add(b)),
            onDeleteBook: (b) => setState(() => books.remove(b)),
            onUpdateBook: (b) => setState(() {}),
            onApprove: (l) => setState(() {
              l.status = 'Disetujui';
              l.approvedAt = DateTime.now();
            }),
            onReject: (l) => setState(() {
              l.status = 'Ditolak';
              books.firstWhere((b) => b.id == l.bookId).stock++;
            }),
            onReturn: (l) => setState(() {
              l.status = 'Dikembalikan';
              l.returnedAt = DateTime.now();
              final book = books.firstWhere((b) => b.id == l.bookId);
              book.stock++;
            }),
            onPayFine: (l) => setState(() {
              l.finePaid = true;
              l.finePaidAt = DateTime.now();
            }),
          )
        : StudentHome(
            user: currentUser!,
            books: books,
            loans: loans,
            onChanged: notify,
            onBorrow: (selectedBooks, due) => setState(() {
              final requestId = 'REQ-${DateTime.now().microsecondsSinceEpoch}';
              for (final b in selectedBooks) {
                b.stock--;
                loans.add(Loan(
                  id: nextLoanId++, bookId: b.id, bookTitle: b.title,
                  borrower: currentUser!.name, identity: currentUser!.identity,
                  requestedAt: DateTime.now(), dueDate: due, requestId: requestId,
                ));
              }
            }),
            onCancel: (l) => setState(() {
              l.status = 'Dibatalkan';
              books.firstWhere((b) => b.id == l.bookId).stock++;
            }),
            onLogout: logout,
          ),
  );
}

class AppUser {
  String name, identity, password, role;
  AppUser({
    required this.name,
    required this.identity,
    required this.password,
    required this.role,
  });
  Map<String, dynamic> toJson() => {
    'name': name,
    'identity': identity,
    'password': password,
    'role': role,
  };
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    name: j['name'],
    identity: j['identity'],
    password: j['password'],
    role: j['role'],
  );
}

class Book {
  int id;
  String title, author, category, description;
  int year, stock;
  String? imagePath;
  bool isAsset;
  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.year,
    required this.stock,
    required this.description,
    this.imagePath,
    this.isAsset = true,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'category': category,
    'year': year,
    'stock': stock,
    'description': description,
    'imagePath': imagePath,
    'isAsset': isAsset,
  };
  factory Book.fromJson(Map<String, dynamic> j) => Book(
    id: j['id'],
    title: j['title'],
    author: j['author'],
    category: j['category'],
    year: j['year'],
    stock: j['stock'],
    description: j['description'],
    imagePath: j['imagePath'] as String?,
    isAsset: j['isAsset'] as bool? ?? true,
  );
}

class Loan {
  int id, bookId;
  String bookTitle, borrower, identity;
  DateTime requestedAt, dueDate;
  DateTime? approvedAt, returnedAt, finePaidAt;
  String status;
  String requestId;
  bool finePaid;
  Loan({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.borrower,
    required this.identity,
    required this.requestedAt,
    required this.dueDate,
    this.status = 'Menunggu Persetujuan',
    this.approvedAt,
    this.returnedAt,
    this.requestId = '',
    this.finePaid = false,
    this.finePaidAt,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'bookTitle': bookTitle,
    'borrower': borrower,
    'identity': identity,
    'requestedAt': requestedAt.toIso8601String(),
    'dueDate': dueDate.toIso8601String(),
    'approvedAt': approvedAt?.toIso8601String(),
    'returnedAt': returnedAt?.toIso8601String(),
    'status': status,
    'requestId': requestId,
    'finePaid': finePaid,
    'finePaidAt': finePaidAt?.toIso8601String(),
  };
  int get lateDays {
    if (status != 'Disetujui' && status != 'Dikembalikan') return 0;
    final end = returnedAt ?? DateTime.now();
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final actual = DateTime(end.year, end.month, end.day);
    final days = actual.difference(due).inDays;
    return days > 0 ? days : 0;
  }
  int get fineAmount => lateDays * 1000;
  bool get isOverdue => status == 'Disetujui' && lateDays > 0;

  factory Loan.fromJson(Map<String, dynamic> j) => Loan(
    id: j['id'],
    bookId: j['bookId'],
    bookTitle: j['bookTitle'],
    borrower: j['borrower'],
    identity: j['identity'],
    requestedAt: DateTime.parse(j['requestedAt']),
    dueDate: DateTime.parse(j['dueDate']),
    status: j['status'],
    approvedAt: j['approvedAt'] == null
        ? null
        : DateTime.parse(j['approvedAt']),
    returnedAt: j['returnedAt'] == null ? null : DateTime.parse(j['returnedAt']),
    requestId: j['requestId'] as String? ?? 'LEGACY-${j['id']}',
    finePaid: j['finePaid'] as bool? ?? false,
    finePaidAt: j['finePaidAt'] == null ? null : DateTime.parse(j['finePaidAt']),
  );
}

class WelcomePage extends StatefulWidget {
  final List<AppUser> users;
  final ValueChanged<AppUser> onLogin;
  const WelcomePage({super.key, required this.users, required this.onLogin});
  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final identity = TextEditingController();
  final password = TextEditingController();
  bool hide = true;
  bool register = false;
  final name = TextEditingController();
  @override
  void dispose() {
    identity.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  void tampilkanTataTertib() {
    const aturan = <String>[
      'Mahasiswa dapat memilih 1 sampai 5 buku, lalu mengirim semuanya dalam SATU pengajuan.',
      'Selama masih ada buku dari pengajuan yang berstatus Menunggu Persetujuan atau Disetujui, mahasiswa tidak dapat membuat pengajuan baru.',
      'Setelah seluruh buku dalam pengajuan selesai (dikembalikan/ditolak/dibatalkan), mahasiswa dapat mengajukan lagi.',
      'Denda Rp1.000 per buku per hari kalender keterlambatan.',
      'Denda difinalisasi saat admin mengonfirmasi pengembalian. Admin kemudian dapat menekan Tandai denda lunas setelah menerima pembayaran.',
      'Mahasiswa tidak dapat membuat pengajuan baru selama memiliki denda yang belum lunas.',
    ];

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'TATA TERTIB PERPUSTAKAAN UIN',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: maroon,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Setiap mahasiswa wajib mematuhi tata tertib '
                  'peminjaman dan pengembalian buku berikut:',
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 16),
                ...aturan.asMap().entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.key + 1}. ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Expanded(
                          child: Text(
                            entry.value,
                            textAlign: TextAlign.justify,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup', style: TextStyle(color: maroon)),
          ),
        ],
      ),
    );
  }

  void submit() {
    final id = identity.text.trim();
    final pass = password.text;
    if (register) {
      if (name.text.trim().isEmpty || id.isEmpty || pass.length < 4) {
        message(
          context,
          'Lengkapi nama, identitas, dan password minimal 4 karakter.',
        );
        return;
      }
      if (widget.users.any((u) => u.identity == id)) {
        message(context, 'Identitas sudah terdaftar.');
        return;
      }
      final user = AppUser(
        name: name.text.trim(),
        identity: id,
        password: pass,
        role: 'mahasiswa',
      );
      widget.users.add(user);
      widget.onLogin(user);
      return;
    }
    try {
      final user = widget.users.firstWhere(
        (u) => u.identity == id && u.password == pass,
      );
      widget.onLogin(user);
    } catch (_) {
      message(context, 'Identitas atau password salah.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.local_library_rounded, size: 76, color: maroon),
              const SizedBox(height: 12),
              Text(
                'PERPUSTAKAAN UIN',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: maroon,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sistem Informasi Peminjaman Buku',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        register ? 'Buat Akun Mahasiswa' : 'Selamat Datang',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (register) ...[
                        TextField(
                          controller: name,
                          decoration: const InputDecoration(
                            labelText: 'Nama lengkap',
                            prefixIcon: Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: identity,
                        decoration: InputDecoration(
                          labelText: register
                              ? 'NIM / NIP / Email'
                              : 'NIM / Email',
                          prefixIcon: const Icon(Icons.badge),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: password,
                        obscureText: hide,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hide ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () => setState(() => hide = !hide),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: maroon,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(register ? 'Daftar Sekarang' : 'Masuk'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => register = !register),
                        child: Text(
                          register
                              ? 'Sudah punya akun? Masuk'
                              : 'Belum punya akun? Daftar mahasiswa',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: tampilkanTataTertib,
                icon: const Icon(Icons.menu_book_rounded, color: maroon),
                label: const Text(
                  'Tata Tertib Perpustakaan UIN',
                  style: TextStyle(
                    color: maroon,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Akun demo:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('Admin: admin@gmail.com / admin123'),
              const Text('Mahasiswa: 2317020018 / mhs123'),
            ],
          ),
        ),
      ),
    ),
  );
}

class AdminHome extends StatefulWidget {
  final AppUser user;
  final List<Book> books;
  final List<Loan> loans;
  final VoidCallback onChanged, onLogout;
  final ValueChanged<Book> onAddBook, onDeleteBook, onUpdateBook;
  final ValueChanged<Loan> onApprove, onReject, onReturn, onPayFine;
  const AdminHome({
    super.key,
    required this.user,
    required this.books,
    required this.loans,
    required this.onChanged,
    required this.onLogout,
    required this.onAddBook,
    required this.onDeleteBook,
    required this.onUpdateBook,
    required this.onApprove,
    required this.onReject,
    required this.onReturn,
    required this.onPayFine,
  });
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int tab = 0;
  String query = '';
  String filter = 'Semua';
  @override
  Widget build(BuildContext context) {
    final pending = widget.loans.where((l) => l.status == 'Menunggu Persetujuan').length;
    final overdue = widget.loans.where((l) => l.isOverdue || (l.fineAmount > 0 && !l.finePaid)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin Perpustakaan'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          _adminDashboard(pending, overdue),
          _bookManagement(),
          _loanManagement(),
          _report(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Buku'),
          NavigationDestination(
            icon: Icon(Icons.assignment),
            label: 'Peminjaman',
          ),
          NavigationDestination(icon: Icon(Icons.analytics), label: 'Laporan'),
        ],
      ),
    );
  }

  Widget _adminDashboard(int pending, List<Loan> overdue) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(
        'Halo, ${widget.user.name}',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      const Text('Ringkasan aktivitas perpustakaan'),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          stat('Judul Buku', '${widget.books.length}', Icons.menu_book),
          stat(
            'Total Eksemplar',
            '${widget.books.fold<int>(0, (s, b) => s + b.stock)}',
            Icons.library_books,
          ),
          stat('Menunggu', '$pending', Icons.hourglass_top),
          stat('Transaksi', '${widget.loans.length}', Icons.receipt_long),
          stat('Terlambat', '${overdue.where((l) => l.isOverdue).length}', Icons.notifications_active),
          stat('Denda belum lunas', 'Rp${overdue.where((l) => !l.finePaid).fold<int>(0, (sum, l) => sum + l.fineAmount)}', Icons.payments),
        ],
      ),
      const SizedBox(height: 22),
      if (overdue.isNotEmpty) ...[
        const SizedBox(height: 18),
        sectionTitle('Notifikasi keterlambatan / denda'),
        ...overdue.map((l) => loanTile(l, admin: true, actions: true)),
      ],
      sectionTitle('Peminjaman terbaru'),
      ...widget.loans.reversed.take(5).map((l) => loanTile(l, admin: true)),
      if (widget.loans.isEmpty)
        const EmptyState('Belum ada transaksi peminjaman.'),
    ],
  );
  Widget _bookManagement() {
    final data = widget.books
        .where(
          (b) => '${b.title} ${b.author} ${b.category}'.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari judul, penulis, kategori...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => editBook(),
                icon: const Icon(Icons.add),
                tooltip: 'Tambah buku',
              ),
            ],
          ),
        ),
        Expanded(
          child: data.isEmpty
              ? const EmptyState('Buku tidak ditemukan.')
              : ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (_, i) {
                    final b = data[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: BookCover(book: b, width: 42, height: 56),
                        title: Text(
                          b.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${b.author} • ${b.category}\nTerbit ${b.year} • Stok tersedia: ${b.stock}',
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit')
                              editBook(book: b);
                            else
                              deleteBook(b);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit buku'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus buku'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> editBook({Book? book}) async {
    final title = TextEditingController(text: book?.title ?? '');
    final author = TextEditingController(text: book?.author ?? '');
    final category = TextEditingController(text: book?.category ?? '');
    final year = TextEditingController(
      text: '${book?.year ?? DateTime.now().year}',
    );
    final stock = TextEditingController(text: '${book?.stock ?? 1}');
    final desc = TextEditingController(text: book?.description ?? '');
    final key = GlobalKey<FormState>();
    String? imagePath = book?.imagePath;
    bool isAsset = book?.isAsset ?? true;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(book == null ? 'Tambah Buku' : 'Edit Buku'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: key,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (imagePath != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 110,
                          height: 145,
                          child: AppImage(imagePath!, isAsset: isAsset),
                        ),
                      )
                    else
                      Container(
                        width: 110,
                        height: 145,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE5E5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          size: 42,
                          color: maroon,
                        ),
                      ),
                    TextButton.icon(
                      onPressed: () async {
                        try {
                          final selected = await ImageStore.pick();
                          if (selected != null) {
                            setDialogState(() {
                              imagePath = selected;
                              isAsset = false;
                            });
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Gagal memilih sampul: $e'),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        imagePath == null
                            ? 'Pilih sampul buku'
                            : 'Ganti sampul',
                      ),
                    ),
                    field(title, 'Judul buku'),
                    field(author, 'Penulis'),
                    field(category, 'Kategori'),
                    Row(
                      children: [
                        Expanded(child: field(year, 'Tahun', number: true)),
                        const SizedBox(width: 10),
                        Expanded(child: field(stock, 'Stok', number: true)),
                      ],
                    ),
                    field(desc, 'Deskripsi', lines: 3),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (key.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result == true) {
      if (book == null) {
        widget.onAddBook(
          Book(
            id: widget.books.fold<int>(0, (m, b) => b.id > m ? b.id : m) + 1,
            title: title.text.trim(),
            author: author.text.trim(),
            category: category.text.trim(),
            year: int.parse(year.text),
            stock: int.parse(stock.text),
            description: desc.text.trim(),
            imagePath: imagePath,
            isAsset: isAsset,
          ),
        );
      } else {
        book.title = title.text.trim();
        book.author = author.text.trim();
        book.category = category.text.trim();
        book.year = int.parse(year.text);
        book.stock = int.parse(stock.text);
        book.description = desc.text.trim();
        book.imagePath = imagePath;
        book.isAsset = isAsset;
        widget.onUpdateBook(book);
      }
      setState(() {});
    }
    // Jangan dispose controller di sini.
    // showDialog dapat selesai sebelum widget dialog benar-benar dilepas.
    // Dispose terlalu cepat menyebabkan "used after being disposed".
  }

  Future<void> deleteBook(Book b) async {
    final ok = await confirm(
      context,
      'Hapus Buku',
      'Hapus “${b.title}” dari katalog?',
    );
    if (ok) {
      if (widget.loans.any(
        (l) =>
            l.bookId == b.id &&
            (l.status == 'Disetujui' || l.status == 'Menunggu Persetujuan'),
      )) {
        message(context, 'Buku masih memiliki transaksi aktif.');
        return;
      }
      widget.onDeleteBook(b);
      setState(() {});
    }
  }

  Widget _loanManagement() {
    final filtered = widget.loans
        .where((l) => filter == 'Semua' || (filter == 'Terlambat' ? l.isOverdue : filter == 'Denda Belum Lunas' ? (l.fineAmount > 0 && !l.finePaid) : l.status == filter))
        .toList()
        .reversed
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: DropdownButtonFormField<String>(
            value: filter,
            decoration: const InputDecoration(
              labelText: 'Filter status',
              border: OutlineInputBorder(),
            ),
            items: [
              'Semua',
              'Menunggu Persetujuan',
              'Disetujui',
              'Ditolak',
              'Dikembalikan',
              'Dibatalkan',
              'Terlambat',
              'Denda Belum Lunas',
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() => filter = v ?? 'Semua'),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyState('Tidak ada transaksi pada status ini.')
              : ListView(
                  children: filtered
                      .map((l) => loanTile(l, admin: true, actions: true))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _report() {
    final returned = widget.loans
        .where((l) => l.status == 'Dikembalikan')
        .length;
    final active = widget.loans.where((l) => l.status == 'Disetujui').length;
    final rejected = widget.loans.where((l) => l.status == 'Ditolak').length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        sectionTitle('Laporan perpustakaan'),
        stat('Total transaksi', '${widget.loans.length}', Icons.receipt),
        stat('Sedang dipinjam', '$active', Icons.bookmark),
        stat('Sudah kembali', '$returned', Icons.assignment_turned_in),
        stat('Ditolak', '$rejected', Icons.cancel),
        stat('Total denda', 'Rp${widget.loans.fold<int>(0, (sum, l) => sum + l.fineAmount)}', Icons.payments),
        stat('Belum lunas', 'Rp${widget.loans.where((l) => !l.finePaid).fold<int>(0, (sum, l) => sum + l.fineAmount)}', Icons.warning),
        const SizedBox(height: 12),
        sectionTitle('Stok buku'),
        ...widget.books.map(
          (b) => ListTile(
            title: Text(b.title),
            subtitle: Text('${b.category} • ${b.author}'),
            trailing: Text(
              '${b.stock} eks.',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget loanTile(Loan l, {required bool admin, bool actions = false}) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book, color: maroon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.bookTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              StatusChip(l.status),
            ],
          ),
          const SizedBox(height: 5),
          Text('Peminjam: ${l.borrower} (${l.identity})'),
          if (l.requestId.isNotEmpty) Text('Kode pengajuan: ${l.requestId}', style: const TextStyle(color: Colors.black54, fontSize: 11)),
          Text(
            'Ajukan: ${date(l.requestedAt)} • Batas kembali: ${date(l.dueDate)}',
          ),
          if (l.approvedAt != null) Text('Disetujui: ${date(l.approvedAt!)}'),
          if (l.returnedAt != null) Text('Dikembalikan: ${date(l.returnedAt!)}'),
          if (l.isOverdue) Text('NOTIFIKASI: Terlambat ${l.lateDays} hari. Denda berjalan Rp${l.fineAmount}.', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          if (l.fineAmount > 0) Text('Denda: Rp${l.fineAmount} • ${l.finePaid ? 'LUNAS' : 'BELUM DIBAYAR'}', style: TextStyle(color: l.finePaid ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
          if (l.finePaidAt != null) Text('Dibayar: ${date(l.finePaidAt!)}'),
          if (actions && l.status == 'Menunggu Persetujuan')
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => widget.onReject(l),
                  child: const Text('Tolak'),
                ),
                FilledButton(
                  onPressed: () => widget.onApprove(l),
                  style: FilledButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Setujui'),
                ),
              ],
            ),
          if (actions && l.status == 'Dikembalikan' && l.fineAmount > 0 && !l.finePaid)
            Align(alignment: Alignment.centerRight, child: FilledButton.icon(onPressed: () async { if (await confirm(context, 'Konfirmasi pembayaran denda', 'Tandai denda Rp${l.fineAmount} untuk ${l.borrower} sebagai sudah dibayar?')) widget.onPayFine(l); }, icon: const Icon(Icons.payments), label: const Text('Tandai denda lunas'))),
          if (actions && l.status == 'Disetujui')
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () async {
                  if (await confirm(
                    context,
                    'Konfirmasi pengembalian',
                    'Pastikan buku “${l.bookTitle}” sudah diterima dalam kondisi baik.',
                  ))
                    widget.onReturn(l);
                },
                icon: const Icon(Icons.check),
                label: const Text('Konfirmasi kembali'),
              ),
            ),
        ],
      ),
    ),
  );
}

class StudentHome extends StatefulWidget {
  final AppUser user;
  final List<Book> books;
  final List<Loan> loans;
  final VoidCallback onChanged, onLogout;
  final void Function(List<Book>, DateTime) onBorrow;
  final ValueChanged<Loan> onCancel;
  const StudentHome({
    super.key,
    required this.user,
    required this.books,
    required this.loans,
    required this.onChanged,
    required this.onBorrow,
    required this.onCancel,
    required this.onLogout,
  });
  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int tab = 0;
  String query = '';
  String category = 'Semua';
  final Set<int> selectedBookIds = {};
  List<String> get categories => [
    'Semua',
    ...widget.books.map((b) => b.category).toSet().toList(),
  ];
  List<Loan> get myLoans => widget.loans
      .where((l) => l.identity == widget.user.identity)
      .toList()
      .reversed
      .toList();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Perpustakaan UIN'),
      actions: [
        IconButton(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          tooltip: 'Keluar',
        ),
      ],
    ),
    body: IndexedStack(
      index: tab,
      children: [_catalog(), _myLoans(), _profile()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.menu_book), label: 'Katalog'),
        NavigationDestination(
          icon: Icon(Icons.assignment),
          label: 'Pinjaman Saya',
        ),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
      ],
    ),
  );
  Widget _catalog() {
    final data = widget.books
        .where(
          (b) =>
              b.title.toLowerCase().contains(query.toLowerCase()) ||
              b.author.toLowerCase().contains(query.toLowerCase()) ||
              b.category.toLowerCase().contains(query.toLowerCase()),
        )
        .where((b) => category == 'Semua' || b.category == category)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, ${widget.user.name.split(' ').first} 👋',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Text('Temukan buku untuk mendukung kegiatan belajarmu.'),
              const SizedBox(height: 8),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Cari judul, penulis, atau kategori...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: categories
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: category == c,
                            onSelected: (_) => setState(() => category = c),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: data.isEmpty
              ? const EmptyState('Buku tidak ditemukan.')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: data.length,
                  itemBuilder: (_, i) {
                    final b = data[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BookCover(book: b, width: 76, height: 100),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    b.author,
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text('${b.category} • ${b.year}'),
                                  Text(
                                    b.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 7),
                                  Row(
                                    children: [
                                      Text(
                                        'Stok: ${b.stock}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: b.stock > 0
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                      const Spacer(),
                                      OutlinedButton.icon(
                                        onPressed: b.stock > 0 ? () => setState(() { if (selectedBookIds.contains(b.id)) { selectedBookIds.remove(b.id); } else if (selectedBookIds.length < 5) { selectedBookIds.add(b.id); } else { message(context, 'Maksimal 5 buku dalam satu pengajuan.'); } }) : null,
                                        icon: Icon(selectedBookIds.contains(b.id) ? Icons.check_circle : Icons.add),
                                        label: Text(selectedBookIds.contains(b.id) ? 'Dipilih' : 'Pilih'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (selectedBookIds.isNotEmpty) Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => borrowSelected(), icon: const Icon(Icons.send), label: Text('Ajukan ${selectedBookIds.length} buku sekaligus')))),
      ],
    );
  }

  Future<void> borrowSelected() async {
    final active = widget.loans.where((l) => l.identity == widget.user.identity && (l.status == 'Menunggu Persetujuan' || l.status == 'Disetujui')).toList();
    if (active.isNotEmpty) { message(context, 'Kamu masih memiliki pengajuan/peminjaman aktif. Selesaikan seluruh buku dalam pengajuan tersebut sebelum mengajukan lagi.'); return; }
    if (widget.loans.any((l) => l.identity == widget.user.identity && l.fineAmount > 0 && !l.finePaid)) { message(context, 'Lunasi denda terlebih dahulu sebelum mengajukan peminjaman baru.'); return; }
    if (selectedBookIds.isEmpty) { message(context, 'Pilih minimal satu buku.'); return; }
    final selectedBooks = widget.books.where((b) => selectedBookIds.contains(b.id)).toList();
    if (selectedBooks.any((b) => b.stock < 1)) { message(context, 'Ada buku yang stoknya habis.'); return; }
    final due = DateTime.now().add(const Duration(days: 7));
    final selected = await showDatePicker(context: context, initialDate: due, firstDate: DateTime.now().add(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 30)), helpText: 'Pilih tanggal pengembalian untuk seluruh buku');
    if (selected == null) return;
    widget.onBorrow(selectedBooks, selected);
    setState(() => selectedBookIds.clear());
    message(context, 'Pengajuan ${selectedBooks.length} buku berhasil dikirim sebagai satu transaksi. Menunggu persetujuan admin.');
    setState(() => tab = 1);
  }

  Widget _myLoans() => myLoans.isEmpty
      ? const EmptyState('Kamu belum memiliki riwayat peminjaman.')
      : ListView(
          padding: const EdgeInsets.all(14),
          children: myLoans
              .map(
                (l) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.bookTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            StatusChip(l.status),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text('Tanggal pengajuan: ${date(l.requestedAt)}'),
                        Text('Batas pengembalian: ${date(l.dueDate)}'),
                        if (l.isOverdue) Text('TERLAMBAT ${l.lateDays} HARI • Denda berjalan Rp${l.fineAmount}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        if (l.fineAmount > 0) Text('Denda: Rp${l.fineAmount} • ${l.finePaid ? 'Lunas' : 'Menunggu pembayaran admin'}', style: TextStyle(color: l.finePaid ? Colors.green : Colors.red)),
                        if (l.returnedAt != null)
                          Text('Tanggal kembali: ${date(l.returnedAt!)}'),
                        if (l.status == 'Menunggu Persetujuan')
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () async {
                                if (await confirm(
                                  context,
                                  'Batalkan permintaan',
                                  'Yakin membatalkan permintaan buku ini?',
                                ))
                                  widget.onCancel(l);
                              },
                              child: const Text('Batalkan permintaan'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
  Widget _profile() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const CircleAvatar(
        radius: 42,
        backgroundColor: Color(0xFFFFE5E5),
        child: Icon(Icons.person, size: 48, color: maroon),
      ),
      const SizedBox(height: 14),
      Text(
        widget.user.name,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      Text(widget.user.identity, textAlign: TextAlign.center),
      const SizedBox(height: 20),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Total transaksi'),
              trailing: Text('${myLoans.length}'),
            ),
            ListTile(
              leading: const Icon(Icons.hourglass_top),
              title: const Text('Menunggu persetujuan'),
              trailing: Text(
                '${myLoans.where((l) => l.status == 'Menunggu Persetujuan').length}',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark),
              title: const Text('Buku sedang dipinjam'),
              trailing: Text(
                '${myLoans.where((l) => l.status == 'Disetujui').length}',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: widget.onLogout,
        icon: const Icon(Icons.logout),
        label: const Text('Keluar akun'),
      ),
    ],
  );
}

Widget field(
  TextEditingController c,
  String label, {
  bool number = false,
  int lines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextFormField(
    controller: c,
    keyboardType: number ? TextInputType.number : TextInputType.text,
    maxLines: lines,
    validator: (v) {
      if (v == null || v.trim().isEmpty) return '$label wajib diisi';
      if (number && int.tryParse(v) == null) return 'Masukkan angka yang valid';
      if (number && int.parse(v) < 0) return 'Tidak boleh negatif';
      return null;
    },
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  ),
);
Widget stat(String label, String value, IconData icon) => SizedBox(
  width: 160,
  child: Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: maroon, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(label, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    ),
  ),
);
Widget sectionTitle(String s) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Text(
    s,
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
  ),
);
String date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
void message(BuildContext context, String s) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
Future<bool> confirm(BuildContext context, String title, String body) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    ) ??
    false;

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final color = status == 'Disetujui'
        ? Colors.green
        : status == 'Dikembalikan'
        ? Colors.blue
        : status == 'Ditolak' || status == 'Dibatalkan'
        ? Colors.red
        : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class BookCover extends StatelessWidget {
  final Book book;
  final double width;
  final double height;

  const BookCover({
    super.key,
    required this.book,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = switch (book.category.toLowerCase()) {
      'teknologi' => const [Color(0xFF173B5E), Color(0xFF3977A5)],
      'sistem informasi' => const [Color(0xFF4A315F), Color(0xFF89649E)],
      'referensi' => const [Color(0xFF73512C), Color(0xFFB88A4B)],
      _ => const [Color(0xFF7B3434), Color(0xFFC26A59)],
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: height,
        child: book.imagePath != null && book.imagePath!.isNotEmpty
            ? AppImage(book.imagePath!, isAsset: book.isAsset)
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
                  ),
                ),
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      book.category.toLowerCase() == 'referensi'
                          ? Icons.auto_stories
                          : Icons.menu_book_rounded,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 19,
                    ),
                    Text(
                      book.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 9,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 7,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_outlined, size: 54, color: Colors.black38),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}
