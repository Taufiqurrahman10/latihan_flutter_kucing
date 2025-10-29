import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- LOGIKA REGISTER (SEBAGIAN BESAR TETAP SAMA) ---
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        data: {'full_name': _nameController.text.trim()},
      );

      if (mounted) {
        _showSnackBar(
          'Registrasi berhasil! Silakan cek email untuk verifikasi.',
          isError: false,
        );
        // Kembali ke halaman login setelah beberapa saat
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    } on AuthException catch (error) {
      _showSnackBar(error.message);
    } catch (error) {
      _showSnackBar('Terjadi kesalahan, silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Helper untuk menampilkan SnackBar (konsisten dengan login)
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
  // --- END OF LOGIKA ---

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // Latar Belakang Gradien dan Bentuk Dekoratif
          _buildBackground(),

          // Konten Utama
          SafeArea(
            child: Column(
              children: [
                // Bagian Header
                FadeInDown(
                  duration: const Duration(milliseconds: 1200),
                  child: _buildHeader(size),
                ),
                const Spacer(),
                // Bagian Form
                FadeInUp(
                  duration: const Duration(milliseconds: 1000),
                  child: _buildRegisterFormContainer(size),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk latar belakang (sama seperti login)
  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF00796B), // Teal
            Color(0xFF00ACC1), // Cyan
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            left: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: Colors.white.withOpacity(0.08),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -30,
            child: CircleAvatar(
              radius: 120,
              backgroundColor: Colors.white.withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Header untuk halaman registrasi
  Widget _buildHeader(Size size) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo dengan sudut membulat
          ClipRRect(
            borderRadius: BorderRadius.circular(18.0),
            child: Image.asset('assets/catlogo.png', height: 80),
          ),
          const SizedBox(height: 16),
          Text(
            'Buat Akun Baru',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            'Satu langkah lagi untuk menjaga kucingmu.',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  // Container untuk Form Registrasi
  Widget _buildRegisterFormContainer(Size size) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: SingleChildScrollView(child: _buildRegisterForm()),
    );
  }

  // Widget Form Registrasi
  Widget _buildRegisterForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Nama Lengkap
          TextFormField(
            controller: _nameController,
            decoration: _buildInputDecoration(
              labelText: 'Nama Lengkap',
              prefixIcon: Icons.person_outline,
            ),
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Nama tidak boleh kosong';
              return null;
            },
          ),
          const SizedBox(height: 16.0),
          // Email
          TextFormField(
            controller: _emailController,
            decoration: _buildInputDecoration(
              labelText: 'Email',
              prefixIcon: Icons.alternate_email,
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty)
                return 'Email tidak boleh kosong';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value))
                return 'Format email tidak valid';
              return null;
            },
          ),
          const SizedBox(height: 16.0),
          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            decoration: _buildInputDecoration(
              labelText: 'Password',
              prefixIcon: Icons.lock_outline,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey.shade600,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              ),
            ),
            validator: (value) {
              if (value == null || value.length < 6)
                return 'Password minimal 6 karakter';
              return null;
            },
          ),
          const SizedBox(height: 24.0),
          // Tombol Daftar
          _isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00796B)),
              )
              : ElevatedButton(
                onPressed: _register,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  backgroundColor: const Color(0xFF004D40), // Teal lebih gelap
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
                child: Text(
                  'Daftar',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          const SizedBox(height: 24.0),
          // Link kembali ke halaman login
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: RichText(
              text: TextSpan(
                text: 'Sudah punya akun? ',
                style: GoogleFonts.poppins(color: Colors.grey.shade700),
                children: [
                  TextSpan(
                    text: 'Masuk di sini',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF00796B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk styling InputDecoration (konsisten dengan login)
  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: GoogleFonts.poppins(color: Colors.grey.shade700),
      prefixIcon: Icon(prefixIcon, color: const Color(0xFF00796B)),
      suffixIcon: suffixIcon,
      fillColor: Colors.grey.shade100,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: Color(0xFF00796B), width: 2),
      ),
    );
  }
}
