import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  CameraPageState createState() => CameraPageState();
}

class CameraPageState extends State<CameraPage> {
  File? _image;
  String _prediction = 'Belum ada deteksi';
  double _confidence = 0.0;
  bool _isLoading = false;
  String? _diseaseDescription;
  String? _temporaryTreatment;
  Map<String, Map<String, String>> _diseaseCache = {};

  @override
  void initState() {
    super.initState();
    _loadDiseaseCache();
  }

  // Memuat cache diseases dari Supabase
  Future<void> _loadDiseaseCache() async {
    final supabase = Supabase.instance.client;
    try {
      final data = await supabase
          .from('diseases')
          .select('disease_name, description, temporary_treatment');
      setState(() {
        _diseaseCache = {
          for (var item in data)
            (item['disease_name'] as String).toLowerCase(): {
              'description': item['description'] as String,
              'temporary_treatment': item['temporary_treatment'] as String,
            },
        };
      });
    } catch (e) {
      // Tangani error diam-diam
    }
  }

  // Memilih gambar dari kamera atau galeri
  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile == null) return;

      setState(() {
        _image = File(pickedFile.path);
        _isLoading = true;
        _prediction = 'Memproses...';
        _confidence = 0.0;
        _diseaseDescription = null;
        _temporaryTreatment = null;
      });

      // Kirim gambar ke API deteksi
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.0.2.2:5000/predict'),
      );
      request.files.add(
        await http.MultipartFile.fromPath('image', pickedFile.path),
      );
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final result = jsonDecode(responseData);

      // Perbarui state berdasarkan respons API
      setState(() {
        if (response.statusCode == 200) {
          _prediction = result['prediction'] ?? 'Gagal memproses';
          _confidence = (result['confidence'] as num?)?.toDouble() ?? 0.0;
        } else {
          _prediction =
              'Gagal: ${result['error'] ?? 'Kesalahan tidak diketahui'}';
          _confidence = 0.0;
        }
      });

      // Ambil deskripsi dan penanganan sementara
      if (response.statusCode == 200 && _prediction != 'Gagal memproses') {
        final supabase = Supabase.instance.client;
        try {
          // Gunakan cache jika tersedia
          final predictionKey = _prediction.toLowerCase();
          if (_diseaseCache.containsKey(predictionKey)) {
            setState(() {
              _diseaseDescription =
                  _diseaseCache[predictionKey]!['description'] ??
                  'Tidak ada penjelasan tersedia untuk penyakit ini.';
              _temporaryTreatment =
                  _diseaseCache[predictionKey]!['temporary_treatment'] ??
                  'Tidak ada saran penanganan sementara tersedia.';
            });
          } else {
            // Query Supabase jika tidak ada di cache
            final diseaseData =
                await supabase
                    .from('diseases')
                    .select('description, temporary_treatment')
                    .eq('disease_name', _prediction)
                    .limit(1)
                    .single();

            setState(() {
              _diseaseDescription =
                  diseaseData['description'] ??
                  'Tidak ada penjelasan tersedia untuk penyakit ini.';
              _temporaryTreatment =
                  diseaseData['temporary_treatment'] ??
                  'Tidak ada saran penanganan sementara tersedia.';
            });
          }
        } catch (e) {
          setState(() {
            _diseaseDescription =
                'Gagal mengambil penjelasan: Periksa koneksi internet.';
            _temporaryTreatment =
                'Gagal mengambil penanganan sementara: Periksa koneksi internet.';
          });
        }

        // Simpan hasil deteksi ke Supabase
        final user = supabase.auth.currentUser;
        if (user != null) {
          await supabase.from('detections').insert({
            'user_id': user.id,
            'disease': _prediction,
            'confidence': _confidence.toInt(),
            'description': _diseaseDescription,
            'temporary_treatment': _temporaryTreatment,
          });
        }
      }
    } catch (e) {
      setState(() {
        _prediction = 'Gagal: Koneksi bermasalah';
        _confidence = 0.0;
        _diseaseDescription = null;
        _temporaryTreatment = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFEF5350),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Mengatur ulang gambar dan hasil
  void _resetImage() {
    setState(() {
      _image = null;
      _prediction = 'Belum ada deteksi';
      _confidence = 0.0;
      _diseaseDescription = null;
      _temporaryTreatment = null;
    });
  }

  // Widget untuk menampilkan gambar atau placeholder
  Widget _buildImageDisplay(double fontScale) {
    return FadeInDown(
      duration: const Duration(milliseconds: 600),
      child: Column(
        children: [
          Container(
            width: 280.0,
            height: 280.0,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF4CAF50), width: 2),
              borderRadius: BorderRadius.circular(16.0),
              color: Colors.white,
            ),
            child:
                _image == null
                    ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 80,
                          color: const Color(0xFF757575),
                        ),
                        const SizedBox(height: 10.0),
                        Text(
                          'Ambil atau unggah foto kucing',
                          style: GoogleFonts.poppins(
                            fontSize: 14 * fontScale,
                            color: const Color(0xFF757575),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    )
                    : ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    ),
          ),
          if (_image != null) ...[
            const SizedBox(height: 10.0),
            TextButton(
              onPressed: _resetImage,
              child: Text(
                'Hapus Gambar',
                style: GoogleFonts.poppins(
                  fontSize: 14 * fontScale,
                  color: const Color(0xFFEF5350),
                ),
              ),
            ),
          ],
          TextButton(
            onPressed:
                () => showDialog(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        title: Text(
                          'Tips Mengambil Foto',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        content: Text(
                          '1. Gunakan pencahayaan terang.\n2. Fokus pada area penyakit (kulit, mata, dll.).\n3. Hindari gambar buram.',
                          style: GoogleFonts.poppins(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('OK', style: GoogleFonts.poppins()),
                          ),
                        ],
                      ),
                ),
            child: Text(
              'Tips Mengambil Foto',
              style: GoogleFonts.poppins(
                fontSize: 14 * fontScale,
                color: const Color(0xFF4CAF50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk menampilkan hasil prediksi, penjelasan, dan penanganan sementara
  Widget _buildResultDisplay(double fontScale) {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text(
                _prediction,
                style: GoogleFonts.poppins(
                  fontSize: 20 * fontScale,
                  fontWeight: FontWeight.w600,
                  color:
                      _confidence < 10
                          ? const Color(0xFFEF5350)
                          : const Color(0xFF212121),
                ),
                textAlign: TextAlign.center,
              ),
              if (_confidence > 0) ...[
                const SizedBox(height: 10.0),
                Text(
                  'Kepercayaan: ${_confidence.toStringAsFixed(0)}%',
                  style: GoogleFonts.poppins(
                    fontSize: 16 * fontScale,
                    color: const Color(0xFF4CAF50),
                  ),
                ),
                LinearProgressIndicator(
                  value: _confidence / 100,
                  backgroundColor: Colors.grey[300],
                  color:
                      _confidence < 50
                          ? Colors.red
                          : _confidence < 75
                          ? Colors.yellow
                          : Colors.green,
                ),
              ],
              if (_prediction != 'Belum ada deteksi' &&
                  _prediction != 'Memproses...' &&
                  !_prediction.startsWith('Gagal:')) ...[
                const SizedBox(height: 10.0),
                if (_diseaseDescription == null &&
                    _temporaryTreatment == null) ...[
                  Text(
                    'Memuat penjelasan dan penanganan...',
                    style: GoogleFonts.poppins(
                      fontSize: 14 * fontScale,
                      color: const Color(0xFF757575),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ] else ...[
                  Text(
                    'Penjelasan:',
                    style: GoogleFonts.poppins(
                      fontSize: 16 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 5.0),
                  Text(
                    _diseaseDescription!,
                    style: GoogleFonts.poppins(
                      fontSize: 14 * fontScale,
                      color: const Color(0xFF757575),
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    'Penanganan Sementara:',
                    style: GoogleFonts.poppins(
                      fontSize: 16 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 5.0),
                  Text(
                    _temporaryTreatment!,
                    style: GoogleFonts.poppins(
                      fontSize: 14 * fontScale,
                      color: const Color(0xFF757575),
                    ),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    'Peringatan: Ini adalah prediksi awal. Konsultasikan ke dokter hewan untuk diagnosis dan pengobatan yang tepat.',
                    style: GoogleFonts.poppins(
                      fontSize: 12 * fontScale,
                      color: const Color(0xFFEF5350),
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 10.0),
                Text(
                  'Pastikan gambar jelas untuk hasil terbaik.',
                  style: GoogleFonts.poppins(
                    fontSize: 14 * fontScale,
                    color: const Color(0xFF757575),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Widget untuk tombol aksi
  Widget _buildActionButtons(double fontScale) {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 200),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton.icon(
            onPressed: _isLoading ? null : () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt, size: 20),
            label: Text(
              'Kamera',
              style: GoogleFonts.poppins(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
          ),
          const SizedBox(width: 20.0),
          ElevatedButton.icon(
            onPressed:
                _isLoading ? null : () => _pickImage(ImageSource.gallery),
            icon: const Icon(Icons.photo_library, size: 20),
            label: Text(
              'Galeri',
              style: GoogleFonts.poppins(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
            ),
          ),
        ],
      ),
    );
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
      appBar: AppBar(
        title: Text(
          'Deteksi Penyakit Kucing',
          style: GoogleFonts.poppins(
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildImageDisplay(fontScale),
              const SizedBox(height: 20.0),
              _isLoading
                  ? const CircularProgressIndicator(color: Color(0xFF4CAF50))
                  : _buildResultDisplay(fontScale),
              const SizedBox(height: 30.0),
              _buildActionButtons(fontScale),
            ],
          ),
        ),
      ),
    );
  }
}
