import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import 'dart:math';

// Import NavigationWrapper karena HomePage mengembalikannya
import 'package:flutter_application_kucing/screens/navigation_wrapper.dart';

// Widget ini tetap menjadi entry point, tidak berubah.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const NavigationWrapper();
  }
}

// Hanya widget ini yang kita ubah total tampilannya.
class HomeContent extends StatefulWidget {
  // Tidak ada lagi parameter onNavigate, sesuai permintaan Anda.
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  String? _userName;
  Map<String, dynamic>? _lastDetection;
  Map<String, dynamic>? _latestNews;
  String _catFact = "Memuat fakta menarik...";

  final List<String> _catFacts = [
    "Kucing bisa membuat lebih dari 100 suara yang berbeda.",
    "Sidik hidung setiap kucing itu unik, seperti sidik jari manusia.",
    "Kucing tidur rata-rata 15 jam sehari untuk menghemat energi.",
    "Kucing tidak bisa merasakan rasa manis.",
    "Dengkur kucing bisa menjadi cara untuk menenangkan diri.",
    "Kucing tertua yang pernah hidup berumur 38 tahun.",
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _fetchLastDetection();
    _fetchLatestNews();
    _loadRandomFact();
  }

  void _loadRandomFact() {
    final random = Random();
    setState(() {
      _catFact = _catFacts[random.nextInt(_catFacts.length)];
    });
  }

  Future<void> _fetchUserData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null && mounted) {
        setState(() {
          _userName = user.userMetadata?['full_name'] ?? 'Pengguna';
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat data pengguna: $e");
    }
  }

  Future<void> _fetchLastDetection() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final response =
          await supabase
              .from('detections')
              .select()
              .eq('user_id', user.id)
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
      if (response != null && mounted) {
        setState(() => _lastDetection = response);
      }
    } catch (error) {
      debugPrint("Gagal memuat deteksi terakhir: $error");
    }
  }

  Future<void> _fetchLatestNews() async {
    try {
      final supabase = Supabase.instance.client;
      final response =
          await supabase
              .from('beritas')
              .select('judul, url_gambar, created_at')
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
      if (response != null && mounted) {
        setState(() => _latestNews = response);
      }
    } catch (error) {
      debugPrint("Gagal memuat berita: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengganti Scaffold lama dengan desain baru menggunakan Stack
    return Stack(
      children: [
        _buildBackground(),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 800),
                child: _buildHeader(),
              ),
              Expanded(
                child: FadeInUp(
                  duration: const Duration(milliseconds: 1000),
                  child: _buildMainContentContainer(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00796B), Color(0xFF00ACC1)],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 26,
              backgroundImage: AssetImage('assets/avatar_placeholder.png'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${_userName ?? '...'}!',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Siap menjaga kesehatan anabul hari ini?',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMainContentContainer() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Deteksi Terakhir'),
              const SizedBox(height: 16),
              _buildLastDetectionCard(),
              const SizedBox(height: 24),
              _buildSectionTitle('Menu Utama'),
              const SizedBox(height: 16),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildSectionTitle('Fakta Kucing Hari Ini'),
              const SizedBox(height: 16),
              _buildCatFactCard(),
              const SizedBox(height: 24),
              _buildSectionTitle('Berita Terbaru'),
              const SizedBox(height: 16),
              _buildNewsCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildLastDetectionCard() {
    if (_lastDetection == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: Text("Belum ada riwayat deteksi.")),
      );
    }
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.monitor_heart_outlined,
                color: Colors.teal.shade800,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _lastDetection!['disease'],
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Akurasi: ${_lastDetection!['confidence']}%',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const Divider(height: 32),
          Text(
            _lastDetection!['description'] ?? 'Deskripsi tidak tersedia.',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionItem(Icons.camera_alt, 'Deteksi'),
        _buildActionItem(Icons.history, 'Riwayat'),
        _buildActionItem(Icons.article, 'Artikel'),
        _buildActionItem(Icons.person, 'Profil'),
      ],
    );
  }

  Widget _buildActionItem(IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        // Aksi bisa ditambahkan di sini, misal:
        // Navigator.push(context, MaterialPageRoute(builder: (context) => const CameraPage()));
        // Tapi tidak akan mengubah bottom navigation bar.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Navigasi ke halaman $label'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.teal.shade800, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatFactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.cyan.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyan.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, color: Colors.cyan.shade800, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              _catFact,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.cyan.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsCard() {
    if (_latestNews == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(child: Text("Tidak ada berita saat ini.")),
      );
    }
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                _latestNews!['url_gambar'],
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      ),
                    ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _latestNews!['judul'],
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat(
                      'd MMMM yyyy',
                      'id_ID',
                    ).format(DateTime.parse(_latestNews!['created_at'])),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
