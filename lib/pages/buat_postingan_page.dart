import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../creart_store.dart';

class BuatPostinganPage extends StatefulWidget {
  const BuatPostinganPage({super.key});

  @override
  State<BuatPostinganPage> createState() => _BuatPostinganPageState();
}

class _BuatPostinganPageState extends State<BuatPostinganPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  final List<String> _categories = const [
    'Ilustrasi',
    'Fotografi',
    'Desain',
    'Digital Art',
    'Lainnya',
  ];

  String? _selectedCategory;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = picked.name;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    }
  }

  Future<void> _publishArtwork() async {
    if (CreArtStore.instance.isPostingRestricted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(CreArtStore.instance.postingRestrictionMessage)),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori seni terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isPublishing = true);

    try {
      await CreArtStore.instance.addArtwork(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory!,
        imageBytes: _selectedImageBytes,
        imageName: _selectedImageName,
      );

      if (!mounted) return;
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedCategory = null;
        _selectedImageBytes = null;
        _selectedImageName = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Karya berhasil dipublikasikan! ✨')),
      );

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mempublikasikan karya: $e')),
      );
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = CreArtStore.instance;
    final primary = Theme.of(context).colorScheme.primary;

    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        final isRestricted = store.isPostingRestricted;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F7FC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            centerTitle: true,
            leading: Navigator.canPop(context)
                ? IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 28),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: const Text(
              'Buat Postingan',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: Color(0xFF1E1B3A),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFE9E3FA),
                  backgroundImage: store.profilePhotoUrl != null
                      ? NetworkImage(store.profilePhotoUrl!)
                      : null,
                  child: store.profilePhotoUrl == null
                      ? Icon(Icons.person_rounded, size: 18, color: primary)
                      : null,
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isRestricted) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFCC99)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.block_rounded,
                            color: Color(0xFFD96B00),
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Fitur Unggah Dibatasi Sementara',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: Color(0xFF9A4B00),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  store.postingRestrictionMessage,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF9A4B00),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Area Pilih Gambar
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFEDE9F8)),
                    ),
                    child: _selectedImageBytes != null
                        ? Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.memory(
                                  _selectedImageBytes!,
                                  height: 230,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _selectedImageBytes = null;
                                    _selectedImageName = null;
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.65,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : GestureDetector(
                            onTap: isRestricted
                                ? null
                                : () => _pickImage(ImageSource.gallery),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 28,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF6F4FD),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFDCD4F8),
                                  width: 1.2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 58,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF5B4BDB),
                                          Color(0xFF7B61FF),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x2E5B4BDB),
                                          blurRadius: 14,
                                          offset: Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.upload_file_rounded,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Pilih karya dari perangkat',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1E1B3A),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Ketuk untuk memilih foto atau gambar dari\ngaleri (PNG, JPG, WEBP maks 20MB)',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF7B768C),
                                      height: 1.45,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _SourcePill(
                                        icon: Icons.camera_alt_outlined,
                                        label: 'Kamera',
                                        onTap: isRestricted
                                            ? () {}
                                            : () =>
                                                _pickImage(ImageSource.camera),
                                      ),
                                      const SizedBox(width: 8),
                                      _SourcePill(
                                        icon: Icons.photo_library_outlined,
                                        label: 'Galeri',
                                        onTap: isRestricted
                                            ? () {}
                                            : () =>
                                                _pickImage(ImageSource.gallery),
                                      ),
                                      const SizedBox(width: 8),
                                      _SourcePill(
                                        icon: Icons.cloud_outlined,
                                        label: 'Cloud',
                                        onTap: isRestricted
                                            ? () {}
                                            : () =>
                                                _pickImage(ImageSource.gallery),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 22),

                  // Judul karya
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Judul karya',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E1B3A),
                            ),
                          ),
                          Text(
                            ' *',
                            style: TextStyle(
                              color: Color(0xFFE95D8E),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${_titleController.text.length}/80',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8C86A0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    enabled: !isRestricted,
                    maxLength: 80,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      counterText: '',
                      fillColor: Colors.white,
                      hintText: 'Beri judul yang memikat untuk karyamu...',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Judul karya wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 18),

                  // Deskripsi
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Deskripsi & Cerita di balik karya',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E1B3A),
                        ),
                      ),
                      Text(
                        '${_descriptionController.text.length}/500',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8C86A0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    enabled: !isRestricted,
                    maxLines: 4,
                    maxLength: 500,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      counterText: '',
                      fillColor: Colors.white,
                      hintText:
                          'Ceritakan ide, inspirasi, proses kreasi, alat atau software yang kamu gunakan...',
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Kategori seni
                  const Row(
                    children: [
                      Text(
                        'Kategori seni',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E1B3A),
                        ),
                      ),
                      Text(
                        ' *',
                        style: TextStyle(
                          color: Color(0xFFE95D8E),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      fillColor: Colors.white,
                      hintText: 'Pilih kategori seni...',
                    ),
                    items: _categories
                        .map(
                          (cat) =>
                              DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    onChanged: isRestricted
                        ? null
                        : (value) => setState(() => _selectedCategory = value),
                  ),
                  const SizedBox(height: 28),

                  // Tombol Publikasikan
                  Container(
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: isRestricted
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF5B4BDB), Color(0xFF7B61FF)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                      color: isRestricted ? const Color(0xFFD5D1E0) : null,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: isRestricted
                          ? null
                          : const [
                              BoxShadow(
                                color: Color(0x3D5B4BDB),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: (_isPublishing || isRestricted)
                          ? null
                          : _publishArtwork,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: _isPublishing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isRestricted
                                  ? Icons.lock_outline_rounded
                                  : Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                      label: Text(
                        isRestricted
                            ? 'Unggah Karya Dibatasi'
                            : (_isPublishing
                                  ? 'Mengunggah...'
                                  : 'Publikasikan karya'),
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text.rich(
                    TextSpan(
                      text: 'Dengan mempublikasikan, Anda menyetujui ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8C86A0),
                      ),
                      children: [
                        TextSpan(
                          text: 'Pedoman Komunitas CreArt.',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SourcePill extends StatelessWidget {
  const _SourcePill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE7E2F4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D2847),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}