import 'package:flutter/material.dart';

import '../creart_store.dart';
import 'detail_postingan_page.dart';
import 'notifikasi_page.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final CreArtStore _store = CreArtStore.instance;
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  final List<String> _categories = const [
    'Semua',
    'Ilustrasi',
    'Fotografi',
    'Desain',
    'Digital Art',
  ];

  @override
  void initState() {
    super.initState();
    _store.loadModerationData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, child) {
            if (_store.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final activeArtworks = _store.activeArtworks;
            final filteredArtworks = activeArtworks.where((art) {
              final matchesCategory = _selectedCategory == 'Semua' ||
                  art.category.toLowerCase() == _selectedCategory.toLowerCase();
              final matchesSearch = _searchQuery.isEmpty ||
                  art.title.toLowerCase().contains(_searchQuery) ||
                  art.creator.toLowerCase().contains(_searchQuery) ||
                  art.category.toLowerCase().contains(_searchQuery);
              return matchesCategory && matchesSearch;
            }).toList();

            final spotlightArtwork =
                filteredArtworks.isNotEmpty ? filteredArtworks.first : null;
            final inspirationArtworks = filteredArtworks.take(6).toList();
            final displayName = _store.userName.isNotEmpty
                ? _store.userName
                : 'Kreator';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Sapaan + Notifikasi + Avatar
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, $displayName 👋',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E1B3A),
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Temukan ide segar & karya terbaik hari ini.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7B768C),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const NotifikasiPage(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Color(0xFF2D2847),
                              size: 26,
                            ),
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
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
                      const SizedBox(width: 4),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFE9E3FA),
                        backgroundImage: _store.profilePhotoUrl != null
                            ? NetworkImage(_store.profilePhotoUrl!)
                            : null,
                        child: _store.profilePhotoUrl == null
                            ? Icon(Icons.person_rounded, color: primary)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Banner Moderasi (dari Diza)
                  if (_store.moderationData != null &&
                      (_store.moderationData!['status'] ?? 'active') !=
                          'active')
                    _buildModerationBanner(_store.moderationData!),

                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFEDE9F8)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D5B4BDB),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value.trim().toLowerCase();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari karya, kreator, atau gaya seni...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9C97AD),
                          fontSize: 13.5,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF7B768C),
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : Padding(
                                padding: const EdgeInsets.all(6),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1EEFC),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                    color: primary,
                                  ),
                                ),
                              ),
                        filled: true,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kategori Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map(_buildChip).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Banner Sorotan Minggu Ini
                  _buildSpotlightBanner(context, spotlightArtwork),
                  const SizedBox(height: 26),

                  // Section: Untuk inspirasimu
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Untuk inspirasimu',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E1B3A),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => _selectedCategory = 'Semua');
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: primary,
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'Lihat semua',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(Icons.chevron_right_rounded, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Horizontal Inspiration Cards
                  SizedBox(
                    height: 224,
                    child: inspirationArtworks.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada karya tersedia.',
                              style: TextStyle(color: Color(0xFF8C86A0)),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: inspirationArtworks.length,
                            itemBuilder: (context, index) => _buildArtCard(
                              context,
                              inspirationArtworks[index],
                            ),
                          ),
                  ),
                  const SizedBox(height: 26),

                  // Section: Karya terbaru
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Karya terbaru',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1E1B3A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1EEFC),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Feed',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: primary,
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'Jelajahi',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(Icons.chevron_right_rounded, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Vertical Feed List
                  if (filteredArtworks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'Tidak ada karya yang sesuai.',
                          style: TextStyle(color: Color(0xFF8C86A0)),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredArtworks.length,
                      itemBuilder: (context, index) => _buildListArtCard(
                        context,
                        filteredArtworks[index],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSpotlightBanner(BuildContext context, Artwork? artwork) {
    final primary = Theme.of(context).colorScheme.primary;
    final title = artwork?.title ?? 'Eksplorasi Warna Surealis';
    final creator = artwork?.creator ?? 'Kolektif Kreatif ID';
    final likesLabel = artwork != null ? '${artwork.likes} Apresiasi' : '1.4k Apresiasi';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B4BDB), Color(0xFF8B4CD8), Color(0xFFB5458F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x335B4BDB),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'SOROTAN MINGGU INI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Kurasi Komunitas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                child: const Icon(Icons.person, size: 13, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  creator,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: artwork == null
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetailPostinganPage(artwork: artwork),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: primary,
                  disabledBackgroundColor: Colors.white.withValues(alpha: 0.7),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Karya',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.favorite_border_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    likesLabel,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    final isSelected = _selectedCategory == label;
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => setState(() => _selectedCategory = label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? primary : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? primary : const Color(0xFFEDE9F8),
            ),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x2E5B4BDB),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(Icons.check_rounded, size: 15, color: Colors.white),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF4B4563),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArtCard(BuildContext context, Artwork art) {
    final handle = '@${art.creator.toLowerCase().replaceAll(' ', '')}';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPostinganPage(artwork: art),
          ),
        );
      },
      child: Container(
        width: 168,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDE9F8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 142,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildArtworkImage(context, art),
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
                        art.category,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D2847),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: GestureDetector(
                      onTap: () => _store.toggleLike(art),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          art.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 15,
                          color: art.isLiked
                              ? const Color(0xFFE95D8E)
                              : const Color(0xFF5D5773),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    art.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF1E1B3A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          handle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF8C86A0),
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.favorite_rounded,
                        size: 12,
                        color: Color(0xFFE95D8E),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${art.likes}',
                        style: const TextStyle(
                          color: Color(0xFF5D5773),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildListArtCard(BuildContext context, Artwork art) {
    final primary = Theme.of(context).colorScheme.primary;
    final initial =
        art.creator.isNotEmpty ? art.creator[0].toUpperCase() : 'K';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDE9F8)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailPostinganPage(artwork: art),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 78,
                  height: 78,
                  child: _buildArtworkImage(context, art),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1EEFC),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            art.category,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      art.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Color(0xFF1E1B3A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 9,
                          backgroundColor: const Color(0xFFE9E3FA),
                          child: Text(
                            initial,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            art.creator,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF7B768C),
                            ),
                          ),
                        ),
                        Icon(
                          art.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 14,
                          color: art.isLiked
                              ? const Color(0xFFE95D8E)
                              : const Color(0xFF8C86A0),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${art.likes}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5D5773),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _store.toggleSave(art),
                icon: Icon(
                  art.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: art.isSaved ? primary : const Color(0xFF9C97AD),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArtworkImage(BuildContext context, Artwork art) {
    if (art.imageUrl != null) {
      return Image.network(
        art.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildPlaceholder(context, art),
      );
    }
    return _buildPlaceholder(context, art);
  }

  Widget _buildPlaceholder(BuildContext context, Artwork art) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [art.color1, art.color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.palette_outlined,
          color: Theme.of(context).colorScheme.primary,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildModerationBanner(Map<String, dynamic> moderation) {
    final status = moderation['status'];
    final reason = moderation['moderationReason'] ?? '-';
    final duration = moderation['moderationDuration'] ?? '-';
    final endDate = moderation['moderationEndDate'];

    String statusText;
    String restrictionText;

    if (status == 'needs_attention') {
      statusText = 'Perlu Perhatian';
      restrictionText =
          'Selama periode ini, Anda sementara tidak dapat mengunggah postingan.';
    } else if (status == 'sanctioned') {
      statusText = 'Disanksi';
      restrictionText =
          'Fitur unggah, like, komentar, dan simpan sementara dibatasi.';
    } else {
      statusText = 'Suspensi';
      restrictionText =
          'Akses akun Anda sementara dibatasi selama masa suspensi.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '⚠️ Pemberitahuan Akun',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text('Akun Anda sedang dalam status $statusText'),
          const SizedBox(height: 6),
          Text('Alasan: $reason'),
          Text('Durasi: $duration hari'),
          Text(
            'Berlaku hingga: ${endDate != null ? endDate.toDate().toString().substring(0, 10) : '-'}',
          ),
          const SizedBox(height: 6),
          Text(restrictionText),
        ],
      ),
    );
  }
}