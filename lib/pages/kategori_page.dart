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
      tintColor: Color(0xFFEDE9FD),
    ),
    _CategoryInfo(
      name: 'Ilustrasi',
      unitLabel: 'sketsa & komik',
      icon: Icons.brush_rounded,
      accentColor: Color(0xFFE95D8E),
      tintColor: Color(0xFFFCE9F1),
    ),
    _CategoryInfo(
      name: 'Fotografi',
      unitLabel: 'momen visual',
      icon: Icons.camera_alt_rounded,
      accentColor: Color(0xFF3E6AE1),
      tintColor: Color(0xFFEBF1FD),
    ),
    _CategoryInfo(
      name: 'Desain',
      unitLabel: 'identitas & tipografi',
      icon: Icons.auto_awesome_rounded,
      accentColor: Color(0xFF7B52E8),
      tintColor: Color(0xFFF1ECFD),
    ),
    _CategoryInfo(
      name: 'Digital Art',
      unitLabel: 'lukisan digital',
      icon: Icons.palette_rounded,
      accentColor: Color(0xFFD9468F),
      tintColor: Color(0xFFFBE9F3),
    ),
    _CategoryInfo(
      name: 'Lainnya',
      unitLabel: 'eksplorasi',
      icon: Icons.view_in_ar_rounded,
      accentColor: Color(0xFF5C6B8A),
      tintColor: Color(0xFFEEF1F6),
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
                        childAspectRatio: 1.55,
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
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: isSelected ? const Color(0xFFF5F2FF) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _selectedCategory = category.name),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? primary : const Color(0xFFEDE9F8),
              width: isSelected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isSelected ? primary : category.tintColor,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      category.icon,
                      size: 19,
                      color: isSelected ? Colors.white : category.accentColor,
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: primary,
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
                      fontSize: 13.5,
                      color: isSelected ? primary : const Color(0xFF1E1B3A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count ${category.unitLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8C86A0),
                      fontSize: 11,
                    ),
                  ),
                ],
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
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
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
    required this.tintColor,
  });

  final String name;
  final String unitLabel;
  final IconData icon;
  final Color accentColor;
  final Color tintColor;
}