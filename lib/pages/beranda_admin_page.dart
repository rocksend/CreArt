import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../creart_store.dart';
import 'detail_postingan_page.dart';

class BerandaAdminPage extends StatefulWidget {
  const BerandaAdminPage({super.key});

  @override
  State<BerandaAdminPage> createState() => _BerandaAdminPageState();
}

class _BerandaAdminPageState extends State<BerandaAdminPage> {
  final CreArtStore store = CreArtStore.instance;

  int selectedMenu = 0; // 0 Ringkasan, 1 Postingan, 2 Pengguna, 3 Laporan
  int postFilter = 0; // 0 Aktif, 1 Sampah, 2 Riwayat
  int userFilter = 0; // 0 Semua, 1 Aktif, 2 Dibatasi, 3 Nonaktif
  int reportFilter = 0; // 0 Menunggu, 1 Selesai, 2 Semua

  String postSearchQuery = '';
  String userSearchQuery = '';
  Timer? _userSearchDebounce;

  final TextEditingController postSearchController = TextEditingController();
  final TextEditingController userSearchController = TextEditingController();

  static const Color primary = Color(0xFF5B4BDB);
  static const Color lightPurple = Color(0xFFF1EEFC);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF1E1B3A);
  static const Color textMuted = Color(0xFF7B768C);
  static const Color borderSoft = Color(0xFFEDE9F8);

  final List<String> menuTitles = const [
    'Ringkasan',
    'Postingan',
    'Pengguna',
    'Laporan',
  ];

  final List<IconData> menuIcons = const [
    Icons.dashboard_rounded,
    Icons.collections_outlined,
    Icons.people_outline_rounded,
    Icons.flag_outlined,
  ];

  @override
  void dispose() {
    _userSearchDebounce?.cancel();
    postSearchController.dispose();
    userSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;
            return isDesktop ? _buildDesktopLayout() : _buildMobileLayout();
          },
        );
      },
    );
  }

  // ================= LAYOUTS =================

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: background,
      body: Row(
        children: [
          Container(
            width: 220,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(right: BorderSide(color: borderSoft)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 28),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.palette_rounded, color: primary, size: 28),
                    SizedBox(width: 8),
                    Text(
                      'CreArt',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: lightPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'ADMIN PANEL',
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                ...List.generate(menuTitles.length, (i) {
                  final selected = selectedMenu == i;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 3,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => selectedMenu = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? lightPurple : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              menuIcons[i],
                              size: 20,
                              color: selected ? primary : textMuted,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              menuTitles[i],
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected ? primary : textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _confirmLogout,
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 18,
                        color: Color(0xFFD14338),
                      ),
                      label: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Color(0xFFD14338),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFAD7D3)),
                        backgroundColor: const Color(0xFFFFF5F4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: borderSoft)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        menuTitles[selectedMenu],
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                        ),
                      ),
                      const Spacer(),
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: lightPurple,
                        child: Text(
                          'A',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Admin CreArt',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildPageContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.palette_rounded,
                color: primary,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Admin • ${menuTitles[selectedMenu]}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: textDark,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFFD14338),
              size: 21,
            ),
            onPressed: _confirmLogout,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildPageContent(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: borderSoft)),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedMenu,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: primary,
          unselectedItemColor: textMuted,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          onTap: (index) => setState(() => selectedMenu = index),
          items: List.generate(
            menuTitles.length,
            (i) => BottomNavigationBarItem(
              icon: Icon(menuIcons[i]),
              label: menuTitles[i],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageContent() {
    return switch (selectedMenu) {
      0 => _buildDashboard(),
      1 => _buildPostManagement(),
      2 => _buildUserManagement(),
      _ => _buildReportManagement(),
    };
  }

  // ================= 1. RINGKASAN =================

  Widget _buildDashboard() {
    final activePosts = store.activeArtworks;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Ringkas
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5B4BDB), Color(0xFF7B61FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, Admin CreArt 👋',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pantau karya, komentar, pengguna, dan laporan dari satu tempat.',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4 Kartu Statistik Ringkas (2x2)
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 700 ? 4 : 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisExtent: 82,
            children: [
              _compactStatCard(
                'Postingan Aktif',
                '${store.totalActiveArtworks}',
                Icons.collections_outlined,
                primary,
                onTap: () => setState(() => selectedMenu = 1),
              ),
              _compactStatCard(
                'Di Sampah',
                '${store.totalDeletedArtworks}',
                Icons.delete_outline_rounded,
                const Color(0xFFD14338),
                onTap: () => setState(() {
                  selectedMenu = 1;
                  postFilter = 1;
                }),
              ),
              StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .snapshots(),
                builder: (context, snap) => _compactStatCard(
                  'Pengguna',
                  snap.hasData ? '${snap.data!.docs.length}' : '—',
                  Icons.people_outline_rounded,
                  const Color(0xFF2E7D32),
                  onTap: () => setState(() => selectedMenu = 2),
                ),
              ),
              StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('reports')
                    .where('status', isEqualTo: 'pending')
                    .snapshots(),
                builder: (context, snap) => _compactStatCard(
                  'Laporan Baru',
                  snap.hasData ? '${snap.data!.docs.length}' : '—',
                  Icons.flag_outlined,
                  const Color(0xFFE67E22),
                  onTap: () => setState(() => selectedMenu = 3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Postingan Terbaru
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Postingan Terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => selectedMenu = 1),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (activePosts.isEmpty)
            _emptyBox('Belum ada postingan aktif.')
          else
            ...activePosts.take(5).map((art) => _buildAdminPostItem(art)),
        ],
      ),
    );
  }

  // ================= 2. POSTINGAN =================

  Widget _buildPostManagement() {
    final activePosts = store.activeArtworks;
    final deletedPosts = store.deletedArtworks;
    final baseList = postFilter == 1 ? deletedPosts : activePosts;

    final shownPosts = baseList.where((art) {
      if (postSearchQuery.isEmpty) return true;
      return art.title.toLowerCase().contains(postSearchQuery) ||
          art.creator.toLowerCase().contains(postSearchQuery);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              _filterChip('Aktif (${activePosts.length})', postFilter == 0, () {
                setState(() => postFilter = 0);
              }),
              _filterChip('Sampah (${deletedPosts.length})', postFilter == 1, () {
                setState(() => postFilter = 1);
              }),
              _filterChip('Riwayat Moderasi', postFilter == 2, () {
                setState(() => postFilter = 2);
              }),
            ],
          ),
          const SizedBox(height: 14),
          if (postFilter == 2)
            _buildModerationHistory()
          else ...[
            TextField(
              controller: postSearchController,
              onChanged: (v) =>
                  setState(() => postSearchQuery = v.toLowerCase().trim()),
              decoration: InputDecoration(
                hintText: 'Cari judul atau kreator...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: postSearchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          postSearchController.clear();
                          setState(() => postSearchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: borderSoft),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: borderSoft),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (shownPosts.isEmpty)
              _emptyBox(
                postFilter == 1
                    ? 'Sampah postingan kosong.'
                    : 'Tidak ada postingan ditemukan.',
              )
            else
              ...shownPosts.map(_buildAdminPostItem),
          ],
        ],
      ),
    );
  }

  Widget _buildAdminPostItem(Artwork artwork) {
    final imageUrl = artwork.imageUrl?.trim() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderSoft),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 48,
            height: 48,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _artThumbPlaceholder(artwork),
                  )
                : _artThumbPlaceholder(artwork),
          ),
        ),
        title: Text(
          artwork.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
            color: textDark,
          ),
        ),
        subtitle: Text(
          '${artwork.creator} • ${artwork.category}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: textMuted),
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded, color: textMuted),
          onSelected: (value) async {
            if (value == 'comments') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPostinganPage(artwork: artwork),
                ),
              );
            } else if (value == 'note') {
              _showModerationNoteDialog(artwork, deleting: false);
            } else if (value == 'delete') {
              _showModerationNoteDialog(artwork, deleting: true);
            } else if (value == 'restore') {
              await _restoreArtwork(artwork);
            } else if (value == 'permanent') {
              await _permanentlyDeleteArtwork(artwork);
            }
          },
          itemBuilder: (_) => artwork.status == 'terhapus'
              ? const [
                  PopupMenuItem(
                    value: 'restore',
                    child: Row(
                      children: [
                        Icon(Icons.restore_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Pulihkan'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'permanent',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_forever_rounded,
                          size: 18,
                          color: Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Hapus Permanen',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ]
              : const [
                  PopupMenuItem(
                    value: 'comments',
                    child: Row(
                      children: [
                        Icon(Icons.comment_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Kelola Komentar'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'note',
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Beri Peringatan'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Colors.red,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Hapus Postingan',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
        ),
      ),
    );
  }

  Widget _artThumbPlaceholder(Artwork artwork) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [artwork.color1, artwork.color2]),
      ),
      child: const Icon(Icons.image_outlined, color: Colors.white, size: 20),
    );
  }

  // ================= 3. PENGGUNA =================

  Widget _buildUserManagement() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];

        final filtered = docs.where((doc) {
          final data = doc.data();
          final status = (data['status'] ?? 'active').toString();
          final name = (data['displayName'] ?? '').toString().toLowerCase();
          final uname = (data['username'] ?? '').toString().toLowerCase();

          final matchesSearch =
              userSearchQuery.isEmpty ||
              name.contains(userSearchQuery) ||
              uname.contains(userSearchQuery);

          final matchesFilter = switch (userFilter) {
            1 => status == 'active',
            2 =>
              status == 'needs_attention' ||
                  status == 'sanctioned' ||
                  status == 'suspended',
            3 => status == 'deactivated' || status == 'banned',
            _ => true,
          };

          return matchesSearch && matchesFilter;
        }).toList();

        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: userSearchController,
                onChanged: (value) {
                  _userSearchDebounce?.cancel();
                  _userSearchDebounce = Timer(
                    const Duration(milliseconds: 250),
                    () {
                      if (!mounted) return;
                      setState(
                        () => userSearchQuery = value.toLowerCase().trim(),
                      );
                    },
                  );
                },
                decoration: InputDecoration(
                  hintText: 'Cari nama atau username...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: borderSoft),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: borderSoft),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filterChip('Semua (${docs.length})', userFilter == 0, () {
                    setState(() => userFilter = 0);
                  }),
                  _filterChip('Aktif', userFilter == 1, () {
                    setState(() => userFilter = 1);
                  }),
                  _filterChip('Dibatasi / Suspend', userFilter == 2, () {
                    setState(() => userFilter = 2);
                  }),
                  _filterChip('Nonaktif', userFilter == 3, () {
                    setState(() => userFilter = 3);
                  }),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? _emptyBox('Pengguna tidak ditemukan.')
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final doc = filtered[index];
                          final user = {...doc.data(), '_docId': doc.id};
                          final name =
                              (user['displayName'] ?? 'Tanpa Nama').toString();
                          final uname = (user['username'] ?? '').toString();
                          final status =
                              (user['status'] ?? 'active').toString();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: borderSoft),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: lightPurple,
                                child: Text(
                                  name.isNotEmpty
                                      ? name[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                    color: primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: textDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _statusBadge(status),
                                ],
                              ),
                              subtitle: Text(
                                '@$uname • ${user['email'] ?? ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: textMuted,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: textMuted,
                              ),
                              onTap: () => _showManageUserDialog(user),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= 4. LAPORAN =================

  Widget _buildReportManagement() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('reports').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snapshot.data?.docs ?? [];
        final pendingCount = reports
            .where((r) => (r.data()['status'] ?? 'pending') != 'completed')
            .length;
        final doneCount = reports.length - pendingCount;

        final filtered = reports.where((r) {
          final st = (r.data()['status'] ?? 'pending').toString();
          if (reportFilter == 0) return st != 'completed';
          if (reportFilter == 1) return st == 'completed';
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  _filterChip('Menunggu ($pendingCount)', reportFilter == 0, () {
                    setState(() => reportFilter = 0);
                  }),
                  _filterChip('Selesai ($doneCount)', reportFilter == 1, () {
                    setState(() => reportFilter = 1);
                  }),
                  _filterChip('Semua (${reports.length})', reportFilter == 2, () {
                    setState(() => reportFilter = 2);
                  }),
                ],
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                _emptyBox('Tidak ada laporan pada filter ini.')
              else
                ...filtered.map((report) {
                  final data = report.data();
                  final isComment = data['type'] == 'comment';
                  final status = (data['status'] ?? 'pending').toString();
                  final isDone = status == 'completed';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderSoft),
                    ),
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
                                color: isComment
                                    ? const Color(0xFFFFF3E0)
                                    : lightPurple,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isComment ? 'KOMENTAR' : 'POSTINGAN',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isComment
                                      ? const Color(0xFFE67E22)
                                      : primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                (data['reason'] ?? 'Laporan').toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  color: textDark,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: (isDone ? Colors.green : Colors.orange)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                isDone ? 'Selesai' : 'Menunggu',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isDone ? Colors.green : Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Target: ${data['artworkTitle'] ?? '-'}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textDark,
                          ),
                        ),
                        if ((data['description'] ?? '').toString().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              data['description'].toString(),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: textMuted,
                              ),
                            ),
                          ),
                        if (!isDone) ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: () =>
                                  _showReportActionDialog(report.id, data),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Tindak Lanjut'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  // ================= DIALOGS & ACTIONS =================

  Future<void> _showManageUserDialog(Map<String, dynamic> user) async {
    final targetUid = user['_docId'].toString();
    final currentStatus = (user['status'] ?? 'active').toString();

    final selectedStatus = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          user['displayName']?.toString() ?? 'Kelola Pengguna',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '@${user['username'] ?? '-'} • Status: ${_statusLabel(currentStatus)}',
              style: const TextStyle(fontSize: 12.5, color: textMuted),
            ),
            const Divider(height: 22),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text('Aktifkan Akun'),
              onTap: () => Navigator.pop(ctx, 'active'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.block_rounded, color: Colors.orange),
              title: const Text('Batasi Posting Sementara'),
              onTap: () => Navigator.pop(ctx, 'needs_attention'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline, color: Colors.purple),
              title: const Text('Suspensi Sementara'),
              onTap: () => Navigator.pop(ctx, 'suspended'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_off_rounded, color: Colors.red),
              title: const Text(
                'Nonaktifkan Akun',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () => Navigator.pop(ctx, 'deactivated'),
            ),
          ],
        ),
      ),
    );

    if (selectedStatus == null || !mounted) return;

    String reason = '';
    int durationDays = 3;
    final needsDuration =
        selectedStatus == 'needs_attention' || selectedStatus == 'suspended';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(_statusLabel(selectedStatus)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (v) => reason = v,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: selectedStatus == 'active'
                      ? 'Catatan (opsional)'
                      : 'Alasan tindakan *',
                  border: const OutlineInputBorder(),
                ),
              ),
              if (needsDuration) ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: durationDays,
                  decoration: const InputDecoration(
                    labelText: 'Durasi',
                    border: OutlineInputBorder(),
                  ),
                  items: const [1, 3, 7, 14, 30]
                      .map((d) => DropdownMenuItem(value: d, child: Text('$d hari')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => durationDays = v);
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: selectedStatus == 'deactivated'
                  ? ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    )
                  : null,
              onPressed: () {
                if (selectedStatus != 'active' && reason.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Alasan wajib diisi!')),
                  );
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    final userRef = FirebaseFirestore.instance.collection('users').doc(targetUid);
    final trimmedReason = reason.trim();

    if (selectedStatus == 'active') {
      await userRef.set({
        'status': 'active',
        'moderationReason': FieldValue.delete(),
        'moderationDuration': FieldValue.delete(),
        'moderationEndDate': FieldValue.delete(),
      }, SetOptions(merge: true));
      await store.sendModerationNotification(
        userId: targetUid,
        artworkId: '',
        message: 'Akun kamu telah diaktifkan kembali oleh Admin CreArt.',
      );
    } else if (selectedStatus == 'deactivated') {
      await store.deactivateUserAccount(
        targetUid: targetUid,
        reason: trimmedReason,
      );
    } else {
      await store.restrictUserPosting(
        targetUid: targetUid,
        reason: trimmedReason,
        durationDays: durationDays,
        status: selectedStatus,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Status diubah ke ${_statusLabel(selectedStatus)} & notifikasi dikirim.',
        ),
      ),
    );
  }

  Future<void> _showReportActionDialog(
    String reportId,
    Map<String, dynamic> reportData,
  ) async {
    final isComment = reportData['type'] == 'comment';

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tindak Lanjut Laporan'),
        content: Text(
          isComment
              ? 'Pilih tindakan untuk komentar yang dilaporkan ini.'
              : 'Pilih tindakan untuk postingan yang dilaporkan ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'dismiss'),
            child: const Text('Abaikan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'warning'),
            child: const Text('Beri Peringatan'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, 'delete'),
            child: Text(isComment ? 'Hapus Komentar' : 'Hapus Postingan'),
          ),
        ],
      ),
    );

    if (action == null) return;

    final firestore = FirebaseFirestore.instance;
    final artworkId = (reportData['artworkId'] ?? '').toString();
    final commentId = (reportData['commentId'] ?? '').toString();
    final artworkTitle = (reportData['artworkTitle'] ?? 'Konten').toString();
    final reason = (reportData['reason'] ?? 'Pelanggaran pedoman').toString();
    final targetUid = (reportData['reportedUserId'] ?? '').toString();

    if (action == 'delete') {
      if (isComment && commentId.isNotEmpty) {
        await firestore.collection('comments').doc(commentId).delete();
      } else if (artworkId.isNotEmpty) {
        await firestore.collection('artworks').doc(artworkId).update({
          'status': 'terhapus',
          'deletedAt': FieldValue.serverTimestamp(),
          'deletedBy': 'Admin CreArt',
        });
      }
    }

    await firestore.collection('reports').doc(reportId).update({
      'status': 'completed',
      'moderationAction': action,
      'processedAt': FieldValue.serverTimestamp(),
    });

    if ((action == 'warning' || action == 'delete') && targetUid.isNotEmpty) {
      final msg = action == 'warning'
          ? 'Peringatan dari Admin terkait $artworkTitle. Alasan: $reason.'
          : isComment
              ? 'Komentar kamu pada $artworkTitle dihapus oleh Admin. Alasan: $reason.'
              : 'Postingan "$artworkTitle" dihapus oleh Admin. Alasan: $reason.';

      await store.sendModerationNotification(
        userId: targetUid,
        artworkId: artworkId,
        message: msg,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan berhasil ditindaklanjuti.')),
    );
  }

  Future<void> _showModerationNoteDialog(
    Artwork artwork, {
    required bool deleting,
  }) async {
    final noteController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(deleting ? 'Hapus Postingan?' : 'Beri Peringatan'),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: deleting ? 'Alasan penghapusan (opsional)' : 'Pesan peringatan',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: deleting
                ? ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(deleting ? 'Hapus' : 'Kirim'),
          ),
        ],
      ),
    );

    final note = noteController.text.trim();
    noteController.dispose();
    if (confirmed != true) return;

    if (deleting) {
      await store.deleteArtwork(
        artwork.id,
        moderationMessage: note.isNotEmpty
            ? 'Postingan "${artwork.title}" dihapus oleh Admin. Alasan: $note'
            : 'Postingan "${artwork.title}" dihapus oleh Admin karena tidak sesuai pedoman komunitas.',
      );
    } else if (note.isNotEmpty) {
      final targetUid = artwork.ownerUid.isNotEmpty
          ? artwork.ownerUid
          : (artwork.creatorUid ?? '');
      if (targetUid.isNotEmpty) {
        await store.sendModerationNotification(
          userId: targetUid,
          artworkId: artwork.id,
          message: 'Peringatan pada "${artwork.title}": $note',
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleting
              ? 'Postingan dihapus & peringatan dikirim.'
              : 'Peringatan berhasil dikirim.',
        ),
      ),
    );
  }

  Future<void> _restoreArtwork(Artwork artwork) async {
    await FirebaseFirestore.instance
        .collection('artworks')
        .doc(artwork.id)
        .update({'status': 'aktif'});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Postingan dipulihkan.')),
    );
  }

  Future<void> _permanentlyDeleteArtwork(Artwork artwork) async {
    await FirebaseFirestore.instance
        .collection('artworks')
        .doc(artwork.id)
        .delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Postingan dihapus permanen.')),
    );
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar dari Admin?'),
        content: const Text('Kamu akan kembali ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
    }
  }

  // ================= HELPERS =================

  Widget _buildModerationHistory() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('type', whereIn: ['moderation', 'moderation_note', 'post_removed'])
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = (snapshot.data?.docs ?? []).toList()
          ..sort((a, b) {
            final ta = a.data()['createdAt'] as Timestamp?;
            final tb = b.data()['createdAt'] as Timestamp?;
            return (tb?.millisecondsSinceEpoch ?? 0).compareTo(
              ta?.millisecondsSinceEpoch ?? 0,
            );
          });

        if (docs.isEmpty) return _emptyBox('Belum ada riwayat moderasi.');

        return Column(
          children: docs.map((doc) {
            final data = doc.data();
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderSoft),
              ),
              child: Text(
                (data['message'] ?? '-').toString(),
                style: const TextStyle(fontSize: 13, color: textDark),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _compactStatCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderSoft),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: lightPurple,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? primary : borderSoft),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? primary : textDark,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _statusBadge(String status) {
    final color = switch (status) {
      'needs_attention' || 'sanctioned' => Colors.orange,
      'suspended' => Colors.purple,
      'deactivated' || 'banned' => Colors.red,
      _ => Colors.green,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    return switch (status) {
      'needs_attention' => 'Batasi Post',
      'sanctioned' => 'Disanksi',
      'suspended' => 'Suspensi',
      'deactivated' || 'banned' => 'Nonaktif',
      _ => 'Aktif',
    };
  }

  Widget _emptyBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderSoft),
      ),
      child: Center(
        child: Text(text, style: const TextStyle(color: textMuted)),
      ),
    );
  }
}