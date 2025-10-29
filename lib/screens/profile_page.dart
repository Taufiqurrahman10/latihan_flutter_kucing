import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_application_kucing/screens/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _supabase = Supabase.instance.client;
  User? _user;
  String? _avatarUrl;
  String _userName = 'Pengguna';
  String _userEmail = 'Tidak ada email';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    // Pastikan widget masih ada sebelum memanggil setState
    if (mounted) {
      _user = _supabase.auth.currentUser;
      if (_user != null) {
        setState(() {
          // Ganti 'full_name' sesuai dengan metadata yang Anda simpan saat registrasi
          _userName = _user!.userMetadata?['full_name'] ?? 'Pengguna';
          _userEmail = _user!.email ?? 'Tidak ada email';
          // Jika Anda menyimpan URL avatar, gunakan ini
          // _avatarUrl = _user!.userMetadata?['avatar_url'];
        });
      }
    }
  }

  Future<void> _logout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            title: Text(
              'Konfirmasi Logout',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            content: Text(
              'Apakah Anda yakin ingin keluar?',
              style: GoogleFonts.poppins(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Batal',
                  style: GoogleFonts.poppins(color: Colors.grey.shade700),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Logout',
                  style: GoogleFonts.poppins(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );

    if (confirm == true) {
      try {
        await _supabase.auth.signOut();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal logout, coba lagi.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red.shade600,
            ),
          );
        }
      }
    }
  }

  void _showFeatureComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Fitur ini akan segera tersedia!',
          style: GoogleFonts.poppins(),
        ),
        // GANTI: Warna disesuaikan dengan tema
        backgroundColor: const Color(0xFF00796B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // GANTI: Widget build() utama dirombak total
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(), // Background gradien yang sama
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                FadeInDown(
                  duration: const Duration(milliseconds: 800),
                  child: _buildHeader(), // Header profil baru
                ),
                Expanded(
                  child: FadeInUp(
                    duration: const Duration(milliseconds: 1000),
                    child:
                        _buildMainContentContainer(), // Kontainer konten utama
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BARU: Widget untuk background gradien (konsisten)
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

  // GANTI: Header diubah menjadi widget sederhana, bukan SliverAppBar
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 24.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.white.withOpacity(0.9),
            backgroundImage:
                _avatarUrl != null && _avatarUrl!.isNotEmpty
                    ? NetworkImage(_avatarUrl!)
                    : const AssetImage('assets/avatar_placeholder.png')
                        as ImageProvider,
          ),
          const SizedBox(height: 16),
          Text(
            _userName,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _userEmail,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  // BARU: Widget untuk kontainer konten utama (konsisten)
  Widget _buildMainContentContainer() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA), // Warna background konten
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
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24.0),
          child: _buildOptionList(), // Daftar menu dimasukkan ke sini
        ),
      ),
    );
  }

  // MODIFIKASI: _buildOptionList disederhanakan
  Widget _buildOptionList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08), // Bayangan lebih halus
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildOptionItem(
            icon: Icons.person_outline,
            title: 'Edit Profil',
            onTap: _showFeatureComingSoon,
          ),
          _buildOptionItem(
            icon: Icons.notifications_none,
            title: 'Notifikasi',
            onTap: _showFeatureComingSoon,
          ),
          _buildOptionItem(
            icon: Icons.info_outline,
            title: 'Tentang Aplikasi',
            onTap: _showFeatureComingSoon,
          ),
          _buildOptionItem(
            icon: Icons.logout,
            title: 'Logout',
            color: Colors.red.shade600,
            onTap: _logout,
            hideArrow: true,
          ),
        ],
      ),
    );
  }

  // Widget template untuk setiap item, tidak ada perubahan signifikan
  Widget _buildOptionItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    bool hideArrow = false,
  }) {
    final itemColor = color ?? Colors.grey.shade800;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: itemColor, size: 24),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: itemColor,
                  ),
                ),
              ),
              if (!hideArrow)
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey.shade400,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
