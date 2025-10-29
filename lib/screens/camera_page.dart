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
  String _prediction = 'Ambil atau unggah gambar untuk memulai deteksi';
  double _confidence = 0.0;
  bool _isLoading = false;
  String? _diseaseDescription;
  String? _temporaryTreatment;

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

      debugPrint('--- [1] Memanggil API prediksi...');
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

      debugPrint(
        '--- [2] Menerima hasil dari API. Status: ${response.statusCode}',
      );
      debugPrint('--- [2] Body Respons: $responseData');

      if (mounted) {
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
      }

      if (response.statusCode == 200 && _prediction != 'Gagal memproses') {
        final supabase = Supabase.instance.client;

        debugPrint('--- [3] Mengambil detail untuk penyakit: "$_prediction"');
        try {
          final diseaseData =
              await supabase
                  .from('diseases')
                  .select('description, temporary_treatment')
                  .ilike('disease_name', _prediction)
                  .single();

          debugPrint('--- [3.1] Data dari Supabase: $diseaseData');

          if (mounted) {
            setState(() {
              _diseaseDescription = diseaseData['description'];
              _temporaryTreatment = diseaseData['temporary_treatment'];
            });
          }
        } catch (e) {
          debugPrint("--- [3.2] ❌ GAGAL mengambil detail penyakit: $e");
          if (mounted) {
            setState(() {
              _diseaseDescription = 'Penjelasan tidak ditemukan di database.';
              _temporaryTreatment = 'Penanganan tidak ditemukan di database.';
            });
          }
        }

        debugPrint('--- [4] Memulai proses penyimpanan ke database...');
        if (_prediction.startsWith('Gagal') ||
            _prediction == 'Penyakit tidak terdeteksi') {
          debugPrint(
            '--- [4.1] ⚠️ PROSES SIMPAN DIBATALKAN: Hasil prediksi tidak valid.',
          );
          return;
        }

        final user = supabase.auth.currentUser;
        if (user != null) {
          debugPrint('--- [5] ✅ User ditemukan. ID: ${user.id}');
          try {
            final dataToInsert = {
              'user_id': user.id,
              'disease': _prediction,
              'confidence': _confidence.toInt(),
              'description': _diseaseDescription,
              'temporary_treatment': _temporaryTreatment,
            };
            debugPrint('--- [6] ✅ Data yang akan dikirim: $dataToInsert');
            await supabase.from('detections').insert(dataToInsert);
            debugPrint('--- [7] ✅✅✅ BERHASIL MENYIMPAN RIWAYAT! ✅✅✅');
          } catch (e) {
            debugPrint('--- [8] ❌❌❌ GAGAL MENYIMPAN RIWAYAT! Error: $e ❌❌❌');
          }
        } else {
          debugPrint('--- [9] ⚠️ PROSES SIMPAN DIBATALKAN: User tidak login.');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _prediction = 'Gagal: Koneksi bermasalah';
          _confidence = 0.0;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _resetImage() {
    setState(() {
      _image = null;
      _prediction = 'Ambil atau unggah gambar untuk memulai deteksi';
      _confidence = 0.0;
      _diseaseDescription = null;
      _temporaryTreatment = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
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
      ),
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              'Deteksi Penyakit',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildMainContentContainer() {
    return Container(
      width: double.infinity,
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
            children: [
              _buildImageDisplay(),
              const SizedBox(height: 24.0),
              if (_isLoading)
                const CircularProgressIndicator(color: Color(0xFF00796B))
              else
                _buildResultDisplay(),
              const SizedBox(height: 24.0),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageDisplay() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 280.0,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.teal.shade200, width: 2),
            borderRadius: BorderRadius.circular(16.0),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black,
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child:
              _image == null
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt_outlined,
                        size: 80,
                        color: Colors.teal.shade300,
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        'Ambil atau unggah foto kucing',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                  : ClipRRect(
                    borderRadius: BorderRadius.circular(14.0),
                    child: Image.file(
                      _image!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
        ),
        if (_image != null) ...[
          const SizedBox(height: 8.0),
          TextButton(
            onPressed: _resetImage,
            child: Text(
              'Ganti Gambar',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.redAccent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResultDisplay() {
    if (_image == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          _prediction,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FIX 4: Mengganti ChilText dan widthFactor
          Container(
            width: double.infinity,
            child: Text(
              _prediction,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color:
                    _prediction.startsWith('Gagal')
                        ? Colors.redAccent
                        : Colors.teal.shade900,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (_confidence > 0) ...[
            const SizedBox(height: 10.0),
            Text(
              'Tingkat Keyakinan: ${_confidence.toStringAsFixed(0)}%',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.teal.shade700,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _confidence / 100,
              backgroundColor: Colors.grey[300],
              color:
                  _confidence < 50
                      ? Colors.red
                      : (_confidence < 75 ? Colors.orange : Colors.teal),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
          if (_diseaseDescription != null) ...[
            const Divider(height: 32),
            Text(
              'Penjelasan:',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5.0),
            Text(
              _diseaseDescription!,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.justify,
            ),
          ],
          if (_temporaryTreatment != null) ...[
            const SizedBox(height: 16.0),
            Text(
              'Penanganan Sementara:',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5.0),
            Text(
              _temporaryTreatment!,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.justify,
            ),
          ],
          if (_diseaseDescription != null)
            Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Text(
                'Peringatan: Ini adalah prediksi awal. Konsultasikan ke dokter hewan untuk diagnosis dan pengobatan yang tepat.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.red.shade700,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildElevatedButton(
          onPressed: _isLoading ? null : () => _pickImage(ImageSource.camera),
          icon: Icons.camera_alt,
          label: 'Kamera',
        ),
        _buildElevatedButton(
          onPressed: _isLoading ? null : () => _pickImage(ImageSource.gallery),
          icon: Icons.photo_library,
          label: 'Galeri',
        ),
      ],
    );
  }

  Widget _buildElevatedButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      label: Text(
        label,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
      ),
    );
  }
}
