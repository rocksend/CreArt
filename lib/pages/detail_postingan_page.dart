import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../creart_store.dart';
import 'buat_postingan_page.dart';
import 'main_navigation.dart';

class DetailPostinganPage extends StatefulWidget {
  final Artwork artwork;

  const DetailPostinganPage({super.key, required this.artwork});

  @override
  State<DetailPostinganPage> createState() => _DetailPostinganPageState();
}

class _DetailPostinganPageState extends State<DetailPostinganPage> {
  final CreArtStore _store = CreArtStore.instance;
  final TextEditingController _commentController = TextEditingController();
  bool _isSendingComment = false;
  bool _isDeletingArtwork = false;
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment(Artwork artwork) async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _isSendingComment) return;

    setState(() => _isSendingComment = true);
    try {
      await _store.addArtworkComment(artwork: artwork, text: text);
      _commentController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengirim komentar: $e')));
    } finally {
      if (mounted) setState(() => _isSendingComment = false);
    }
  }

  Future<void> _editArtwork(Artwork artwork) async {
    final user = FirebaseAuth.instance.currentUser;
    final ownerUid = artwork.ownerUid.isNotEmpty
        ? artwork.ownerUid
        : (artwork.creatorUid ?? '');
    if (user == null || ownerUid != user.uid) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => BuatPostinganPage(artwork: artwork)),
    );
  }

  Future<void> _confirmDeleteArtwork(Artwork artwork) async {
    if (_isDeletingArtwork) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Hapus Postingan?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('Apakah kamu yakin ingin menghapus postingan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF5B4BDB),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeletingArtwork = true);
    try {
      await _store.deleteArtworkByOwner(artwork);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const MainNavigation()),
        (_) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus postingan: $error')),
      );
    } finally {
      if (mounted) setState(() => _isDeletingArtwork = false);
    }
  }

  Future<void> _confirmDeleteComment(
    ArtworkComment comment, {
    required bool byAdmin,
  }) async {
    final reasonController = TextEditingController(
      text: 'Komentar kamu dihapus oleh Admin karena tidak sesuai pedoman komunitas CreArt.',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          byAdmin ? 'Hapus Komentar (Admin)' : 'Hapus Komentar?',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              byAdmin
                  ? 'Komentar dari ${comment.authorName} akan dihapus dan pengguna akan menerima notifikasi peringatan.'
                  : 'Apakah kamu yakin ingin menghapus komentar ini?',
            ),
            if (byAdmin) ...[
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Pesan peringatan untuk pengguna',
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD14338),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    final reason = reasonController.text.trim();
    reasonController.dispose();

    if (confirmed != true || !mounted) return;

    try {
      await _store.deleteComment(
        comment: comment,
        byAdmin: byAdmin,
        moderationReason: reason.isNotEmpty ? reason : 'Komentar kamu dihapus oleh Admin karena melanggar pedoman komunitas.',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            byAdmin
                ? 'Komentar dihapus & peringatan dikirim ke pengguna.'
                : 'Komentar berhasil dihapus.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus komentar: $e')));
    }
  }

  void _showReportPostDialog(Artwork artwork) {
    String selectedReason = 'Konten tidak pantas';
    final descriptionController = TextEditingController();

    final reasons = [
      'Konten tidak pantas',
      'Spam',
      'Pelecehan atau perundungan',
      'Plagiarisme',
      'Konten menyesatkan',
      'Lainnya',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Laporkan Postingan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pilih alasan laporan:'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedReason,
                      items: reasons.map((reason) {
                        return DropdownMenuItem(
                          value: reason,
                          child: Text(
                            reason,
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedReason = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Keterangan tambahan (opsional):'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Jelaskan masalah pada postingan ini...',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    descriptionController.dispose();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD14338),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Silakan login terlebih dahulu'),
                        ),
                      );
                      return;
                    }

                    final targetUid = artwork.ownerUid.isNotEmpty
                        ? artwork.ownerUid
                        : (artwork.creatorUid ?? '');

                    try {
                      await FirebaseFirestore.instance
                          .collection('reports')
                          .add({
                            'type': 'post',
                            'reporterId': user.uid,
                            'reportedUserId': targetUid,
                            'artworkId': artwork.id,
                            'artworkTitle': artwork.title,
                            'reason': selectedReason,
                            'description': descriptionController.text.trim(),
                            'status': 'pending',
                            'createdAt': FieldValue.serverTimestamp(),
                          });

                      if (targetUid.isNotEmpty && targetUid != user.uid) {
                        await FirebaseFirestore.instance
                            .collection('notifications')
                            .add({
                              'userId': targetUid,
                              'artworkId': artwork.id,
                              'artworkTitle': artwork.title,
                              'title': 'Laporan Karya',
                              'message':
                                  'Karya "${artwork.title}" telah dilaporkan oleh pengguna '
                                  'dan sedang ditinjau oleh Admin CreArt.',
                              'type': 'report_received',
                              'createdAt': FieldValue.serverTimestamp(),
                              'isRead': false,
                              'read': false,
                            });
                      }

                      descriptionController.dispose();
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);

                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Laporan postingan berhasil dikirim!'),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Gagal mengirim laporan')),
                      );
                    }
                  },
                  child: const Text('Kirim Laporan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showReportCommentDialog(Artwork artwork, ArtworkComment comment) {
    String selectedReason = 'Ujaran kebencian / kasar';
    final descriptionController = TextEditingController();

    final reasons = [
      'Ujaran kebencian / kasar',
      'Spam atau promosi',
      'Pelecehan atau perundungan',
      'Konten tidak pantas',
      'Lainnya',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Laporkan Komentar',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F3FC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '"${comment.text}" — ${comment.authorName}',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontStyle: FontStyle.italic,
                          color: Color(0xFF4B4563),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Pilih alasan laporan:'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedReason,
                      items: reasons.map((reason) {
                        return DropdownMenuItem(
                          value: reason,
                          child: Text(
                            reason,
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedReason = value);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    const Text('Keterangan tambahan (opsional):'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Jelaskan masalah pada komentar ini...',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    descriptionController.dispose();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD14338),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) return;

                    final extra = descriptionController.text.trim();
                    final fullDesc =
                        'Komentar oleh ${comment.authorName}: "${comment.text}"'
                        '${extra.isNotEmpty ? ' | Catatan: $extra' : ''}';

                    try {
                      await FirebaseFirestore.instance
                          .collection('reports')
                          .add({
                            'type': 'comment',
                            'commentId': comment.id,
                            'commentText': comment.text,
                            'reporterId': user.uid,
                            'reportedUserId': comment.authorUid,
                            'artworkId': artwork.id,
                            'artworkTitle': '[Komentar] ${artwork.title}',
                            'reason': selectedReason,
                            'description': fullDesc,
                            'status': 'pending',
                            'createdAt': FieldValue.serverTimestamp(),
                          });

                      descriptionController.dispose();
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);

                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Laporan komentar berhasil dikirim!'),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Gagal mengirim laporan komentar'),
                        ),
                      );
                    }
                  },
                  child: const Text('Kirim Laporan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return AnimatedBuilder(
      animation: _store,
      builder: (context, child) {
        final Artwork artwork =
            _store.artworks.cast<Artwork?>().firstWhere(
              (item) => item?.id == widget.artwork.id && item!.id.isNotEmpty,
              orElse: () => widget.artwork,
            ) ??
            widget.artwork;
        final imageUrls = artwork.imageUrls.isNotEmpty
            ? artwork.imageUrls
            : (artwork.imageUrl == null ? <String>[] : [artwork.imageUrl!]);
        final currentImageIndex = imageUrls.isEmpty
            ? 0
            : _currentImageIndex.clamp(0, imageUrls.length - 1).toInt();

        final isUnderReview = artwork.status == 'under_review';
        final isAdmin = _store.isCurrentUserAdmin;
        final handle = '@${artwork.creator.toLowerCase().replaceAll(' ', '')}';
        final targetUid = artwork.ownerUid.isNotEmpty
            ? artwork.ownerUid
            : (artwork.creatorUid ?? '');
        final isOwnArtwork =
            targetUid.isNotEmpty &&
            targetUid == FirebaseAuth.instance.currentUser?.uid;
        final compactOwnerActions =
            isOwnArtwork && MediaQuery.sizeOf(context).width < 420;
        final isFollowing = _store.isFollowing(targetUid);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F7FC),
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.chevron_left_rounded,
                size: 30,
                color: Color(0xFF1E1B3A),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5B4BDB), Color(0xFF9B6BFF)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.palette_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Detail Karya',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B3A),
                  ),
                ),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: 'Bagikan',
                icon: const Icon(
                  Icons.share_outlined,
                  color: Color(0xFF2D2847),
                  size: 22,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Tautan "${artwork.title}" disalin.'),
                    ),
                  );
                },
              ),
              if (isOwnArtwork)
                IconButton(
                  tooltip: 'Hapus Postingan',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFD14338),
                    size: 22,
                  ),
                  onPressed: _isDeletingArtwork
                      ? null
                      : () => _confirmDeleteArtwork(artwork),
                ),
              if (!isOwnArtwork)
                IconButton(
                  tooltip: 'Laporkan Postingan',
                  icon: const Icon(
                    Icons.flag_outlined,
                    color: Color(0xFFD14338),
                    size: 22,
                  ),
                  onPressed: () => _showReportPostDialog(artwork),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Box Foto Karya
                Container(
                  width: double.infinity,
                  height: 275,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9F8),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x141E1B3A),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (imageUrls.length > 1)
                        PageView.builder(
                          key: ValueKey('${artwork.id}:${imageUrls.join('|')}'),
                          itemCount: imageUrls.length,
                          onPageChanged: (index) {
                            setState(() => _currentImageIndex = index);
                          },
                          itemBuilder: (context, index) => Image.network(
                            imageUrls[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (_, _, _) =>
                                _buildPlaceholder(context, artwork),
                          ),
                        )
                      else if (imageUrls.isNotEmpty)
                        Image.network(
                          imageUrls.first,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          errorBuilder: (_, _, _) =>
                              _buildPlaceholder(context, artwork),
                        )
                      else
                        _buildPlaceholder(context, artwork),
                      if (imageUrls.length > 1)
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '${currentImageIndex + 1} / ${imageUrls.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                if (isUnderReview) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: Colors.orange.shade800,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Karya sedang dalam peninjauan',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Karya ini mendapatkan laporan dari pengguna dan sedang ditinjau oleh Admin CreArt.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange.shade900,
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

                const SizedBox(height: 18),

                // Pill Kategori + Waktu Publikasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE8FD),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        artwork.category.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    Text(
                      'Dipublikasikan ${_formatTime(artwork.createdAt)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7B768C),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Judul Karya
                Text(
                  artwork.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B3A),
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 16),

                // Kartu Kreator (Avatar + Nama + Verified + Tombol Ikuti Dinamis)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFEDE9F8)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A5B4BDB),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: const Color(0xFFECE8FD),
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    artwork.creator,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: Color(0xFF1E1B3A),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Icons.verified_outlined,
                                  size: 17,
                                  color: primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              handle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF7B768C),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isOwnArtwork && targetUid.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                await _store.toggleFollow(targetUid);
                              } catch (e) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gagal memperbarui status ikuti: $e',
                                    ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFollowing
                                  ? const Color(0xFFF1EEFC)
                                  : primary,
                              foregroundColor: isFollowing
                                  ? primary
                                  : Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              isFollowing ? 'Mengikuti' : 'Ikuti',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Baris Pill Aksi: Apresiasi, Simpan, Edit, Bagikan
                Row(
                  children: [
                    _buildPillAction(
                      icon: artwork.isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      label: '${artwork.likes} apresiasi',
                      bgColor: const Color(0xFFFFE5EE),
                      fgColor: const Color(0xFFD6336C),
                      borderColor: Colors.transparent,
                      onTap: () => _store.toggleLike(artwork),
                      compact: compactOwnerActions,
                    ),
                    const SizedBox(width: 8),
                    _buildPillAction(
                      icon: artwork.isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label: artwork.isSaved ? 'Tersimpan' : 'Simpan',
                      bgColor: artwork.isSaved
                          ? const Color(0xFFECE8FD)
                          : Colors.white,
                      fgColor: primary,
                      borderColor: const Color(0xFFEDE9F8),
                      onTap: () => _store.toggleSave(artwork),
                      compact: compactOwnerActions,
                    ),
                    if (isOwnArtwork) ...[
                      const SizedBox(width: 6),
                      _buildPillAction(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        bgColor: Colors.white,
                        fgColor: primary,
                        borderColor: const Color(0xFFEDE9F8),
                        onTap: () => _editArtwork(artwork),
                        compact: compactOwnerActions,
                      ),
                    ],
                    const SizedBox(width: 8),
                    _buildPillAction(
                      icon: Icons.share_outlined,
                      label: 'Bagikan',
                      bgColor: Colors.white,
                      fgColor: primary,
                      borderColor: const Color(0xFFEDE9F8),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Tautan "${artwork.title}" disalin.'),
                          ),
                        );
                      },
                      compact: compactOwnerActions,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Kotak Deskripsi Lembut
                if (artwork.description.trim().isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F1FA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      artwork.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF3E3859),
                        height: 1.5,
                      ),
                    ),
                  ),

                const SizedBox(height: 26),

                // Komentar Real-Time dari Firestore
                StreamBuilder(
                  stream: _store.commentsStream(artwork.id),
                  builder: (context, snapshot) {
                    final comments = snapshot.data ?? const <ArtworkComment>[];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Komentar (${comments.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: Color(0xFF1E1B3A),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (snapshot.connectionState == ConnectionState.waiting)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (comments.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              vertical: 34,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F3FC),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE7E2FB),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    color: primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Belum ada komentar',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: Color(0xFF1E1B3A),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Jadilah yang pertama berkomentar!',
                                  style: TextStyle(
                                    color: Color(0xFF7B768C),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: comments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final comment = comments[index];
                              final isOwnComment =
                                  comment.authorUid == _store.currentUserId;
                              final canDelete = isAdmin || isOwnComment;

                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFEDE9F8),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: const Color(0xFFF1EEFC),
                                      radius: 17,
                                      child: Icon(
                                        Icons.person_rounded,
                                        size: 17,
                                        color: primary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  comment.authorName,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 13.5,
                                                    color: Color(0xFF1E1B3A),
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                _formatTime(comment.createdAt),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF8C86A0),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            comment.text,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              color: Color(0xFF4B4563),
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!isOwnComment)
                                      IconButton(
                                        tooltip: 'Laporkan komentar',
                                        padding: const EdgeInsets.only(left: 4),
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(
                                          Icons.flag_outlined,
                                          size: 18,
                                          color: Color(0xFF8C86A0),
                                        ),
                                        onPressed: () =>
                                            _showReportCommentDialog(
                                              artwork,
                                              comment,
                                            ),
                                      ),
                                    if (canDelete)
                                      IconButton(
                                        tooltip: isAdmin
                                            ? 'Hapus komentar (Admin)'
                                            : 'Hapus komentar',
                                        padding: const EdgeInsets.only(left: 6),
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: Color(0xFFD14338),
                                        ),
                                        onPressed: () => _confirmDeleteComment(
                                          comment,
                                          byAdmin: isAdmin && !isOwnComment,
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFEDE9F8))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitComment(artwork),
                      decoration: InputDecoration(
                        hintText: 'Tulis komentar...',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF8C86A0),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(26),
                          borderSide: BorderSide(color: primary, width: 1.2),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F4FA),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _isSendingComment
                        ? null
                        : () => _submitComment(artwork),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5B4BDB), Color(0xFF7B61FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _isSendingComment
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPillAction({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color fgColor,
    required Color borderColor,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    return Expanded(
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: compact ? 7 : 10,
              horizontal: compact ? 2 : 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: compact
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: fgColor),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: fgColor,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 16, color: fgColor),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: fgColor,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, Artwork artwork) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [artwork.color1, artwork.color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.palette_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
