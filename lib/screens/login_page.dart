import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'register_page.dart';
import 'package:flutter_application_kucing/screens/homepage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscureText = true;

  // --- LOGIKA LOGIN ---
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final response = await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (response.user != null && mounted) {
        // Logika setelah login berhasil
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      }
    } on AuthException catch (error) {
      _showErrorSnackBar(error.message);
    } catch (error) {
      _showErrorSnackBar('Terjadi kesalahan, silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  // --- END OF LOGIKA LOGIN ---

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
                  child: _buildLoginFormContainer(size),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BARU: Widget untuk latar belakang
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

  // BARU: Widget Header
  Widget _buildHeader(Size size) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/catlogo.png', height: 80),
          const SizedBox(height: 16),
          Text(
            'Selamat Datang!',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            'Masuk untuk menjaga kucing mu dari penyakit.',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // BARU: Container untuk Form Login
  Widget _buildLoginFormContainer(Size size) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: SingleChildScrollView(child: _buildLoginForm()),
    );
  }

  // BARU: Widget Form Login (Struktur Internal)
  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Email field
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
          // Password field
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
              if (value == null || value.isEmpty)
                return 'Password tidak boleh kosong';
              if (value.length < 6) return 'Password minimal 6 karakter';
              return null;
            },
          ),
          const SizedBox(height: 24.0),
          // Tombol Login
          _isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00796B)),
              )
              : ElevatedButton(
                onPressed: _login,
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
                  'Login',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          const SizedBox(height: 16.0),

          // --- Opsi Tambahan ---
          _buildDivider(),
          const SizedBox(height: 16.0),
          _buildSocialLoginButtons(),
          const SizedBox(height: 24.0),

          // Link ke halaman register
          TextButton(
            onPressed:
                () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const RegisterPage())),
            child: RichText(
              text: TextSpan(
                text: 'Belum punya akun? ',
                style: GoogleFonts.poppins(color: Colors.grey.shade700),
                children: [
                  TextSpan(
                    text: 'Daftar sekarang',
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

  // BARU: Divider dengan teks
  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'Atau masuk dengan',
            style: GoogleFonts.poppins(color: Colors.grey.shade600),
          ),
        ),
        const Expanded(child: Divider(thickness: 1)),
      ],
    );
  }

  // BARU: Tombol social login
  Widget _buildSocialLoginButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Tombol Google
        IconButton(
          onPressed: () {
            // TODO: Implementasi login Google
            _showErrorSnackBar('Fitur ini belum tersedia.');
          },
          icon: Image.asset(
            'assets/googlelogo.png',
            height: 32,
          ), // Pastikan ada aset logo Google
          iconSize: 40,
        ),
        // Anda bisa menambahkan tombol lain seperti Apple, Facebook, dll.
      ],
    );
  }

  // Helper untuk styling InputDecoration (sedikit dimodifikasi)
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
