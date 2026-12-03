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

            // 1. Sorotan Minggu Ini: Trending tercepat dalam 7 hari terakhir
            final now = DateTime.now();
            double trendingScore(Artwork art) {
              final hoursAge = now.difference(art.createdAt).inMinutes / 60.0;
              return (art.likes + 1) / (hoursAge.clamp(0, 10000) + 2);
            }

            final weeklyPool = filteredArtworks
                .where((art) => now.difference(art.createdAt).inDays <= 7)
                .toList();
            final spotlightPool =
                weeklyPool.isNotEmpty ? weeklyPool : filteredArtworks;

            Artwork? spotlightArtwork;
            if (spotlightPool.isNotEmpty) {
              final sortedTrending = [...spotlightPool]
                ..sort((a, b) => trendingScore(b).compareTo(trendingScore(a)));
              spotlightArtwork = sortedTrending.firstWhere(
                (art) => art.imageUrl != null && art.imageUrl!.isNotEmpty,
                orElse: () => sortedTrending.first,
              );
            }

            // 2. Untuk Inspirasimu: Likes terbanyak (prioritas yang ada gambar)
            final sortedByLikes = [...filteredArtworks]
              ..sort((a, b) {
                final aHasImg = a.imageUrl != null && a.imageUrl!.isNotEmpty;
                final bHasImg = b.imageUrl != null && b.imageUrl!.isNotEmpty;
                if (aHasImg != bHasImg) return bHasImg ? 1 : -1;
                return b.likes.compareTo(a.likes);
              });
            final inspirationArtworks = sortedByLikes.take(6).toList();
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
                          if (_store.unreadNotificationsCount > 0)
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

                  // Banner Moderasi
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

                  // Banner Sorotan Minggu Ini (dengan latar foto karya asli)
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

                  // Section: Karya terbaru (Pinterest 2-Kolom)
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
                      Text(
                        '${filteredArtworks.length} karya',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8C86A0),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Pinterest Masonry 2-Column Feed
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
                    _buildPinterestGrid(context, filteredArtworks),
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
    final description = artwork?.description.trim() ?? '';
    final likesLabel = artwork != null
        ? '${artwork.likes} Apresiasi'
        : '1.4k Apresiasi';
    final hasImage = artwork?.imageUrl != null && artwork!.imageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: artwork == null
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPostinganPage(artwork: artwork),
                ),
              );
            },
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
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
        child: Stack(
          children: [
            // Gambar karya sebagai latar belakang sorotan
            if (hasImage)
              Positioned.fill(
                child: Image.network(
                  artwork.imageUrl!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            // Overlay gradien agar foto terlihat & teks tetap kontras
            if (hasImage)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF2B1E6E).withValues(alpha: 0.78),
                        const Color(0xFF5B4BDB).withValues(alpha: 0.58),
                        const Color(0xFF9C367C).withValues(alpha: 0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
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
                          color: Colors.white.withValues(alpha: 0.22),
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
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          artwork?.category ?? 'Kurasi Komunitas',
                          style: const TextStyle(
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
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        child: const Icon(
                          Icons.person,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          creator,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.94),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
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
                          disabledBackgroundColor: Colors.white.withValues(
                            alpha: 0.7,
                          ),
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
                            Icons.favorite_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            likesLabel,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.95),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPinterestGrid(BuildContext context, List<Artwork> items) {
    final leftItems = <Widget>[];
    final rightItems = <Widget>[];

    for (var i = 0; i < items.length; i++) {
      final isLeft = i.isEven;
      // Tinggi bervariasi ala Pinterest: kiri (pendek-tinggi-sedang), kanan (tinggi-pendek-tinggi)
      final double imageHeight = isLeft
          ? ((i ~/ 2) % 2 == 0 ? 155.0 : 225.0)
          : ((i ~/ 2) % 2 == 0 ? 225.0 : 165.0);

      final card = Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _buildMasonryArtCard(
          context,
          items[i],
          imageHeight: imageHeight,
        ),
      );

      if (isLeft) {
        leftItems.add(card);
      } else {
        rightItems.add(card);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: leftItems)),
        const SizedBox(width: 12),
        Expanded(child: Column(children: rightItems)),
      ],
    );
  }

  Widget _buildMasonryArtCard(
    BuildContext context,
    Artwork art, {
    required double imageHeight,
  }) {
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDE9F8)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A5B4BDB),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: imageHeight,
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
                        color: Colors.white.withValues(alpha: 0.92),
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
                          color: Colors.white.withValues(alpha: 0.92),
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
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    art.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: Color(0xFF1E1B3A),
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 5),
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

  Widget _buildArtworkImage(BuildContext context, Artwork art) {
    if (art.imageUrl != null) {
      return Image.network(
        art.imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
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