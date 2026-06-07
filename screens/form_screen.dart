import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_service.dart';

class FormScreen extends StatefulWidget {
  final Mahasiswa? mahasiswa;

  const FormScreen({super.key, this.mahasiswa});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  late final TextEditingController _nimController;
  late final TextEditingController _namaController;
  late final TextEditingController _jurusanController;

  bool _isLoading = false;
  bool get _isEditMode => widget.mahasiswa != null;

  @override
  void initState() {
    super.initState();
    _nimController = TextEditingController(text: widget.mahasiswa?.nim ?? '');
    _namaController = TextEditingController(text: widget.mahasiswa?.nama ?? '');
    _jurusanController = TextEditingController(text: widget.mahasiswa?.jurusan ?? '');
  }

  @override
  void dispose() {
    _nimController.dispose();
    _namaController.dispose();
    _jurusanController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final mahasiswaData = Mahasiswa(
      nim: _nimController.text.trim(),
      nama: _namaController.text.trim(),
      jurusan: _jurusanController.text.trim(),
    );

    try {
      if (_isEditMode) {
        await _apiService.updateMahasiswa(widget.mahasiswa!.id!, mahasiswaData);
      } else {
        await _apiService.createMahasiswa(mahasiswaData);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditMode
              ? 'Data berhasil diperbarui!'
              : 'Data berhasil ditambahkan!'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      Navigator.pop(context, true);
    } on UnauthorizedException {
      if (!mounted) return;
      _showError('Sesi habis. Silakan login kembali.');
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditMode ? 'Edit Mahasiswa' : 'Tambah Mahasiswa',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const Text(
              'Telkom University',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFE31E24),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(18),
          child: Container(
            color: const Color(0xFFE31E24),
            padding: const EdgeInsets.only(bottom: 5),
            child: const Text(
              'by Bianka Rosa (103012300335)',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCard(children: [
                _buildField(
                  controller: _nimController,
                  label: 'NIM',
                  hint: 'Contoh: 123456789',
                  icon: Icons.badge_outlined,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'NIM wajib diisi';
                    if (val.length < 5) return 'NIM minimal 5 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildField(
                  controller: _namaController,
                  label: 'Nama Lengkap',
                  hint: 'Contoh: Budi Santoso',
                  icon: Icons.person_outline,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Nama wajib diisi';
                    if (val.length < 3) return 'Nama minimal 3 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildField(
                  controller: _jurusanController,
                  label: 'Jurusan',
                  hint: 'Contoh: Teknik Informatika',
                  icon: Icons.school_outlined,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Jurusan wajib diisi';
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE31E24),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          _isEditMode ? 'Simpan Perubahan' : 'Tambah Data',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'by Bianka Rosa (103012300335)',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade500),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE31E24), width: 1.5),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}