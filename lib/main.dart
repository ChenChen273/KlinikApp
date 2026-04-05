import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// ─────────────────────────────────────────
// MAIN
// ─────────────────────────────────────────

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Klinik Sehat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF0F4FF),
      ),
      home: const MainPage(),
    );
  }
}

class Dokter {
  final String id;
  final String nama;
  final String spesialis;
  final String foto;
  final List<String> jadwal;
  final double rating;
  final String pendidikan;
  final String pengalaman;
  final String tentang;

  const Dokter({
    required this.id,
    required this.nama,
    required this.spesialis,
    required this.foto,
    required this.jadwal,
    required this.rating,
    required this.pendidikan,
    required this.pengalaman,
    required this.tentang,
  });
}

class Reservasi {
  final String id;
  final String namaPasien;
  final String dokterId;
  final String dokterNama;
  final String tanggal;
  final String jam;
  final String keluhan;
  String status;

  Reservasi({
    required this.id,
    required this.namaPasien,
    required this.dokterId,
    required this.dokterNama,
    required this.tanggal,
    required this.jam,
    required this.keluhan,
    this.status = 'Menunggu',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'namaPasien': namaPasien,
        'dokterId': dokterId,
        'dokterNama': dokterNama,
        'tanggal': tanggal,
        'jam': jam,
        'keluhan': keluhan,
        'status': status,
      };

  factory Reservasi.fromJson(Map<String, dynamic> json) => Reservasi(
        id: json['id'],
        namaPasien: json['namaPasien'],
        dokterId: json['dokterId'],
        dokterNama: json['dokterNama'],
        tanggal: json['tanggal'],
        jam: json['jam'],
        keluhan: json['keluhan'],
        status: json['status'],
      );
}

class Obat {
  final String id;
  final String nama;
  final String kategori;
  final String dosis;
  final String keterangan;
  final String icon;

  const Obat({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.dosis,
    required this.keterangan,
    required this.icon,
  });
}

class Ulasan {
  final String id;
  final String dokterId;
  final String namaPengguna;
  final double rating;
  final String komentar;
  final String tanggal;

  Ulasan({
    required this.id,
    required this.dokterId,
    required this.namaPengguna,
    required this.rating,
    required this.komentar,
    required this.tanggal,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dokterId': dokterId,
        'namaPengguna': namaPengguna,
        'rating': rating,
        'komentar': komentar,
        'tanggal': tanggal,
      };

  factory Ulasan.fromJson(Map<String, dynamic> json) => Ulasan(
        id: json['id'],
        dokterId: json['dokterId'],
        namaPengguna: json['namaPengguna'],
        rating: (json['rating'] as num).toDouble(),
        komentar: json['komentar'],
        tanggal: json['tanggal'],
      );
}

class ProfilPasien {
  final String nama;
  final String tanggalLahir;
  final String jenisKelamin;
  final String golonganDarah;
  final String noTelepon;
  final String alamat;
  final String alergi;
  final String penyakitKronis;

  const ProfilPasien({
    this.nama = '',
    this.tanggalLahir = '',
    this.jenisKelamin = 'Laki-laki',
    this.golonganDarah = 'A',
    this.noTelepon = '',
    this.alamat = '',
    this.alergi = '',
    this.penyakitKronis = '',
  });

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'tanggalLahir': tanggalLahir,
        'jenisKelamin': jenisKelamin,
        'golonganDarah': golonganDarah,
        'noTelepon': noTelepon,
        'alamat': alamat,
        'alergi': alergi,
        'penyakitKronis': penyakitKronis,
      };

  factory ProfilPasien.fromJson(Map<String, dynamic> json) => ProfilPasien(
        nama: json['nama'] ?? '',
        tanggalLahir: json['tanggalLahir'] ?? '',
        jenisKelamin: json['jenisKelamin'] ?? 'Laki-laki',
        golonganDarah: json['golonganDarah'] ?? 'A',
        noTelepon: json['noTelepon'] ?? '',
        alamat: json['alamat'] ?? '',
        alergi: json['alergi'] ?? '',
        penyakitKronis: json['penyakitKronis'] ?? '',
      );

  ProfilPasien copyWith({
    String? nama,
    String? tanggalLahir,
    String? jenisKelamin,
    String? golonganDarah,
    String? noTelepon,
    String? alamat,
    String? alergi,
    String? penyakitKronis,
  }) =>
      ProfilPasien(
        nama: nama ?? this.nama,
        tanggalLahir: tanggalLahir ?? this.tanggalLahir,
        jenisKelamin: jenisKelamin ?? this.jenisKelamin,
        golonganDarah: golonganDarah ?? this.golonganDarah,
        noTelepon: noTelepon ?? this.noTelepon,
        alamat: alamat ?? this.alamat,
        alergi: alergi ?? this.alergi,
        penyakitKronis: penyakitKronis ?? this.penyakitKronis,
      );

  int get umur {
    if (tanggalLahir.isEmpty) return 0;
    try {
      final parts = tanggalLahir.split('-');
      final lahir = DateTime(
          int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final now = DateTime.now();
      int age = now.year - lahir.year;
      if (now.month < lahir.month ||
          (now.month == lahir.month && now.day < lahir.day)) age--;
      return age;
    } catch (_) {
      return 0;
    }
  }
}

// ─────────────────────────────────────────
// DATA STATIS
// ─────────────────────────────────────────

const List<Dokter> dataDokter = [
  Dokter(
    id: 'd1',
    nama: 'dr. Anisa Putri, Sp.U',
    spesialis: 'Umum',
    foto: 'A',
    jadwal: ['Senin 08:00-12:00', 'Rabu 08:00-12:00', 'Jumat 08:00-12:00'],
    rating: 4.9,
    pendidikan: 'FK Universitas Indonesia (2012), Sp. Umum UI (2016)',
    pengalaman: '8 Tahun',
    tentang:
        'Dokter umum berpengalaman dengan keahlian dalam pemeriksaan komprehensif, penanganan penyakit akut, dan konsultasi kesehatan preventif.',
  ),
  Dokter(
    id: 'd2',
    nama: 'dr. Budi Santoso, Sp.PD',
    spesialis: 'Penyakit Dalam',
    foto: 'B',
    jadwal: ['Selasa 09:00-13:00', 'Kamis 09:00-13:00'],
    rating: 4.8,
    pendidikan: 'FK Universitas Gadjah Mada (2010), Sp.PD RSCM (2015)',
    pengalaman: '11 Tahun',
    tentang:
        'Spesialis penyakit dalam dengan fokus pada diabetes, hipertensi, gangguan metabolik, dan penyakit degeneratif.',
  ),
  Dokter(
    id: 'd3',
    nama: 'dr. Citra Dewi, Sp.A',
    spesialis: 'Anak',
    foto: 'C',
    jadwal: ['Senin 13:00-17:00', 'Rabu 13:00-17:00', 'Sabtu 08:00-12:00'],
    rating: 4.9,
    pendidikan: 'FK Universitas Airlangga (2013), Sp.A RSUD Dr. Soetomo (2018)',
    pengalaman: '7 Tahun',
    tentang:
        'Dokter spesialis anak yang berfokus pada tumbuh kembang, nutrisi anak, imunisasi, dan penanganan penyakit pediatri.',
  ),
  Dokter(
    id: 'd4',
    nama: 'dr. Dimas Arya, Sp.B',
    spesialis: 'Bedah',
    foto: 'D',
    jadwal: ['Selasa 13:00-17:00', 'Jumat 13:00-17:00'],
    rating: 4.7,
    pendidikan:
        'FK Universitas Padjadjaran (2009), Sp.B RS Hasan Sadikin (2014)',
    pengalaman: '12 Tahun',
    tentang:
        'Spesialis bedah umum dengan keahlian dalam bedah laparoskopi, appendektomi, dan penanganan luka kompleks.',
  ),
  Dokter(
    id: 'd5',
    nama: 'dr. Eva Lestari, Sp.KK',
    spesialis: 'Kulit & Kelamin',
    foto: 'E',
    jadwal: ['Senin 08:00-12:00', 'Kamis 13:00-17:00', 'Sabtu 13:00-17:00'],
    rating: 4.8,
    pendidikan:
        'FK Universitas Diponegoro (2011), Sp.KK RSUP Dr. Kariadi (2016)',
    pengalaman: '9 Tahun',
    tentang:
        'Dokter kulit dengan spesialisasi dermatologi klinis, estetika kulit, penanganan akne, dan penyakit kulit menular.',
  ),
];

const List<Obat> dataObat = [
  Obat(
      id: 'o1',
      nama: 'Paracetamol',
      kategori: 'Analgesik',
      dosis: '500mg',
      keterangan: 'Pereda demam dan nyeri ringan hingga sedang.',
      icon: '💊'),
  Obat(
      id: 'o2',
      nama: 'Amoxicillin',
      kategori: 'Antibiotik',
      dosis: '500mg',
      keterangan: 'Antibiotik untuk infeksi bakteri ringan hingga sedang.',
      icon: '💉'),
  Obat(
      id: 'o3',
      nama: 'Antasida',
      kategori: 'Lambung',
      dosis: '200mg',
      keterangan: 'Menetralkan asam lambung dan meredakan maag.',
      icon: '🧪'),
  Obat(
      id: 'o4',
      nama: 'Cetirizine',
      kategori: 'Antihistamin',
      dosis: '10mg',
      keterangan: 'Mengatasi alergi, gatal, dan pilek alergi.',
      icon: '💊'),
  Obat(
      id: 'o5',
      nama: 'Vitamin C',
      kategori: 'Vitamin',
      dosis: '500mg',
      keterangan: 'Meningkatkan daya tahan tubuh dan antioksidan.',
      icon: '🍊'),
  Obat(
      id: 'o6',
      nama: 'Omeprazole',
      kategori: 'Lambung',
      dosis: '20mg',
      keterangan: 'Mengurangi produksi asam lambung berlebih.',
      icon: '🧪'),
];

// ─────────────────────────────────────────
// PROVIDERS
// ─────────────────────────────────────────

final bottomNavProvider = StateProvider<int>((ref) => 0);

// Search & Filter provider
final searchDokterProvider = StateProvider<String>((ref) => '');
final filterSpesialisProvider = StateProvider<String>((ref) => 'Semua');

final filteredDokterProvider = Provider<List<Dokter>>((ref) {
  final query = ref.watch(searchDokterProvider).toLowerCase();
  final filter = ref.watch(filterSpesialisProvider);
  return dataDokter.where((d) {
    final matchSearch = d.nama.toLowerCase().contains(query) ||
        d.spesialis.toLowerCase().contains(query);
    final matchFilter = filter == 'Semua' || d.spesialis == filter;
    return matchSearch && matchFilter;
  }).toList();
});

// Reservasi provider
final reservasiProvider =
    StateNotifierProvider<ReservasiNotifier, List<Reservasi>>(
  (ref) => ReservasiNotifier(),
);

class ReservasiNotifier extends StateNotifier<List<Reservasi>> {
  ReservasiNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('reservasi');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      state = decoded.map((e) => Reservasi.fromJson(e)).toList();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
        'reservasi', jsonEncode(state.map((e) => e.toJson()).toList()));
  }

  Future<void> tambah(Reservasi r) async {
    state = [...state, r];
    await _save();
  }

  Future<void> hapus(String id) async {
    state = state.where((r) => r.id != id).toList();
    await _save();
  }

  Future<void> ubahStatus(String id, String status) async {
    state = state.map((r) {
      if (r.id == id) {
        r.status = status;
        return r;
      }
      return r;
    }).toList();
    await _save();
  }
}

// Ulasan provider
final ulasanProvider = StateNotifierProvider<UlasanNotifier, List<Ulasan>>(
  (ref) => UlasanNotifier(),
);

class UlasanNotifier extends StateNotifier<List<Ulasan>> {
  UlasanNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('ulasan');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      state = decoded.map((e) => Ulasan.fromJson(e)).toList();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
        'ulasan', jsonEncode(state.map((e) => e.toJson()).toList()));
  }

  Future<void> tambah(Ulasan u) async {
    state = [...state, u];
    await _save();
  }

  Future<void> hapus(String id) async {
    state = state.where((u) => u.id != id).toList();
    await _save();
  }

  List<Ulasan> getByDokter(String dokterId) =>
      state.where((u) => u.dokterId == dokterId).toList();

  double getRatingDokter(String dokterId) {
    final list = getByDokter(dokterId);
    if (list.isEmpty) return 0;
    return list.map((u) => u.rating).reduce((a, b) => a + b) / list.length;
  }
}

// Profil Pasien provider
final profilProvider = StateNotifierProvider<ProfilNotifier, ProfilPasien>(
  (ref) => ProfilNotifier(),
);

class ProfilNotifier extends StateNotifier<ProfilPasien> {
  ProfilNotifier() : super(const ProfilPasien()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('profil');
    if (raw != null) {
      state = ProfilPasien.fromJson(jsonDecode(raw));
    }
  }

  Future<void> simpan(ProfilPasien profil) async {
    state = profil;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('profil', jsonEncode(profil.toJson()));
  }
}

// ─────────────────────────────────────────
// MAIN PAGE
// ─────────────────────────────────────────

class MainPage extends ConsumerWidget {
  const MainPage({super.key});

  static const pages = [
    DashboardPage(),
    DokterPage(),
    ReservasiPage(),
    ObatPage(),
    ProfilPage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavProvider);

    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
                color: Colors.blue.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, -4))
          ],
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (i) =>
              ref.read(bottomNavProvider.notifier).state = i,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFF1565C0).withOpacity(0.12),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: Color(0xFF1565C0)),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.medical_services_outlined),
              selectedIcon:
                  Icon(Icons.medical_services, color: Color(0xFF1565C0)),
              label: 'Dokter',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon:
                  Icon(Icons.calendar_month, color: Color(0xFF1565C0)),
              label: 'Reservasi',
            ),
            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
              selectedIcon: Icon(Icons.medication, color: Color(0xFF1565C0)),
              label: 'Obat & Resep',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person, color: Color(0xFF1565C0)),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// DASHBOARD PAGE
// ─────────────────────────────────────────

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservasiList = ref.watch(reservasiProvider);
    final profil = ref.watch(profilProvider);
    final menunggu = reservasiList.where((r) => r.status == 'Menunggu').length;
    final selesai = reservasiList.where((r) => r.status == 'Selesai').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF1565C0),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.local_hospital,
                                  color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Klinik Sehat',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profil.nama.isNotEmpty
                              ? 'Selamat datang, ${profil.nama}! 👋'
                              : 'Selamat datang! 👋',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.95),
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kesehatan Anda adalah prioritas kami.',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats
                  Row(
                    children: [
                      Expanded(
                          child: _StatCard(
                              icon: Icons.people,
                              label: 'Total Dokter',
                              value: '${dataDokter.length}',
                              color: const Color(0xFF1565C0))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _StatCard(
                              icon: Icons.calendar_today,
                              label: 'Reservasi',
                              value: '${reservasiList.length}',
                              color: const Color(0xFF0097A7))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _StatCard(
                              icon: Icons.pending_actions,
                              label: 'Menunggu',
                              value: '$menunggu',
                              color: const Color(0xFFF57C00))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _StatCard(
                              icon: Icons.check_circle,
                              label: 'Selesai',
                              value: '$selesai',
                              color: const Color(0xFF2E7D32))),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Layanan
                  const SectionTitle(title: 'Layanan Klinik'),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1,
                    children: const [
                      _LayananCard(
                          icon: Icons.vaccines,
                          label: 'Vaksinasi',
                          color: Color(0xFF1565C0)),
                      _LayananCard(
                          icon: Icons.monitor_heart,
                          label: 'Pemeriksaan',
                          color: Color(0xFF00897B)),
                      _LayananCard(
                          icon: Icons.child_care,
                          label: 'Anak',
                          color: Color(0xFFE53935)),
                      _LayananCard(
                          icon: Icons.psychology,
                          label: 'Konsultasi',
                          color: Color(0xFF7B1FA2)),
                      _LayananCard(
                          icon: Icons.biotech,
                          label: 'Lab',
                          color: Color(0xFFF57C00)),
                      _LayananCard(
                          icon: Icons.healing,
                          label: 'UGD',
                          color: Color(0xFF0097A7)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SectionTitle(title: 'Dokter Tersedia Hari Ini'),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _DokterMiniCard(
                dokter: dataDokter[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          DokterDetailPage(dokter: dataDokter[index])),
                ),
              ),
              childCount: dataDokter.length > 3 ? 3 : dataDokter.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// DOKTER PAGE (dengan Search & Filter)
// ─────────────────────────────────────────

class DokterPage extends ConsumerStatefulWidget {
  const DokterPage({super.key});

  @override
  ConsumerState<DokterPage> createState() => _DokterPageState();
}

class _DokterPageState extends ConsumerState<DokterPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  static const spesialisList = [
    'Semua',
    'Umum',
    'Penyakit Dalam',
    'Anak',
    'Bedah',
    'Kulit & Kelamin'
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500))
      ..forward();
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ref.watch(filteredDokterProvider);
    final filterAktif = ref.watch(filterSpesialisProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        title: const Text('Dokter & Jadwal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            // Search bar
            Container(
              color: const Color(0xFF1565C0),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: TextField(
                onChanged: (v) =>
                    ref.read(searchDokterProvider.notifier).state = v,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cari dokter atau spesialisasi...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                  prefixIcon:
                      Icon(Icons.search, color: Colors.white.withOpacity(0.8)),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.15),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),

            // Filter chip spesialis
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                itemCount: spesialisList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final sp = spesialisList[index];
                  final isActive = filterAktif == sp;
                  return GestureDetector(
                    onTap: () =>
                        ref.read(filterSpesialisProvider.notifier).state = sp,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            isActive ? const Color(0xFF1565C0) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isActive
                              ? const Color(0xFF1565C0)
                              : const Color(0xFFCCCCCC),
                        ),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                    color: const Color(0xFF1565C0)
                                        .withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2))
                              ]
                            : [],
                      ),
                      child: Text(
                        sp,
                        style: TextStyle(
                          color:
                              isActive ? Colors.white : const Color(0xFF555555),
                          fontSize: 12,
                          fontWeight:
                              isActive ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),

            // Result count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${filtered.length} dokter ditemukan',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),

            // List dokter
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 60, color: Colors.grey.withOpacity(0.4)),
                          const SizedBox(height: 12),
                          Text('Dokter tidak ditemukan',
                              style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => _DokterCard(
                        dokter: filtered[index],
                        onDetailTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  DokterDetailPage(dokter: filtered[index])),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// DOKTER DETAIL PAGE
// ─────────────────────────────────────────

class DokterDetailPage extends ConsumerStatefulWidget {
  final Dokter dokter;
  const DokterDetailPage({super.key, required this.dokter});

  @override
  ConsumerState<DokterDetailPage> createState() => _DokterDetailPageState();
}

class _DokterDetailPageState extends ConsumerState<DokterDetailPage> {
  double _ratingInput = 5;
  final _komentarCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();

  @override
  void dispose() {
    _komentarCtrl.dispose();
    _namaCtrl.dispose();
    super.dispose();
  }

  void _submitUlasan() {
    if (_komentarCtrl.text.trim().isEmpty || _namaCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Nama dan komentar tidak boleh kosong'),
            backgroundColor: Colors.red),
      );
      return;
    }
    ref.read(ulasanProvider.notifier).tambah(Ulasan(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          dokterId: widget.dokter.id,
          namaPengguna: _namaCtrl.text.trim(),
          rating: _ratingInput,
          komentar: _komentarCtrl.text.trim(),
          tanggal: _formatTanggal(DateTime.now()),
        ));
    _komentarCtrl.clear();
    _namaCtrl.clear();
    setState(() => _ratingInput = 5);
    Navigator.pop(context); // tutup bottom sheet jika ada
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Ulasan berhasil ditambahkan!'),
          backgroundColor: Color(0xFF1565C0)),
    );
  }

  String _formatTanggal(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';

  void _showFormUlasan() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tulis Ulasan',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1565C0))),
              const SizedBox(height: 16),
              TextField(
                controller: _namaCtrl,
                decoration: _inputDeco('Nama Anda', Icons.person),
              ),
              const SizedBox(height: 12),
              const Text('Rating:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              Row(
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return GestureDetector(
                    onTap: () =>
                        setModalState(() => _ratingInput = star.toDouble()),
                    child: Icon(
                      Icons.star,
                      color: star <= _ratingInput
                          ? Colors.amber
                          : Colors.grey.shade300,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _komentarCtrl,
                maxLines: 3,
                decoration: _inputDeco('Komentar Anda', Icons.comment),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitUlasan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Kirim Ulasan',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1565C0), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );

  @override
  Widget build(BuildContext context) {
    final ulasanList = ref.watch(ulasanProvider);
    final ulasanDokter =
        ulasanList.where((u) => u.dokterId == widget.dokter.id).toList();
    final avgRating = ulasanDokter.isEmpty
        ? widget.dokter.rating
        : ulasanDokter.map((u) => u.rating).reduce((a, b) => a + b) /
            ulasanDokter.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        title: Text(widget.dokter.nama,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showFormUlasan,
        backgroundColor: const Color(0xFF1565C0),
        icon: const Icon(Icons.rate_review, color: Colors.white),
        label: const Text('Beri Ulasan', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header card dokter
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.blue.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFF1565C0).withOpacity(0.1),
                  child: Text(widget.dokter.foto,
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0))),
                ),
                const SizedBox(height: 12),
                Text(widget.dokter.nama,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A)),
                    textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                      color: const Color(0xFF1565C0).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(widget.dokter.spesialis,
                      style: const TextStyle(
                          color: Color(0xFF1565C0),
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(avgRating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    Text('(${ulasanDokter.length} ulasan)',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _InfoChip(
                        icon: Icons.school,
                        label: 'Pengalaman',
                        value: widget.dokter.pengalaman),
                    _InfoChip(
                        icon: Icons.work,
                        label: 'Spesialisasi',
                        value: widget.dokter.spesialis),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tentang
          _DetailSection(
            title: 'Tentang Dokter',
            child: Text(widget.dokter.tentang,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF555555), height: 1.6)),
          ),
          const SizedBox(height: 12),

          // Pendidikan
          _DetailSection(
            title: 'Pendidikan',
            child: Text(widget.dokter.pendidikan,
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF555555), height: 1.6)),
          ),
          const SizedBox(height: 12),

          // Jadwal
          _DetailSection(
            title: 'Jadwal Praktek',
            child: Column(
              children: widget.dokter.jadwal
                  .map((j) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time,
                                size: 14, color: Color(0xFF1565C0)),
                            const SizedBox(width: 8),
                            Text(j,
                                style: const TextStyle(
                                    fontSize: 13, color: Color(0xFF444444))),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Ulasan
          _DetailSection(
            title: 'Ulasan Pasien (${ulasanDokter.length})',
            child: ulasanDokter.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text('Belum ada ulasan. Jadilah yang pertama!',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 13)),
                  )
                : Column(
                    children: ulasanDokter.reversed
                        .map((u) => _UlasanItem(
                            ulasan: u,
                            onHapus: () =>
                                ref.read(ulasanProvider.notifier).hapus(u.id)))
                        .toList(),
                  ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoChip(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF1565C0), size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        Text(label,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _DetailSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1565C0))),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _UlasanItem extends StatelessWidget {
  final Ulasan ulasan;
  final VoidCallback onHapus;
  const _UlasanItem({required this.ulasan, required this.onHapus});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0E8FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFF1565C0).withOpacity(0.1),
                child: Text(ulasan.namaPengguna[0].toUpperCase(),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1565C0))),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ulasan.namaPengguna,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(ulasan.tanggal,
                        style: TextStyle(
                            color: Colors.grey.shade400, fontSize: 10)),
                  ],
                ),
              ),
              Row(
                  children: List.generate(
                      5,
                      (i) => Icon(Icons.star,
                          size: 12,
                          color: i < ulasan.rating
                              ? Colors.amber
                              : Colors.grey.shade300))),
              const SizedBox(width: 8),
              GestureDetector(
                  onTap: onHapus,
                  child: Icon(Icons.delete_outline,
                      size: 16, color: Colors.red.shade300)),
            ],
          ),
          const SizedBox(height: 6),
          Text(ulasan.komentar,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF444444), height: 1.5)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// RESERVASI PAGE
// ─────────────────────────────────────────

class ReservasiPage extends ConsumerStatefulWidget {
  const ReservasiPage({super.key});

  @override
  ConsumerState<ReservasiPage> createState() => _ReservasiPageState();
}

class _ReservasiPageState extends ConsumerState<ReservasiPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _keluhanCtrl = TextEditingController();
  Dokter? _selectedDokter;
  String? _selectedJadwal;
  bool _showForm = false;
  late TabController _tabController;

  static const jamList = [
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _keluhanCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate() &&
        _selectedDokter != null &&
        _selectedJadwal != null) {
      final parts = _selectedJadwal!.split('|');
      ref.read(reservasiProvider.notifier).tambah(Reservasi(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            namaPasien: _namaCtrl.text,
            dokterId: _selectedDokter!.id,
            dokterNama: _selectedDokter!.nama,
            tanggal: parts[0],
            jam: parts[1],
            keluhan: _keluhanCtrl.text,
          ));
      _namaCtrl.clear();
      _keluhanCtrl.clear();
      setState(() {
        _selectedDokter = null;
        _selectedJadwal = null;
        _showForm = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Reservasi berhasil dibuat!'),
            backgroundColor: Color(0xFF1565C0)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reservasiList = ref.watch(reservasiProvider);
    final menunggu =
        reservasiList.where((r) => r.status == 'Menunggu').toList();
    final selesai = reservasiList.where((r) => r.status == 'Selesai').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        title: const Text('Reservasi',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon:
                Icon(_showForm ? Icons.close : Icons.add, color: Colors.white),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'Menunggu (${menunggu.length})'),
            Tab(text: 'Selesai (${selesai.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_showForm)
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildForm(),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildReservasiList(menunggu, showUbahStatus: true),
                _buildReservasiList(selesai, showUbahStatus: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReservasiList(List<Reservasi> list,
      {required bool showUbahStatus}) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month,
                size: 60, color: Colors.grey.withOpacity(0.4)),
            const SizedBox(height: 12),
            Text('Tidak ada data',
                style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, i) => _ReservasiCard(
        reservasi: list[i],
        showUbahStatus: showUbahStatus,
        onHapus: () => ref.read(reservasiProvider.notifier).hapus(list[i].id),
        onSelesai: () => ref
            .read(reservasiProvider.notifier)
            .ubahStatus(list[i].id, 'Selesai'),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Form Reservasi Baru',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1565C0))),
            const SizedBox(height: 14),
            TextFormField(
              controller: _namaCtrl,
              decoration: _inputDecoration('Nama Pasien', Icons.person),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Dokter>(
              value: _selectedDokter,
              decoration:
                  _inputDecoration('Pilih Dokter', Icons.medical_services),
              items: dataDokter
                  .map((d) => DropdownMenuItem(
                      value: d,
                      child:
                          Text(d.nama, style: const TextStyle(fontSize: 13))))
                  .toList(),
              onChanged: (d) => setState(() {
                _selectedDokter = d;
                _selectedJadwal = null;
              }),
              validator: (v) => v == null ? 'Pilih dokter' : null,
            ),
            const SizedBox(height: 12),
            if (_selectedDokter != null) ...[
              DropdownButtonFormField<String>(
                value: _selectedJadwal,
                decoration: _inputDecoration('Pilih Jadwal', Icons.access_time),
                items: [
                  for (final j in _selectedDokter!.jadwal)
                    for (final jam in jamList)
                      DropdownMenuItem(
                          value: '$j|$jam',
                          child: Text('$j — $jam',
                              style: const TextStyle(fontSize: 12))),
                ],
                onChanged: (v) => setState(() => _selectedJadwal = v),
                validator: (v) => v == null ? 'Pilih jadwal' : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _keluhanCtrl,
              maxLines: 3,
              decoration: _inputDecoration('Keluhan', Icons.notes),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Keluhan tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Buat Reservasi',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1565C0), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );
}

// ─────────────────────────────────────────
// OBAT PAGE
// ─────────────────────────────────────────

class ObatPage extends StatefulWidget {
  const ObatPage({super.key});

  @override
  State<ObatPage> createState() => _ObatPageState();
}

class _ObatPageState extends State<ObatPage> {
  String _search = '';
  String _filterKategori = 'Semua';

  static const kategoris = [
    'Semua',
    'Analgesik',
    'Antibiotik',
    'Lambung',
    'Antihistamin',
    'Vitamin'
  ];

  List<Obat> get _filtered => dataObat.where((o) {
        final matchSearch =
            o.nama.toLowerCase().contains(_search.toLowerCase()) ||
                o.kategori.toLowerCase().contains(_search.toLowerCase());
        final matchFilter =
            _filterKategori == 'Semua' || o.kategori == _filterKategori;
        return matchSearch && matchFilter;
      }).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        title: const Text('Obat & Resep',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF1565C0),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Cari obat atau kategori...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                prefixIcon:
                    Icon(Icons.search, color: Colors.white.withOpacity(0.8)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              itemCount: kategoris.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final k = kategoris[i];
                final isActive = _filterKategori == k;
                return GestureDetector(
                  onTap: () => setState(() => _filterKategori = k),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFF1565C0) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isActive
                              ? const Color(0xFF1565C0)
                              : const Color(0xFFCCCCCC)),
                    ),
                    child: Text(k,
                        style: TextStyle(
                            color: isActive
                                ? Colors.white
                                : const Color(0xFF555555),
                            fontSize: 12,
                            fontWeight:
                                isActive ? FontWeight.w600 : FontWeight.w400)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Text('Obat tidak ditemukan',
                        style: TextStyle(color: Colors.grey.shade500)))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: _filtered.length,
                    itemBuilder: (context, index) =>
                        _ObatCard(obat: _filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// PROFIL PAGE
// ─────────────────────────────────────────

class ProfilPage extends ConsumerStatefulWidget {
  const ProfilPage({super.key});

  @override
  ConsumerState<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends ConsumerState<ProfilPage> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _namaCtrl;
  late TextEditingController _tglLahirCtrl;
  late TextEditingController _noTelpCtrl;
  late TextEditingController _alamatCtrl;
  late TextEditingController _alergiCtrl;
  late TextEditingController _penyakitCtrl;
  String _jenisKelamin = 'Laki-laki';
  String _golDarah = 'A';

  static const jenisKelaminList = ['Laki-laki', 'Perempuan'];
  static const golDarahList = ['A', 'B', 'AB', 'O'];

  @override
  void initState() {
    super.initState();
    final p = ref.read(profilProvider);
    _namaCtrl = TextEditingController(text: p.nama);
    _tglLahirCtrl = TextEditingController(text: p.tanggalLahir);
    _noTelpCtrl = TextEditingController(text: p.noTelepon);
    _alamatCtrl = TextEditingController(text: p.alamat);
    _alergiCtrl = TextEditingController(text: p.alergi);
    _penyakitCtrl = TextEditingController(text: p.penyakitKronis);
    _jenisKelamin = p.jenisKelamin.isNotEmpty ? p.jenisKelamin : 'Laki-laki';
    _golDarah = p.golonganDarah.isNotEmpty ? p.golonganDarah : 'A';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _tglLahirCtrl.dispose();
    _noTelpCtrl.dispose();
    _alamatCtrl.dispose();
    _alergiCtrl.dispose();
    _penyakitCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_formKey.currentState!.validate()) {
      ref.read(profilProvider.notifier).simpan(ProfilPasien(
            nama: _namaCtrl.text,
            tanggalLahir: _tglLahirCtrl.text,
            jenisKelamin: _jenisKelamin,
            golonganDarah: _golDarah,
            noTelepon: _noTelpCtrl.text,
            alamat: _alamatCtrl.text,
            alergi: _alergiCtrl.text,
            penyakitKronis: _penyakitCtrl.text,
          ));
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Profil berhasil disimpan!'),
            backgroundColor: Color(0xFF1565C0)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profil = ref.watch(profilProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1565C0),
        title: const Text('Profil Saya',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit,
                color: Colors.white),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _isEditing ? _buildEditForm() : _buildViewMode(profil),
      ),
    );
  }

  Widget _buildViewMode(ProfilPasien p) {
    final isEmpty = p.nama.isEmpty;
    return Column(
      children: [
        // Avatar + info utama
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: isEmpty
                    ? const Icon(Icons.person, size: 40, color: Colors.white)
                    : Text(p.nama[0].toUpperCase(),
                        style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Text(
                isEmpty ? 'Nama belum diisi' : p.nama,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isEmpty ? Colors.white60 : Colors.white),
              ),
              const SizedBox(height: 4),
              if (!isEmpty && p.umur > 0)
                Text('${p.umur} tahun  •  ${p.jenisKelamin}',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8), fontSize: 13)),
            ],
          ),
        ),

        if (isEmpty) ...[
          const SizedBox(height: 40),
          Icon(Icons.person_add_alt,
              size: 80, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text('Profil belum dilengkapi',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
          const SizedBox(height: 8),
          Text('Tekan ikon edit di pojok kanan atas',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ] else ...[
          const SizedBox(height: 16),
          // Info cards grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.8,
            children: [
              _InfoCard(
                  icon: Icons.water_drop,
                  label: 'Gol. Darah',
                  value: p.golonganDarah,
                  color: const Color(0xFFE53935)),
              _InfoCard(
                  icon: Icons.phone,
                  label: 'No. Telepon',
                  value: p.noTelepon.isNotEmpty ? p.noTelepon : '-',
                  color: const Color(0xFF1565C0)),
            ],
          ),
          const SizedBox(height: 12),
          if (p.alamat.isNotEmpty)
            _ProfilItem(
                icon: Icons.location_on, label: 'Alamat', value: p.alamat),
          if (p.alergi.isNotEmpty)
            _ProfilItem(
                icon: Icons.warning_amber,
                label: 'Alergi',
                value: p.alergi,
                valueColor: Colors.orange.shade700),
          if (p.penyakitKronis.isNotEmpty)
            _ProfilItem(
                icon: Icons.monitor_heart,
                label: 'Penyakit Kronis',
                value: p.penyakitKronis,
                valueColor: Colors.red.shade600),
        ],
      ],
    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _FormSection(
            title: 'Informasi Pribadi',
            children: [
              _buildField(_namaCtrl, 'Nama Lengkap', Icons.person,
                  required: true),
              const SizedBox(height: 12),
              _buildField(
                  _tglLahirCtrl, 'Tanggal Lahir (YYYY-MM-DD)', Icons.cake),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _jenisKelamin,
                decoration: _inputDeco('Jenis Kelamin', Icons.wc),
                items: jenisKelaminList
                    .map((j) => DropdownMenuItem(value: j, child: Text(j)))
                    .toList(),
                onChanged: (v) => setState(() => _jenisKelamin = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _golDarah,
                decoration: _inputDeco('Golongan Darah', Icons.water_drop),
                items: golDarahList
                    .map((g) =>
                        DropdownMenuItem(value: g, child: Text('Golongan $g')))
                    .toList(),
                onChanged: (v) => setState(() => _golDarah = v!),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _FormSection(
            title: 'Kontak',
            children: [
              _buildField(_noTelpCtrl, 'No. Telepon', Icons.phone),
              const SizedBox(height: 12),
              _buildField(_alamatCtrl, 'Alamat', Icons.location_on,
                  maxLines: 2),
            ],
          ),
          const SizedBox(height: 16),
          _FormSection(
            title: 'Riwayat Kesehatan',
            children: [
              _buildField(
                  _alergiCtrl, 'Alergi (jika ada)', Icons.warning_amber),
              const SizedBox(height: 12),
              _buildField(_penyakitCtrl, 'Penyakit Kronis (jika ada)',
                  Icons.monitor_heart,
                  maxLines: 2),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan Profil',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon,
      {bool required = false, int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: _inputDeco(label, icon),
      validator: required
          ? (v) => v == null || v.isEmpty ? '$label tidak boleh kosong' : null
          : null,
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1565C0), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );
}

class _FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _FormSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1565C0))),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style:
                        TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const _ProfilItem(
      {required this.icon,
      required this.label,
      required this.value,
      this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF1565C0), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: valueColor ?? const Color(0xFF1A1A1A))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// REUSABLE WIDGETS
// ─────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.w700)),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 9),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _LayananCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _LayananCard(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333))),
        ],
      ),
    );
  }
}

class _DokterMiniCard extends StatelessWidget {
  final Dokter dokter;
  final VoidCallback onTap;
  const _DokterMiniCard({required this.dokter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.blue.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFF1565C0).withOpacity(0.1),
              child: Text(dokter.foto,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1565C0))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dokter.nama,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF1A1A1A))),
                  Text(dokter.spesialis,
                      style: const TextStyle(
                          color: Color(0xFF1565C0), fontSize: 12)),
                ],
              ),
            ),
            Row(children: [
              const Icon(Icons.star, color: Colors.amber, size: 14),
              const SizedBox(width: 2),
              Text('${dokter.rating}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right,
                  color: Color(0xFF1565C0), size: 18),
            ]),
          ],
        ),
      ),
    );
  }
}

class _DokterCard extends StatefulWidget {
  final Dokter dokter;
  final VoidCallback onDetailTap;
  const _DokterCard({required this.dokter, required this.onDetailTap});

  @override
  State<_DokterCard> createState() => _DokterCardState();
}

class _DokterCardState extends State<_DokterCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => expanded = !expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF1565C0).withOpacity(0.1),
                    child: Text(widget.dokter.foto,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.dokter.nama,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: const Color(0xFF1565C0).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20)),
                          child: Text(widget.dokter.spesialis,
                              style: const TextStyle(
                                  color: Color(0xFF1565C0),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500)),
                        ),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.star, color: Colors.amber, size: 13),
                          const SizedBox(width: 2),
                          Text('${widget.dokter.rating}',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                        ]),
                      ],
                    ),
                  ),
                  Icon(
                      expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: const Color(0xFF1565C0)),
                ],
              ),
            ),
          ),
          if (expanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Color(0xFFE0E0E0)),
                  const Text('Jadwal Praktek:',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Color(0xFF333333))),
                  const SizedBox(height: 8),
                  ...widget.dokter.jadwal.map((j) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          const Icon(Icons.access_time,
                              size: 14, color: Color(0xFF1565C0)),
                          const SizedBox(width: 6),
                          Text(j,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF555555))),
                        ]),
                      )),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: widget.onDetailTap,
                      icon: const Icon(Icons.info_outline, size: 16),
                      label: const Text('Lihat Profil Lengkap & Ulasan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1565C0),
                        side: const BorderSide(color: Color(0xFF1565C0)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ReservasiCard extends StatelessWidget {
  final Reservasi reservasi;
  final VoidCallback onHapus;
  final VoidCallback? onSelesai;
  final bool showUbahStatus;
  const _ReservasiCard(
      {required this.reservasi,
      required this.onHapus,
      this.onSelesai,
      required this.showUbahStatus});

  @override
  Widget build(BuildContext context) {
    final isMenunggu = reservasi.status == 'Menunggu';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
        border: Border.all(
            color: isMenunggu
                ? const Color(0xFFF57C00).withOpacity(0.2)
                : const Color(0xFF2E7D32).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (isMenunggu
                          ? const Color(0xFFF57C00)
                          : const Color(0xFF2E7D32))
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                    isMenunggu ? Icons.pending_actions : Icons.check_circle,
                    color: isMenunggu
                        ? const Color(0xFFF57C00)
                        : const Color(0xFF2E7D32),
                    size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reservasi.namaPasien,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(reservasi.dokterNama,
                        style: const TextStyle(
                            color: Color(0xFF1565C0), fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (isMenunggu
                          ? const Color(0xFFF57C00)
                          : const Color(0xFF2E7D32))
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reservasi.status,
                  style: TextStyle(
                      color: isMenunggu
                          ? const Color(0xFFF57C00)
                          : const Color(0xFF2E7D32),
                      fontSize: 10,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.access_time, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text('${reservasi.tanggal} — ${reservasi.jam}',
                style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ]),
          const SizedBox(height: 2),
          Row(children: [
            const Icon(Icons.notes, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Expanded(
                child: Text(reservasi.keluhan,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)),
          ]),
          if (showUbahStatus) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSelesai,
                    icon: const Icon(Icons.check, size: 14),
                    label: const Text('Tandai Selesai',
                        style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2E7D32),
                      side: const BorderSide(color: Color(0xFF2E7D32)),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onHapus,
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                  onTap: onHapus,
                  child: const Icon(Icons.delete_outline,
                      color: Colors.redAccent, size: 18)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ObatCard extends StatelessWidget {
  final Obat obat;
  const _ObatCard({required this.obat});

  static const categoryColors = {
    'Analgesik': Color(0xFF1565C0),
    'Antibiotik': Color(0xFFE53935),
    'Lambung': Color(0xFF00897B),
    'Antihistamin': Color(0xFF7B1FA2),
    'Vitamin': Color(0xFFF57C00),
  };

  @override
  Widget build(BuildContext context) {
    final color = categoryColors[obat.kategori] ?? const Color(0xFF1565C0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Text(obat.icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 10),
          Text(obat.nama,
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Color(0xFF1A1A1A))),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6)),
            child: Text(obat.kategori,
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(height: 6),
          Text('Dosis: ${obat.dosis}',
              style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Expanded(
              child: Text(obat.keterangan,
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF666666), height: 1.4),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 3)),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
              color: const Color(0xFF1565C0),
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A))),
      ],
    );
  }
}
