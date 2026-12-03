import 'package:flutter/material.dart';

import '../creart_store.dart';
import 'detail_postingan_page.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  static const _categories = [
    _CategoryInfo(
      name: 'Semua',
      unitLabel: 'karya seni',
      icon: Icons.grid_view_rounded,
      accentColor: Color(0xFF5B4BDB),
      accentEndColor: Color(0xFF7F6BFF),
      tintStart: Color(0xFFECE8FF),
      tintEnd: Color(0xFFF6F4FF),
    ),
    _CategoryInfo(
      name: 'Ilustrasi',
      unitLabel: 'sketsa & komik',
      icon: Icons.brush_rounded,
      accentColor: Color(0xFFE14D80),
      accentEndColor: Color(0xFFFF7AA8),
      tintStart: Color(0xFFFFE6F0),
      tintEnd: Color(0xFFFFF4F8),
    ),
    _CategoryInfo(
      name: 'Fotografi',
      unitLabel: 'momen visual',
      icon: Icons.camera_alt_rounded,
      accentColor: Color(0xFF356AE6),
      accentEndColor: Color(0xFF5E9BFF),
      tintStart: Color(0xFFE6F0FF),
      tintEnd: Color(0xFFF3F8FF),
    ),
    _CategoryInfo(
      name: 'Desain',
      unitLabel: 'identitas & tipografi',
      icon: Icons.auto_awesome_rounded,
      accentColor: Color(0xFF7C3AED),
      accentEndColor: Color(0xFFA875FF),
      tintStart: Color(0xFFF0E7FF),
      tintEnd: Color(0xFFF8F4FF),
    ),
    _CategoryInfo(
      name: 'Digital Art',
      unitLabel: 'lukisan digital',
      icon: Icons.palette_rounded,
      accentColor: Color(0xFFC026A8),
      accentEndColor: Color(0xFFE863D6),
      tintStart: Color(0xFFFCE6FA),
      tintEnd: Color(0xFFFDF3FC),
    ),
    _CategoryInfo(
      name: 'Lainnya',
      unitLabel: 'eksplorasi',
      icon: Icons.view_in_ar_rounded,
      accentColor: Color(0xFF0D9488),
      accentEndColor: Color(0xFF2EC4B6),
      tintStart: Color(0xFFE4F8F5),
      tintEnd: Color(0xFFF2FCFA),
    ),
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  String _selectedSort = 'Populer';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = CreArtStore.instance;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: store,
          builder: (context, child) {
            final allActive = store.activeArtworks;
            final query = _searchQuery.toLowerCase();

            final visibleCategories = _categories.where((category) {
              return query.isEmpty ||
                  category.name.toLowerCase().contains(query) ||
                  category.unitLabel.toLowerCase().contains(query);
            }).toList();

            final visibleArtworks = allActive.where((artwork) {
              final matchesCategory = _selectedCategory == 'Semua' ||
                  artwork.category.toLowerCase() ==
                      _selectedCategory.toLowerCase();
              final matchesSearch = query.isEmpty ||
                  artwork.title.toLowerCase().contains(query) ||
                  artwork.creator.toLowerCase().contains(query) ||
                  artwork.category.toLowerCase().contains(query);
              return matchesCategory && matchesSearch;
            }).toList();

            if (_selectedSort == 'Populer') {
              visibleArtworks.sort((a, b) => b.likes.compareTo(a.likes));
            } else if (_selectedSort == 'Terbaru') {
              visibleArtworks.sort(
                (a, b) => b.createdAt.compareTo(a.createdAt),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pill EKSPLORASI KARYA
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1EEFC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.explore_rounded,
                          size: 13,
                          color: primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'EKSPLORASI KARYA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Jelajahi Kategori',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E1B3A),
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Temukan karya berdasarkan bidang & medium seni favoritmu dari para kreator Indonesia.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7B768C),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Search Bar + Filter
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFEDE9F8)),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value.trim()),
                            decoration: InputDecoration(
                              hintText: 'Cari kategori, karya, atau kreator...',
                              hintStyle: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF9C97AD),
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: Color(0xFF7B768C),
                                size: 20,
                              ),
                              suffixIcon: _searchQuery.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Hapus pencarian',
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                    ),
                              filled: true,
                              fillColor: Colors.transparent,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEDE9F8)),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: primary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Header Kategori Seni
                  Row(
                    children: [
                      const Text(
                        'Kategori Seni',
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
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${visibleCategories.length} Kategori Utama',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7B768C),
                          ),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategory = 'Semua'),
                        child: Text(
                          'Lihat Semua',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (visibleCategories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'Kategori tidak ditemukan.',
                          style: TextStyle(color: Color(0xFF8C86A0)),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      itemCount: visibleCategories.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.48,
                      ),
                      itemBuilder: (context, index) {
                        final category = visibleCategories[index];
                        final count = category.name == 'Semua'
                            ? allActive.length
                            : allActive
                                .where(
                                  (artwork) =>
                                      artwork.category.toLowerCase() ==
                                      category.name.toLowerCase(),
                                )
                                .length;
                        return _buildCategoryCard(category, count);
                      },
                    ),
                  const SizedBox(height: 26),

                  // Header Karya Terbaru + Sort Tabs
                  Text(
                    _selectedCategory == 'Semua'
                        ? 'Karya Terbaru'
                        : 'Karya $_selectedCategory',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E1B3A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Menampilkan ${visibleArtworks.length} karya pilihan',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8C86A0),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: ['Populer', 'Terbaru', 'Kurasi'].map((tab) {
                      final isSelected = _selectedSort == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _selectedSort = tab),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primary
                                  : const Color(0xFFF1EEFC),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              tab,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF5D5773),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  if (store.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (visibleArtworks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          _searchQuery.isEmpty
                              ? 'Belum ada karya di kategori ini.'
                              : 'Tidak ada karya yang cocok dengan pencarian.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF8C86A0)),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      itemCount: visibleArtworks.length,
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
                        visibleArtworks[index],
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

  Widget _buildCategoryCard(_CategoryInfo category, int count) {
    final isSelected = _selectedCategory == category.name;

    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = category.name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [category.accentColor, category.accentEndColor]
                : [category.tintStart, category.tintEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? category.accentColor
                : category.accentColor.withValues(alpha: 0.16),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: category.accentColor.withValues(alpha: 0.32),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: category.accentColor.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Stack(
          children: [
            // Ornamen lingkaran lembut di pojok kanan atas
            Positioned(
              right: -18,
              top: -18,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.12)
                      : category.accentColor.withValues(alpha: 0.08),
                ),
              ),
            ),
            // Ikon dekoratif besar samar di pojok kanan bawah
            Positioned(
              right: -6,
              bottom: -10,
              child: Icon(
                category.icon,
                size: 58,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.16)
                    : category.accentColor.withValues(alpha: 0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.22)
                              : Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isSelected
                              ? null
                              : [
                                  BoxShadow(
                                    color: category.accentColor
                                        .withValues(alpha: 0.12),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                        ),
                        child: Icon(
                          category.icon,
                          size: 20,
                          color:
                              isSelected ? Colors.white : category.accentColor,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: category.accentColor,
                          ),
                        ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1E1B3A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$count ${category.unitLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.88)
                              : category.accentColor.withValues(alpha: 0.85),
                          fontSize: 11.5,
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
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPostinganPage(artwork: artwork),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFEDE9F8)),
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildArtworkImage(context, artwork),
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
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 12,
                          color: Color(0xFF8C86A0),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            artwork.creator,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF8C86A0),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildArtworkImage(BuildContext context, Artwork artwork) {
    if (artwork.imageUrl != null) {
      return Image.network(
        artwork.imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _buildArtworkPlaceholder(artwork),
      );
    }
    return _buildArtworkPlaceholder(artwork);
  }

  Widget _buildArtworkPlaceholder(Artwork artwork) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [artwork.color1, artwork.color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.palette_outlined, color: Color(0xFF5B4BDB), size: 30),
      ),
    );
  }
}

class _CategoryInfo {
  const _CategoryInfo({
    required this.name,
    required this.unitLabel,
    required this.icon,
    required this.accentColor,
    required this.accentEndColor,
    required this.tintStart,
    required this.tintEnd,
  });

  final String name;
  final String unitLabel;
  final IconData icon;
  final Color accentColor;
  final Color accentEndColor;
  final Color tintStart;
  final Color tintEnd;
}