import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_kucing/screens/homepage.dart';
import 'package:flutter_application_kucing/screens/camera_page.dart';
import 'package:flutter_application_kucing/screens/history_page.dart';
import 'package:flutter_application_kucing/screens/profile_page.dart';
import 'package:flutter_application_kucing/screens/login_page.dart';
import 'package:animate_do/animate_do.dart';

class NavigationWrapper extends StatefulWidget {
  const NavigationWrapper({super.key});

  @override
  State<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends State<NavigationWrapper> {
  int _selectedIndex = 0;
  late final StreamSubscription<AuthState> _authStateSubscription;
  int _detectionCount = 0;

  // Daftar halaman
  final List<Widget> _pages = [
    const HomeContent(),
    const HistoryPage(),
    const CameraPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _fetchDetectionCount();
    _authStateSubscription = Supabase.instance.client.auth.onAuthStateChange
        .listen((data) {
          final session = data.session;
          if (session == null && mounted) {
            Future.delayed(Duration.zero, () {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              }
            });
          }
        });
  }

  // Mengambil jumlah deteksi untuk badge
  Future<void> _fetchDetectionCount() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('detections')
          .select('id')
          .eq('user_id', user.id);

      if (mounted) {
        setState(() {
          _detectionCount = response.length;
        });
      }
    } catch (error) {
      // Tangani error jika diperlukan
    }
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (mounted) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double fontScale =
        screenWidth < 360
            ? 0.85
            : screenWidth > 600
            ? 1.1
            : 1.0;

    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (Widget child, Animation<double> animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.2, 0.0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offsetAnimation, child: child),
          );
        },
        child: IndexedStack(
          key: ValueKey<int>(_selectedIndex),
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: FadeInUp(
        duration: const Duration(milliseconds: 600),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF212121).withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16.0),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            selectedItemColor: const Color(0xFF004D40),
            unselectedItemColor: const Color(0xFF757575),
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: GoogleFonts.poppins(
              fontSize: 12 * fontScale,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: GoogleFonts.poppins(
              fontSize: 12 * fontScale,
              fontWeight: FontWeight.w400,
            ),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home, size: 28),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF004D40).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.home,
                    size: 28,
                    color: Color(0xFF004D40),
                  ),
                ),
                label: 'Beranda',
              ),
              BottomNavigationBarItem(
                icon: Stack(
                  children: [
                    const Icon(Icons.history, size: 28),
                    if (_detectionCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4.0),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF5350),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _detectionCount > 99 ? '99+' : '$_detectionCount',
                            style: GoogleFonts.poppins(
                              fontSize: 10 * fontScale,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF004D40).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    children: [
                      const Icon(
                        Icons.history,
                        size: 28,
                        color: Color(0xFF004D40),
                      ),
                      if (_detectionCount > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4.0),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF5350),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              _detectionCount > 99 ? '99+' : '$_detectionCount',
                              style: GoogleFonts.poppins(
                                fontSize: 10 * fontScale,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                label: 'Riwayat',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.camera_alt, size: 28),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF004D40).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 28,
                    color: Color(0xFF004D40),
                  ),
                ),
                label: 'Kamera',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person, size: 28),
                activeIcon: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF004D40).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 28,
                    color: Color(0xFF004D40),
                  ),
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
