import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../auth_service.dart';
import '../creart_store.dart';
import 'detail_postingan_page.dart';
import 'edit_profil_page.dart';
import 'notifikasi_page.dart';
import 'tentang_page.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final ImagePicker _imagePicker = ImagePicker();
  int _selectedTabIndex = 0; // 0: Karya, 1: Koleksi, 2: Disukai
  bool _isUpdatingPhoto = false;
  bool _isSigningOut = false;

  Future<void> _selectProfilePhoto() async {
    if (_isUpdatingPhoto) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final pickedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (pickedImage == null || !mounted) return;

      setState(() => _isUpdatingPhoto = true);
      final bytes = await pickedImage.readAsBytes();
      await CreArtStore.instance.updateProfilePhoto(
        bytes,
        fileName: pickedImage.name,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui foto profil: $error')),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingPhoto = false);
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Kamu akan kembali ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD14338),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSigningOut = true);
    try {
      await CreArtAuthService.instance.signOut();
    } on FirebaseAuthException catch (error) {
      _showSignOutError(authErrorMessage(error));
    } on FirebaseException catch (error) {
      _showSignOutError(authErrorMessage(error));
    } catch (error) {
      _showSignOutError('Gagal keluar dari akun: $error');
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  void _showSignOutError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final store = CreArtStore.instance;
    final primary = Theme.of(context).colorScheme.primary;

    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        final myArtworks = store.myArtworks;
        final savedArtworks = store.savedArtworks;
        final likedArtworks = store.activeArtworks
            .where((art) => art.isLiked)
            .toList();

        final shownArtworks = switch (_selectedTabIndex) {
          0 => myArtworks,
          1 => savedArtworks,
          _ => likedArtworks,
        };

        final appreciationCount = myArtworks.fold<int>(
          0,
          (total, artwork) => total + artwork.likes,
        );

        final displayName = store.userName.isEmpty
            ? 'Nama pengguna'
            : store.userName;
        final handle = store.username.isEmpty ? 'kreator' : store.username;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F7FC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            centerTitle: true,
            title: const Text(
              'CreArt',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: Color(0xFF1E1B3A),
              ),
            ),
            actions: [
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF2D2847),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotifikasiPage(),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    right: 11,
                    top: 11,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE95D8E),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: CircleAvatar(
                  radius: 15,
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
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Cover Banner + Overlapping Avatar
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 112,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFFC5B8FA),
                          Color(0xFFE2D3FA),
                          Color(0xFFF8D6E6),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 14, 16, 0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CircleIconButton(
                              icon: Icons.share_outlined,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Tautan profil @$handle disalin.',
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            _CircleIconButton(
                              icon: Icons.settings_outlined,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const TentangPage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -44,
                    child: Semantics(
                      button: true,
                      label: 'Ubah foto profil',
                      child: GestureDetector(
                        onTap: _selectProfilePhoto,
                        child: Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x1F5B4BDB),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 42,
                                backgroundColor: const Color(0xFFE9E3FA),
                                backgroundImage: store.profilePhotoUrl == null
                                    ? null
                                    : NetworkImage(store.profilePhotoUrl!),
                                child: store.profilePhotoUrl == null
                                    ? Icon(
                                        Icons.person_rounded,
                                        size: 42,
                                        color: primary,
                                      )
                                    : null,
                              ),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: _isUpdatingPhoto
                                    ? const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.camera_alt_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 54),

              if (store.profileLoadError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    'Gagal memuat data akun: ${store.profileLoadError}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFB64036)),
                  ),
                ),

              // Nama + Verified Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E1B3A),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.verified_rounded, size: 20, color: primary),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '@$handle • Kreator CreArt',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),

              if (store.bio.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 12, 28, 0),
                  child: Text(
                    store.bio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF5D5773),
                      height: 1.5,
                    ),
                  ),
                ),

              const SizedBox(height: 14),
              // Link Chips
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _MiniChip(
                    icon: Icons.palette_outlined,
                    label: 'creart.id/$handle',
                  ),
                  const SizedBox(width: 8),
                  _MiniChip(
                    icon: Icons.alternate_email_rounded,
                    label: '@$handle',
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Card Statistik
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFEDE9F8)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatItem(angka: '${myArtworks.length}', label: 'Karya'),
                      _StatItem(
                        angka: '$appreciationCount',
                        label: 'Apresiasi',
                        highlight: true,
                      ),
                      _StatItem(
                        angka: '${savedArtworks.length}',
                        label: 'Tersimpan',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Tombol Edit Profil + Statistik
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFF3F1FC),
                            foregroundColor: primary,
                            side: const BorderSide(color: Color(0xFFE4DEF9)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: store.isProfileLoading
                              ? null
                              : () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => EditProfilPage(
                                      fullName: store.userName,
                                      username: store.username,
                                      email: store.email,
                                      phoneNumber: store.phoneNumber,
                                    ),
                                  ),
                                ),
                          icon: store.isProfileLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.edit_outlined, size: 18),
                          label: const Text(
                            'Edit profil',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F1FC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE4DEF9)),
                      ),
                      child: const Icon(
                        Icons.auto_graph_rounded,
                        color: Color(0xFF2D2847),
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 3 Pill Tabs: Karya / Koleksi / Disukai
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEDE9F8)),
                  ),
                  child: Row(
                    children: [
                      _buildPillTab(
                        index: 0,
                        icon: Icons.grid_view_rounded,
                        label: 'Karya (${myArtworks.length})',
                      ),
                      _buildPillTab(
                        index: 1,
                        icon: Icons.bookmark_border_rounded,
                        label: 'Koleksi (${savedArtworks.length})',
                      ),
                      _buildPillTab(
                        index: 2,
                        icon: Icons.favorite_border_rounded,
                        label: 'Disukai (${likedArtworks.length})',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Grid Karya
              if (shownArtworks.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                  child: Column(
                    children: [
                      Icon(
                        _selectedTabIndex == 1
                            ? Icons.bookmark_border_rounded
                            : _selectedTabIndex == 2
                            ? Icons.favorite_border_rounded
                            : Icons.palette_outlined,
                        size: 42,
                        color: const Color(0xFFAAA4B4),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _selectedTabIndex == 1
                            ? 'Belum ada karya tersimpan.'
                            : _selectedTabIndex == 2
                            ? 'Belum ada karya yang disukai.'
                            : 'Kamu belum membagikan karya.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF8C86A0)),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    itemCount: shownArtworks.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.72,
                        ),
                    itemBuilder: (context, index) => _buildArtworkCard(
                      context,
                      store,
                      shownArtworks[index],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Tombol Keluar dari Akun
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 50,
                  child: TextButton.icon(
                    onPressed: _isSigningOut ? null : _signOut,
                    icon: _isSigningOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.logout_rounded, size: 19),
                    label: Text(
                      _isSigningOut ? 'Keluar...' : 'Keluar dari Akun',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF0EE),
                      foregroundColor: const Color(0xFFD14338),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: Color(0xFFFAD7D3)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPillTab({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedTabIndex == index;
    final primary = Theme.of(context).colorScheme.primary;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : const Color(0xFF6B6580),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : const Color(0xFF6B6580),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArtworkCard(
    BuildContext context,
    CreArtStore store,
    Artwork artwork,
  ) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailPostinganPage(artwork: artwork),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEDE9F8)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    artwork.imageUrl == null
                        ? Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [artwork.color1, artwork.color2],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Icon(
                              Icons.palette_outlined,
                              size: 38,
                              color: primary,
                            ),
                          )
                        : Image.network(
                            artwork.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.broken_image_outlined,
                              size: 34,
                              color: primary,
                            ),
                          ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          artwork.category,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D2847),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artwork.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: Color(0xFF1E1B3A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      artwork.creator,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8C86A0),
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => store.toggleLike(artwork),
                          child: Row(
                            children: [
                              Icon(
                                artwork.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 15,
                                color: artwork.isLiked
                                    ? const Color(0xFFE95D8E)
                                    : const Color(0xFF8C86A0),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${artwork.likes}',
                                style: const TextStyle(
                                  color: Color(0xFF5D5773),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => store.toggleSave(artwork),
                          child: Icon(
                            artwork.isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 16,
                            color: artwork.isSaved
                                ? primary
                                : const Color(0xFF9C97AD),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: const Color(0xFF2D2847)),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEFC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4B4563),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.angka,
    required this.label,
    this.highlight = false,
  });

  final String angka;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          angka,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
            color: highlight
                ? Theme.of(context).colorScheme.primary
                : const Color(0xFF1E1B3A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF8C86A0), fontSize: 12),
        ),
      ],
    );
  }
}