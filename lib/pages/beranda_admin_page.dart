import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../creart_store.dart';
import 'package:firebase_auth/firebase_auth.dart';
class BerandaAdminPage extends StatefulWidget {
  const BerandaAdminPage({super.key});

  @override
  State<BerandaAdminPage> createState() => _BerandaAdminPageState();
}

class _BerandaAdminPageState extends State<BerandaAdminPage> {
  final CreArtStore store = CreArtStore.instance;

  int selectedMenu = 0;
  int reportFilter = 0; // 0 Semua, 1 Menunggu, 2 Diproses, 3 Selesai
  int postFilter = 0; // 0 Semua, 1 Aktif, 2 Sampah
int managePostTab = 0; // 0 Postingan, 1 Riwayat Moderasi
String postSearchQuery = '';

String userSearchQuery = '';
Timer? _userSearchDebounce;
int userFilter = 0; // 0 Semua, 1 Aktif, 2 Perlu Perhatian, 3 Disanksi

final TextEditingController userSearchController = TextEditingController();
final TextEditingController postSearchController = TextEditingController();
  static const Color primary = Color(0xFF8B5CC7);
  static const Color lightPurple = Color(0xFFF1E8FF);
  static const Color background = Color(0xFFFAF8FD);
  static const Color textDark = Color(0xFF29233F);

  final List<String> menuTitles = [
    'Dashboard',
    'Manajemen Postingan',
    'Manajemen Pengguna',
    'Manajemen Laporan',
    'Pengaturan',
  ];

  final List<IconData> menuIcons = [
    Icons.dashboard_outlined,
    Icons.image_outlined,
    Icons.people_outline,
    Icons.report_gmailerrorred_outlined,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            if (isDesktop) {
              return _buildDesktopLayout();
            }

            return _buildMobileLayout();
          },
        );
      },
    );
  }
@override
void dispose() {
  _userSearchDebounce?.cancel();
  userSearchController.dispose();
  postSearchController.dispose();
  super.dispose();
}
  // ================= DESKTOP LAYOUT =================

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: background,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildDesktopHeader(),
                Expanded(
                  child: _buildPageContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 28),

          // Logo
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.palette_outlined,
                color: primary,
                size: 35,
              ),
              const SizedBox(width: 8),
              const Text(
                'CreArt',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'ADMIN',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(height: 35),

          ...List.generate(menuTitles.length, (index) {
            return _buildMenuItem(index);
          }),

          const Spacer(),

          _buildAdminProfile(),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildLogoutButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index) {
    final isSelected = selectedMenu == index;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 4,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          setState(() {
            selectedMenu = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: isSelected ? lightPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                menuIcons[index],
                color: isSelected ? primary : textDark,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  menuTitles[index],
                  style: TextStyle(
                    color: isSelected ? primary : textDark,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminProfile() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: lightPurple,
            child: const Text(
              'A',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin CreArt',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Administrator',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopHeader() {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFEDE8F4)),
        ),
      ),
      child: Row(
        children: [
          Text(
            menuTitles[selectedMenu],
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            backgroundColor: lightPurple,
            child: Text(
              'A',
              style: TextStyle(color: primary),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Admin CreArt',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ================= MOBILE LAYOUT =================

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
        title: const Text(
          'CreArt Admin',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),

      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),

              const Icon(
                Icons.palette_outlined,
                color: primary,
                size: 45,
              ),

              const SizedBox(height: 8),

              const Text(
                'CreArt',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'ADMIN PANEL',
                style: TextStyle(
                  color: primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              _buildAdminProfile(),

              const SizedBox(height: 25),

              ...List.generate(menuTitles.length, (index) {
                return _buildMenuItem(index);
              }),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.all(18),
                child: _buildLogoutButton(),
              ),
            ],
          ),
        ),
      ),

      body: _buildPageContent(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedMenu,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primary,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        onTap: (index) {
          setState(() {
            selectedMenu = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.image_outlined),
            label: 'Postingan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'Pengguna',
          ),
          BottomNavigationBarItem(
  icon: Icon(Icons.report_gmailerrorred_outlined),
  label: 'Laporan',
),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }

  // ================= PAGE CONTENT =================

  Widget _buildPageContent() {
    switch (selectedMenu) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildPostManagement();
      case 2:
        return _buildUserManagement();
      case 3:
  return _buildReportManagement();
      case 4:
        return _buildSettings();
      default:
        return _buildDashboard();
    }
  }

  // ================= DASHBOARD =================

  Widget _buildDashboard() {
    final activePosts = store.activeArtworks;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFF1E8FF),
                  Color(0xFFE5D6FA),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, Admin CreArt! 👋',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Pantau dan kelola aktivitas komunitas kreatif CreArt.',
                  style: TextStyle(color: textDark),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Statistik
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount =
                  constraints.maxWidth > 650 ? 4 : 2;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisExtent: 145,
                children: [
                  _buildStatCard(
                    store.totalActiveArtworks.toString(),
                    'Postingan Aktif',
                    Icons.image_outlined,
                    const Color(0xFF8B5CC7),
                  ),
                  _buildStatCard(
                    store.totalDeletedArtworks.toString(),
                    'Post Terhapus',
                    Icons.delete_outline,
                    Colors.redAccent,
                  ),
                  _buildStatCard(
                    activePosts.length.toString(),
                    'Konten Tersedia',
                    Icons.collections_outlined,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    '—',
                    'Total Pengguna',
                    Icons.people_outline,
                    Colors.orange,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          _buildSectionHeader(
            'Postingan Terbaru',
            '${activePosts.length} postingan',
          ),

          const SizedBox(height: 12),

          if (activePosts.isEmpty)
            _buildEmptyState()
          else
            ...activePosts.take(5).map(
              (artwork) => _buildAdminPostItem(
                context,
                artwork,
                store,
              ),
            ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  selectedMenu = 1;
                });
              },
              child: const Text('Lihat Semua Postingan'),
            ),
          ),
        ],
      ),
    );
  }

  // ================= POST MANAGEMENT =================

  Widget _buildPostManagement() {
    final allPosts = store.artworks;
    final activePosts = store.activeArtworks;
    final deletedPosts = store.deletedArtworks;
    final filteredPosts = postFilter == 1
    ? activePosts
    : postFilter == 2
        ? deletedPosts
        : allPosts;

final shownPosts = filteredPosts.where((artwork) {
  final title = artwork.title.toLowerCase();
  final creator = artwork.creator.toLowerCase();

  return title.contains(postSearchQuery) ||
      creator.contains(postSearchQuery);
}).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
      children: [
  const Text('Kelola seluruh postingan yang dibagikan di CreArt.',
      style: TextStyle(color: Colors.grey)),
  const SizedBox(height: 20),

  // TAB UTAMA
  Wrap(
    spacing: 8,
    children: [
      ChoiceChip(
        label: const Text('Postingan'),
        selected: managePostTab == 0,
        onSelected: (selected) {
          setState(() => managePostTab = 0);
        },
      ),
      ChoiceChip(
        label: const Text('Riwayat Moderasi'),
        selected: managePostTab == 1,
        onSelected: (selected) {
          setState(() => managePostTab = 1);
        },
      ),
    ],
  ),

  const SizedBox(height: 20),

  // TAB POSTINGAN
  if (managePostTab == 0) ...[
    Wrap(spacing: 10, runSpacing: 10, children: [
      _buildStatCard(activePosts.length.toString(), 'Postingan Aktif',
          Icons.image_outlined, primary),
      _buildStatCard(deletedPosts.length.toString(), 'Sampah',
          Icons.delete_outline, Colors.redAccent),
    ]),
    const SizedBox(height: 24),
    Wrap(spacing: 8, children: [
      _postFilterChip('Semua', 0, allPosts.length),
      _postFilterChip('Aktif', 1, activePosts.length),
      _postFilterChip('Sampah', 2, deletedPosts.length),
    ]),
    const SizedBox(height: 16),


const SizedBox(height: 16),
// SEARCH POSTINGAN
TextField(
  controller: postSearchController,
  onChanged: (value) {
    setState(() {
      postSearchQuery = value.toLowerCase().trim();
    });
  },
  decoration: InputDecoration(
    hintText: 'Cari judul atau kreator postingan...',
    prefixIcon: const Icon(Icons.search),
    suffixIcon: postSearchQuery.isNotEmpty
        ? IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              postSearchController.clear();
              setState(() {
                postSearchQuery = '';
              });
            },
          )
        : null,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
),

const SizedBox(height: 18),
    const SizedBox(height: 18),
    _buildSectionHeader(
      postFilter == 2 ? 'Postingan di Sampah' : 'Daftar Postingan',
      '${shownPosts.length} konten',
    ),
    const SizedBox(height: 12),
    if (shownPosts.isEmpty)
      _buildEmptyState()
    else
      ...shownPosts.map(
          (artwork) => _buildAdminPostItem(context, artwork, store)),
  ],

  // TAB RIWAYAT MODERASI
// TAB RIWAYAT MODERASI
if (managePostTab == 1) ...[
  const Text(
    'Riwayat catatan moderasi yang telah dikirim kepada pengguna.',
    style: TextStyle(color: Colors.grey),
  ),
  const SizedBox(height: 12),
  _buildModerationHistory(),
],
],
    ), // Penutup Column
  ); // Penutup SingleChildScrollView
}

  Widget _postFilterChip(String label, int filter, int count) {
    final selected = postFilter == filter;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: selected,
      selectedColor: lightPurple,
      labelStyle: TextStyle(color: selected ? primary : textDark, fontWeight: selected ? FontWeight.bold : FontWeight.normal),
      onSelected: (_) => setState(() => postFilter = filter),
    );
  }


  // ================= USER MANAGEMENT =================

  Widget _buildUserManagement() {
  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('users').snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (snapshot.hasError) {
        return Center(
          child: Text('Gagal memuat pengguna: ${snapshot.error}'),
        );
      }

      final users = snapshot.data?.docs ?? [];
final totalUsers = users.length;

final activeUsers = users.where((doc) {
  final status = doc.data()['status'] ?? 'active';
  return status == 'active';
}).length;

final attentionUsers = users.where((doc) {
  final status = doc.data()['status'] ?? 'active';
  return status == 'needs_attention';
}).length;

final sanctionedUsers = users.where((doc) {
  final status = doc.data()['status'] ?? 'active';
  return status == 'sanctioned';
}).length;
final suspendedUsers = users.where((doc) {
  final status = doc.data()['status'] ?? 'active';
  return status == 'suspended';
}).length;
final filteredUsers = users.where((doc) {
  final user = doc.data();
  final status = user['status'] ?? 'active';

  final name = (user['displayName'] ?? '').toString().toLowerCase();
  final username = (user['username'] ?? '').toString().toLowerCase();

  final matchesSearch = name.contains(userSearchQuery) ||
      username.contains(userSearchQuery);

  final matchesFilter = userFilter == 0 ||
    (userFilter == 1 && status == 'active') ||
    (userFilter == 2 && status == 'needs_attention') ||
    (userFilter == 3 && status == 'sanctioned') ||
    (userFilter == 4 && status == 'suspended');

  return matchesSearch && matchesFilter;
}).toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manajemen Pengguna',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
         const SizedBox(height: 16),

GridView.count(
  crossAxisCount: 2,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  childAspectRatio: MediaQuery.of(context).size.width > 900
    ? 7.8
    : 4.5,
  children: [
    _buildUserStatCard(
      'Total Pengguna',
      totalUsers.toString(),
      Icons.people_outline,
      const Color(0xFFE9E2FF),
    ),
    _buildUserStatCard(
      'Aktif',
      activeUsers.toString(),
      Icons.person_outline,
      const Color(0xFFDDF5E7),
    ),
    _buildUserStatCard(
      'Perlu Perhatian',
      attentionUsers.toString(),
      Icons.warning_amber_rounded,
      const Color(0xFFFFF0D7),
    ),
    _buildUserStatCard(
      'Disanksi',
      sanctionedUsers.toString(),
      Icons.gavel_outlined,
      const Color(0xFFF8DFE3),
    ),
    _buildUserStatCard(
  'Suspensi',
  suspendedUsers.toString(),
  Icons.lock_outline,
  const Color(0xFFE8DFF8),
),
  ],
),

const SizedBox(height: 20),

  TextField(
  controller: userSearchController,
  onChanged: (value) {
  _userSearchDebounce?.cancel();

  _userSearchDebounce = Timer(
    const Duration(milliseconds: 300),
    () {
      if (!mounted) return;

      setState(() {
        userSearchQuery = value.toLowerCase().trim();
      });
    },
  );
},
  decoration: InputDecoration(
    hintText: 'Cari nama atau username pengguna...',
    prefixIcon: const Icon(Icons.search),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
),
const SizedBox(height: 16),

Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    _buildUserFilterChip('Semua', 0),
    _buildUserFilterChip('Aktif', 1),
    _buildUserFilterChip('Perlu Perhatian', 2),
    _buildUserFilterChip('Disanksi', 3),
    _buildUserFilterChip('Suspensi', 4),
  ],
),

          const SizedBox(height: 16),

          Expanded(
            child: ListView.builder(
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {
                final user = {
  ...filteredUsers[index].data(),
  '_docId': filteredUsers[index].id,
};

                final name = user['displayName'] ?? 'Tanpa Nama';
                final username = user['username'] ?? '';
                final email = user['email'] ?? '';

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text(name.toString()),
                    subtitle: Text('@$username\n$email'),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      _showUserDetail(user);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      );
    },
  );
}
Widget _buildUserStatCard(
  String title,
  String value,
  IconData icon,
  Color backgroundColor,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(icon, size: 28),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
Widget _buildUserFilterChip(String label, int index) {
  final isSelected = userFilter == index;

  return ChoiceChip(
    label: Text(label),
    selected: isSelected,
    onSelected: (selected) {
      setState(() {
        userFilter = index;
      });
    },
    selectedColor: lightPurple,
    labelStyle: TextStyle(
      color: isSelected ? primary : textDark,
      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
    ),
  );
}
Widget _reportFilterChip(String label, int index) {
  final isSelected = reportFilter == index;

  return ChoiceChip(
    label: Text(label),
    selected: isSelected,
    onSelected: (selected) {
      setState(() {
        reportFilter = index;
      });
    },
    selectedColor: lightPurple,
    labelStyle: TextStyle(
      color: isSelected ? primary : textDark,
      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
    ),
  );
}
void _showUserDetail(Map<String, dynamic> user) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Detail Pengguna'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${user['displayName'] ?? '-'}'),
            const SizedBox(height: 8),
            Text('Username: @${user['username'] ?? '-'}'),
            const SizedBox(height: 8),
            Text('Email: ${user['email'] ?? '-'}'),
            const SizedBox(height: 8),
            Text('Role: ${user['role'] ?? 'user'}'),
            const SizedBox(height: 8),
Text('Status: ${user['status'] ?? 'active'}'),
const SizedBox(height: 12),
if (user['moderationReason'] != null &&
    user['moderationReason'].toString().isNotEmpty) ...[
  const Divider(),
  const Text(
    'Informasi Moderasi',
    style: TextStyle(
      fontWeight: FontWeight.bold,
    ),
  ),
  const SizedBox(height: 8),
  Text('Alasan: ${user['moderationReason']}'),
  const SizedBox(height: 8),
  Text('Durasi: ${user['moderationDuration'] ?? '-'} hari'),
  const SizedBox(height: 8),
  Text(
    'Tanggal tindakan: ${user['moderatedAt'] != null
        ? (user['moderatedAt'] as Timestamp).toDate().toString().substring(0, 16)
        : '-'}',
  ),
  const SizedBox(height: 8),
  Text(
    'Berakhir: ${user['moderationEndDate'] != null
        ? (user['moderationEndDate'] as Timestamp).toDate().toString().substring(0, 16)
        : '-'}',
  ),
],
          ],
        ),
        actions: [
  TextButton(
    onPressed: () {
      Navigator.pop(context);
    },
    child: const Text('Tutup'),
  ),
  ElevatedButton(
  onPressed: () async {
    final selectedStatus = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Kelola Status Akun'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: const Text('Aktif'),
                onTap: () => Navigator.pop(context, 'active'),
              ),
              ListTile(
                leading: const Icon(Icons.warning, color: Colors.orange),
                title: const Text('Perlu Perhatian'),
                onTap: () => Navigator.pop(context, 'needs_attention'),
              ),
              ListTile(
                leading: const Icon(Icons.block, color: Colors.red),
                title: const Text('Disanksi'),
                onTap: () => Navigator.pop(context, 'sanctioned'),
              ),
              ListTile(
                leading: const Icon(Icons.lock, color: Colors.red),
                title: const Text('Suspensi'),
                onTap: () => Navigator.pop(context, 'suspended'),
              ),
            ],
          ),
        );
      },
    );

    if (selectedStatus != null) {
  String reason = '';
  int selectedDuration = 7;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Alasan Moderasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
  Text(
    'Status yang dipilih: $selectedStatus',
  ),
  const SizedBox(height: 12),
  TextField(
    onChanged: (value) {
      reason = value;
    },
    maxLines: 3,
    decoration: const InputDecoration(
      labelText: 'Alasan tindakan',
      hintText: 'Tuliskan alasan perubahan status...',
      border: OutlineInputBorder(),
    ),
  ),
  if (selectedStatus != 'active') ...[
  const SizedBox(height: 16),
  DropdownButtonFormField<int>(
    value: selectedDuration,
    decoration: const InputDecoration(
      labelText: 'Durasi tindakan',
      border: OutlineInputBorder(),
    ),
    items: [1, 3, 7, 14, 30].map((hari) {
      return DropdownMenuItem<int>(
        value: hari,
        child: Text('$hari hari'),
      );
    }).toList(),
    onChanged: (value) {
      if (value != null) {
        selectedDuration = value;
      }
    },
  ),
],
],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reason.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alasan wajib diisi!'),
                  ),
                );
                return;
              }

              Navigator.pop(context, true);
            },
            child: const Text('Konfirmasi'),
          ),
        ],
      );
    },
  );

if (confirmed == true) {
  final endDate = DateTime.now().add(
  Duration(days: selectedDuration),
);
  await FirebaseFirestore.instance
      .collection('users')
      .doc(user['_docId'])
      .update({
    'status': selectedStatus,
    'moderationReason': reason,
    'moderationDuration': selectedDuration,
    'moderatedAt': Timestamp.now(),
    'moderationEndDate': Timestamp.fromDate(endDate),
  });

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Status berhasil diubah menjadi: $selectedStatus'),
    ),
  );
}
}
  },
  child: const Text('Kelola Status'),
),
],
      );
    },
  );
}

  // ================= STATISTICS =================
// ================= REPORT MANAGEMENT =================
Future<void> _showReportActionDialog(
  String reportId,
  Map<String, dynamic> reportData,
) async {
  final action = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Tindak Lanjut Laporan'),
        content: const Text(
          'Pilih tindakan yang akan dilakukan terhadap laporan ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'dismiss'),
            child: const Text('Tidak Terbukti'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'warning'),
            child: const Text('Berikan Peringatan'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, 'delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus Postingan'),
          ),
        ],
      );
    },
  );

  if (action == null) return;

  try {
    final firestore = FirebaseFirestore.instance;

    final artworkId = reportData['artworkId']?.toString() ?? '';
    final artworkTitle = reportData['artworkTitle']?.toString() ?? 'Postingan';
    final reason = reportData['reason']?.toString() ?? 'Tidak disebutkan';
    final description = reportData['description']?.toString() ?? '';

    String? userId = reportData['reportedUserId']?.toString();

    // Ambil UID pemilik dari data postingan jika belum tersedia
    if (artworkId.isNotEmpty) {
      final artworkDoc = await firestore
          .collection('artworks')
          .doc(artworkId)
          .get();

      if (artworkDoc.exists) {
        final artworkData = artworkDoc.data();

        if (userId == null || userId.isEmpty) {
          userId = artworkData?['ownerUid']?.toString();
        }

        if (action == 'delete') {
          await artworkDoc.reference.update({
            'status': 'terhapus',
            'deletedAt': FieldValue.serverTimestamp(),
            'deletedBy': 'Admin CreArt',
            'moderationNote': description.isNotEmpty
                ? description
                : 'Postingan dihapus berdasarkan laporan pengguna.',
            'moderatedAt': FieldValue.serverTimestamp(),
            'moderatedBy': 'Admin CreArt',
          });
        }
      }
    }

    String actionLabel;
    String? notificationMessage;
    String? notificationType;

    switch (action) {
      case 'dismiss':
        actionLabel = 'not_proven';
        break;

      case 'warning':
        actionLabel = 'warning';
        notificationType = 'moderation_note';
        notificationMessage =
            'Peringatan resmi dari Admin CreArt terkait postingan '
            '"$artworkTitle". Alasan laporan: $reason.'
            '${description.isNotEmpty ? ' Detail: $description' : ''} '
            'Mohon perhatikan ketentuan komunitas CreArt.';
        break;

      case 'delete':
        actionLabel = 'delete_post';
        notificationType = 'post_removed';
        notificationMessage =
            'Postingan "$artworkTitle" telah dihapus oleh Admin CreArt. '
            'Alasan: $reason.'
            '${description.isNotEmpty ? ' Detail: $description' : ''}';
        break;

      default:
        return;
    }

    // Simpan keputusan admin pada laporan
    await firestore.collection('reports').doc(reportId).update({
      'status': 'completed',
      'moderationAction': actionLabel,
      'processedAt': FieldValue.serverTimestamp(),
    });

    // Kirim notifikasi kepada pemilik postingan
    if ((action == 'warning' || action == 'delete') &&
        userId != null &&
        userId.isNotEmpty &&
        notificationMessage != null) {
      await firestore.collection('notifications').add({
        'userId': userId,
        'artworkId': artworkId,
        'artworkTitle': artworkTitle,
        'message': notificationMessage,
        'type': notificationType,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          action == 'dismiss'
              ? 'Laporan dinyatakan tidak terbukti.'
              : action == 'warning'
                  ? 'Peringatan berhasil dikirim.'
                  : 'Postingan dihapus dan notifikasi dikirim.',
        ),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Gagal memproses laporan.'),
      ),
    );
  }
}
Widget _buildReportManagement() {
  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('reports').snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(
          child: Text('Gagal memuat laporan'),
        );
      }

      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      final reports = snapshot.data?.docs ?? [];

      final pendingCount = reports.where(
        (r) => (r.data()['status'] ?? 'pending') == 'pending',
      ).length;

      final processingCount = reports.where(
        (r) => r.data()['status'] == 'processing',
      ).length;

      final completedCount = reports.where(
        (r) => r.data()['status'] == 'completed',
      ).length;

      final filteredReports = reports.where((report) {
        final status = report.data()['status'] ?? 'pending';

        if (reportFilter == 1) return status == 'pending';
        if (reportFilter == 2) return status == 'processing';
        if (reportFilter == 3) return status == 'completed';

        return true;
      }).toList();

      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kelola laporan yang dikirim oleh pengguna CreArt.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            GridView.count(
              crossAxisCount:
                  MediaQuery.of(context).size.width > 900 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: [
                _buildStatCard(
                  reports.length.toString(),
                  'Total Laporan',
                  Icons.report_outlined,
                  primary,
                ),
                _buildStatCard(
                  pendingCount.toString(),
                  'Menunggu',
                  Icons.pending_actions,
                  Colors.orange,
                ),
                _buildStatCard(
                  processingCount.toString(),
                  'Diproses',
                  Icons.manage_search,
                  Colors.blue,
                ),
                _buildStatCard(
                  completedCount.toString(),
                  'Selesai',
                  Icons.check_circle_outline,
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Daftar Laporan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _reportFilterChip('Semua', 0),
                _reportFilterChip('Menunggu', 1),
                _reportFilterChip('Diproses', 2),
                _reportFilterChip('Selesai', 3),
              ],
            ),

            const SizedBox(height: 16),

            if (filteredReports.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFEDE8F4),
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 50,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada laporan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Laporan pengguna akan muncul di halaman ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

            ...filteredReports.map((report) {
              final data = report.data();

              final reason = data['reason'] ?? 'Tidak diketahui';
              final description = data['description'] ?? '';
              final artworkTitle = data['artworkTitle'] ?? 'Postingan';
              final reporterId = data['reporterId'] ?? '-';
              final reportedUserId =
                  data['reportedUserId']?.toString().isNotEmpty == true
                      ? data['reportedUserId']
                      : 'Tidak tersedia';
              final status = data['status'] ?? 'pending';

              final createdAt = data['createdAt'];
              String dateText = '-';

              if (createdAt is Timestamp) {
                dateText = createdAt.toDate().toString().split('.')[0];
              }

              String statusLabel;
              Color statusColor;

              switch (status) {
                case 'pending':
                  statusLabel = 'Menunggu';
                  statusColor = Colors.orange;
                  break;
                case 'processing':
                  statusLabel = 'Diproses';
                  statusColor = Colors.blue;
                  break;
                case 'completed':
                  statusLabel = 'Selesai';
                  statusColor = Colors.green;
                  break;
                default:
                  statusLabel = status.toString();
                  statusColor = Colors.grey;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              reason.toString(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(statusLabel),
                            backgroundColor:
                                statusColor.withOpacity(0.12),
                            labelStyle: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text('Postingan: $artworkTitle'),
                      Text('Pelapor: $reporterId'),
                      Text('Pengguna dilaporkan: $reportedUserId'),
                      Text('Tanggal: $dateText'),

                      if (description.toString().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text('Keterangan: $description'),
                      ],

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (status != 'processing' &&
                              status != 'completed')
                            OutlinedButton(
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('reports')
                                    .doc(report.id)
                                    .update({
                                  'status': 'processing',
                                });
                              },
                              child: const Text('Proses Laporan'),
                            ),

if (status != 'completed')
  ElevatedButton(
    onPressed: () {
      _showReportActionDialog(report.id, data);
    },
    child: const Text('Tindak Lanjut'),
  ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      );
    },
  );
}
  Widget _buildStatistics() {
    return _buildPlaceholderPage(
      Icons.report_outlined,
      'Report CreArt',
      'Visualisasi data aktivitas, pertumbuhan pengguna, dan postingan akan tersedia di sini.',
    );
  }

  // ================= SETTINGS =================

  Widget _buildSettings() {
    return _buildPlaceholderPage(
      Icons.settings_outlined,
      'Pengaturan Admin',
      'Pengaturan akun dan informasi administrator akan tersedia di halaman ini.',
    );
  }

  Widget _buildPlaceholderPage(
    IconData icon,
    String title,
    String description,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: lightPurple,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 45,
                color: primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ================= COMPONENTS =================

  Widget _buildSectionHeader(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
  Widget _buildModerationHistory() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('type', whereIn: ['moderation_note', 'post_removed'])
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                'Belum ada riwayat moderasi.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final histories = snapshot.data!.docs.toList();

        histories.sort((a, b) {
          final dateA = a.data()['createdAt'] as Timestamp?;
          final dateB = b.data()['createdAt'] as Timestamp?;

          return (dateB?.millisecondsSinceEpoch ?? 0)
              .compareTo(dateA?.millisecondsSinceEpoch ?? 0);
        });

        return Column(
          children: histories.map((doc) {
            final data = doc.data();

            final title = data['artworkTitle'] ?? 'Postingan';
            final creator = data['creator'] ?? 'Tidak diketahui';
            final message = data['message'] ?? '';
            final type = data['type'];

            final timestamp = data['createdAt'] as Timestamp?;
            final date = timestamp?.toDate();

            final formattedDate = date == null
                ? '-'
                : '${date.day}/${date.month}/${date.year} '
                    '${date.hour.toString().padLeft(2, '0')}:'
                    '${date.minute.toString().padLeft(2, '0')}';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFEDE8F4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          type == 'post_removed'
                              ? Icons.delete_outline
                              : Icons.note_alt_outlined,
                          color: type == 'post_removed'
                              ? Colors.redAccent
                              : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Kreator: $creator',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F0FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(message),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
  Widget _buildStatCard(
    String number,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDE8F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            number,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 45,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada postingan aktif.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminPostItem(
    BuildContext context,
    Artwork artwork,
    CreArtStore store,
  ) {
    final imageUrl = artwork.imageUrl?.trim() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFEDE8F4)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 52,
            height: 52,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [artwork.color1, artwork.color2],
                        ),
                      ),
                      child: const Icon(Icons.broken_image_outlined, color: Colors.white),
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [artwork.color1, artwork.color2],
                      ),
                    ),
                    child: const Icon(Icons.image_outlined, color: Colors.white),
                  ),
          ),
        ),
        title: Text(
          artwork.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            '${artwork.creator} • ${artwork.category}',
            maxLines: 2,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'detail') {
              _showArtworkDetail(context, artwork);
            } else if (value == 'note') {
              _showModerationNoteDialog(context, artwork);
            } else if (value == 'delete') {
              _confirmDelete(context, artwork, store);
            } else if (value == 'restore') {
              await _restoreArtwork(context, artwork);
            } else if (value == 'permanent') {
              await _permanentlyDeleteArtwork(context, artwork);
            }
          },
          itemBuilder: (context) => artwork.status == 'terhapus'
              ? const [
                  PopupMenuItem(value: 'detail', child: Text('Detail')),
                  PopupMenuItem(value: 'restore', child: Row(children: [Icon(Icons.restore, size: 18), SizedBox(width: 8), Text('Pulihkan')])),
                  PopupMenuItem(value: 'permanent', child: Row(children: [Icon(Icons.delete_forever, color: Colors.red, size: 18), SizedBox(width: 8), Text('Hapus Permanen', style: TextStyle(color: Colors.red))])),
                ]
              : const [
                  PopupMenuItem(value: 'detail', child: Text('Detail')),
                  PopupMenuItem(value: 'note', child: Row(children: [Icon(Icons.note_alt_outlined, size: 18), SizedBox(width: 8), Text('Beri Catatan')])),
                  PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 18), SizedBox(width: 8), Text('Hapus', style: TextStyle(color: Colors.red))])),
                ],
        ),
      ),
    );
  }

  // ================= POST DETAIL =================

  void _showArtworkDetail(
    BuildContext context,
    Artwork artwork,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Detail Postingan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                artwork.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 12),
              Text('Kreator: ${artwork.creator}'),
              Text('Kategori: ${artwork.category}'),
              Text('Apresiasi: ${artwork.likes}'),
              const SizedBox(height: 12),
              const Text(
                'Deskripsi:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(artwork.description),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  // ================= DELETE POST =================

  void _confirmDelete(BuildContext context, Artwork artwork, CreArtStore store) {
    _showModerationNoteDialog(context, artwork, deleting: true);
  }

  Future<void> _showModerationNoteDialog(BuildContext context, Artwork artwork, {bool deleting = false}) async {
    final noteController = TextEditingController();
    bool notifyUser = true;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(deleting ? 'Hapus Postingan' : 'Catatan Moderasi'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(deleting ? 'Postingan akan dipindahkan ke Sampah.' : 'Tambahkan catatan untuk kreator postingan.'),
          const SizedBox(height: 12),
          TextField(controller: noteController, maxLines: 3, decoration: const InputDecoration(labelText: 'Catatan (opsional)', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          CheckboxListTile(contentPadding: EdgeInsets.zero, value: notifyUser, title: const Text('Simpan notifikasi untuk pengguna'), onChanged: (v) => setDialogState(() => notifyUser = v ?? false),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          ElevatedButton(onPressed: () async {
            try {
              final doc = FirebaseFirestore.instance.collection('artworks').doc(artwork.id);
              final note = noteController.text.trim();
              final updates = <String, dynamic>{
                'moderationNote': note,
                'notifyUser': notifyUser,
                'moderatedAt': FieldValue.serverTimestamp(),
                'moderatedBy': 'Admin CreArt',
              };
              if (deleting) {
                updates.addAll({'status': 'terhapus', 'deletedAt': FieldValue.serverTimestamp(), 'deletedBy': 'Admin CreArt'});
              }
              await doc.update(updates);
              // Notification record is stored; recipient delivery requires creator UID on the artwork.
              if (notifyUser && note.isNotEmpty) {
                await FirebaseFirestore.instance.collection('notifications').add({
                  'userId': artwork.ownerUid,
                  'artworkId': artwork.id,
                  'artworkTitle': artwork.title,
                  'creator': artwork.creator,
                  'message': note,
                  'type': deleting ? 'post_removed' : 'moderation_note',
                  'createdAt': FieldValue.serverTimestamp(),
                  'read': false,
                });
              }
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(deleting ? 'Postingan dipindahkan ke Sampah.' : 'Catatan moderasi tersimpan.')));
            } catch (e) {
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan moderasi.')));
            }
          }, child: Text(deleting ? 'Pindahkan ke Sampah' : 'Simpan Catatan')),
        ],
      )),
    );
    noteController.dispose();
  }


  Future<void> _restoreArtwork(BuildContext context, Artwork artwork) async {
    try {
      await FirebaseFirestore.instance.collection('artworks').doc(artwork.id).update({
        'status': 'aktif', 'restoredAt': FieldValue.serverTimestamp(), 'restoredBy': 'Admin CreArt'
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Postingan berhasil dipulihkan.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal memulihkan postingan.')));
    }
  }


  Future<void> _permanentlyDeleteArtwork(
    BuildContext context, Artwork artwork) async {
  final reasonController = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Hapus Permanen?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Postingan "${artwork.title}" akan dihapus permanen dan tidak dapat dipulihkan.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Alasan penghapusan',
              hintText: 'Masukkan alasan Admin menghapus postingan...',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            if (reasonController.text.trim().isEmpty) {
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                const SnackBar(
                  content: Text('Alasan penghapusan wajib diisi.'),
                ),
              );
              return;
            }

            Navigator.pop(dialogContext, true);
          },
          child: const Text('Hapus Permanen'),
        ),
      ],
    ),
  );

  if (confirmed != true) {
    reasonController.dispose();
    return;
  }

  final reason = reasonController.text.trim();
  reasonController.dispose();

  try {
    await FirebaseFirestore.instance
        .collection('artworks')
        .doc(artwork.id)
        .delete();

    // Kirim notifikasi kepada pemilik postingan
    if (artwork.ownerUid.isNotEmpty) {
      await FirebaseFirestore.instance.collection('notifications').add({
        'userId': artwork.ownerUid,
        'artworkId': artwork.id,
        'title': 'Pemberitahuan Moderasi',
        'message': 'Postingan "${artwork.title}" dihapus oleh Admin. Alasan: $reason',
        'type': 'moderation',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Postingan dihapus permanen.')),
    );
  } catch (_) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gagal menghapus postingan permanen.')),
    );
  }
}


 // ================= LOGOUT =================
Widget _buildLogoutButton() {
  return OutlinedButton.icon(
    onPressed: () async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logout Admin'),
          content: const Text('Apakah kamu yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Keluar',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        if (confirm == true) {
  await FirebaseAuth.instance.signOut();
}
      }
    },
    icon: const Icon(Icons.logout, color: Colors.red),
    label: const Text(
      'Logout',
      style: TextStyle(color: Colors.red),
    ),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(double.infinity, 48),
      side: const BorderSide(color: Colors.redAccent),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
      }