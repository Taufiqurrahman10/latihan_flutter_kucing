// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_kucing/screens/navigation_wrapper.dart';

// Konfigurasi konstanta
const double _spacing = 16.0;
const double _cardRadius = 12.0;

// Data statis untuk klinik dan berita
const List<Map<String, String>> _clinics = [
  {'name': 'Klinik Dr. Paws', 'distance': '5 menit • 1,6 km'},
  {'name': 'Pet Care Surabaya', 'distance': '15 menit • 3,2 km'},
];

const Map<String, String> _news = {
  'title': 'Vaksinasi Gratis untuk Kucing di Surabaya',
  'date': '11 Juni 2025',
  'image': 'assets/news_placeholder.png',
};

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const NavigationWrapper();
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  Map<String, dynamic>? _lastDetection;

  @override
  void initState() {
    super.initState();
    _fetchLastDetection();
  }

  // Ambil deteksi terakhir dari Supabase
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
        setState(() {
          _lastDetection = response;
        });
      }
    } catch (error) {
      // Tangani error jika diperlukan
    }
  }

  // Widget untuk header dengan avatar dan teks sambutan
  Widget _buildHeader(double fontScale) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_spacing),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: const AssetImage(
                'assets/avatar_placeholder.png',
              ),
              onBackgroundImageError:
                  (e, s) => const Icon(Icons.person, size: 20),
            ),
            const SizedBox(width: _spacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, User',
                    style: GoogleFonts.poppins(
                      fontSize: 18 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    'Cek kesehatan kucingmu sekarang!',
                    style: GoogleFonts.poppins(
                      fontSize: 14 * fontScale,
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

  // Widget untuk kartu hasil deteksi terakhir
  Widget _buildLastDetectionCard(double fontScale) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_hospital,
                  color: Colors.red.shade400,
                  size: 20,
                ),
                const SizedBox(width: _spacing / 2),
                Text(
                  'Deteksi Terakhir',
                  style: GoogleFonts.poppins(
                    fontSize: 14 * fontScale,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: _spacing),
            Text(
              _lastDetection != null
                  ? '${_lastDetection!['disease']} - Akurasi ${_lastDetection!['confidence']}%'
                  : 'Belum ada deteksi',
              style: GoogleFonts.poppins(
                fontSize: 18 * fontScale,
                fontWeight: FontWeight.w600,
                color: Colors.red.shade800,
              ),
            ),
            const SizedBox(height: _spacing / 2),
            Text(
              _lastDetection != null
                  ? _lastDetection!['created_at'].toString().substring(0, 10)
                  : 'N/A',
              style: GoogleFonts.poppins(
                fontSize: 14 * fontScale,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: _spacing / 2),
            Text(
              _lastDetection != null
                  ? 'Ringworm disebabkan oleh infeksi jamur pada kulit kucing.'
                  : 'Belum ada informasi.',
              style: GoogleFonts.poppins(
                fontSize: 14 * fontScale,
                color: Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // Widget untuk daftar klinik terdekat
  Widget _buildClinicList(double fontScale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Klinik Hewan Terdekat',
          style: GoogleFonts.poppins(
            fontSize: 18 * fontScale,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: _spacing / 2),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _clinics.length,
            separatorBuilder:
                (context, index) => const SizedBox(width: _spacing),
            itemBuilder: (context, index) {
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_cardRadius),
                ),
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.red.shade400,
                        size: 20,
                      ),
                      const SizedBox(width: _spacing / 2),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _clinics[index]['name']!,
                              style: GoogleFonts.poppins(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _clinics[index]['distance']!,
                              style: GoogleFonts.poppins(
                                fontSize: 12 * fontScale,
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
            },
          ),
        ),
      ],
    );
  }

  // Widget untuk kartu berita kesehatan
  Widget _buildNewsCard(double fontScale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Berita Kesehatan',
              style: GoogleFonts.poppins(
                fontSize: 18 * fontScale,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.poppins(
                  fontSize: 14 * fontScale,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: _spacing / 2),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_cardRadius),
          ),
          child: ListTile(
            leading: Image.asset(
              _news['image']!,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder:
                  (context, error, stackTrace) =>
                      const Icon(Icons.error, size: 60),
            ),
            title: Text(
              _news['title']!,
              style: GoogleFonts.poppins(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              _news['date']!,
              style: GoogleFonts.poppins(
                fontSize: 12 * fontScale,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double fontScale = screenWidth < 360 ? 0.9 : 1.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Beranda',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue, // Mengadopsi warna dari homepage2
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(_spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(fontScale),
            const SizedBox(height: _spacing),
            _buildLastDetectionCard(fontScale),
            const SizedBox(height: _spacing),
            _buildClinicList(fontScale),
            const SizedBox(height: _spacing),
            _buildNewsCard(fontScale),
          ],
        ),
      ),
    );
  }
}
