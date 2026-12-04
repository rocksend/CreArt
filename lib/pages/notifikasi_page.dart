import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../creart_store.dart';
import 'detail_postingan_page.dart';

class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login terlebih dahulu.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat notifikasi.'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada notifikasi.'));
          }

          final notifications = snapshot.data!.docs.toList();

          notifications.sort((a, b) {
            final dateA = (a.data() as Map<String, dynamic>)['createdAt'];
            final dateB = (b.data() as Map<String, dynamic>)['createdAt'];

            if (dateA == null || dateB == null) return 0;

            return dateB.compareTo(dateA);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final doc = notifications[index];
              final data = doc.data() as Map<String, dynamic>;
              final isRead = data['read'] == true;
              final timestamp = data['createdAt'];
              final date = timestamp is Timestamp ? timestamp.toDate() : null;
              final formattedDate = date == null
                  ? ''
                  : '${date.day.toString().padLeft(2, '0')}/'
                        '${date.month.toString().padLeft(2, '0')}/'
                        '${date.year} • '
                        '${date.hour.toString().padLeft(2, '0')}:'
                        '${date.minute.toString().padLeft(2, '0')}';
              final type = data['type'] ?? '';
              final isAdminWarning = type == 'moderation_note';
              final isPostRemoved = type == 'post_removed';
              final isReportReceived = type == 'report_received';

              final notificationTitle = isAdminWarning
                  ? 'Peringatan Admin: ${data['artworkTitle'] ?? 'Karya kamu'}'
                  : isPostRemoved
                  ? 'Karya Dihapus: ${data['artworkTitle'] ?? 'Karya kamu'}'
                  : isReportReceived
                  ? 'Karya Sedang Ditinjau: '
                        '${data['artworkTitle'] ?? 'Karya kamu'}'
                  : data['title'] ?? 'Notifikasi';

              final notificationColor = isAdminWarning
                  ? Colors.deepPurple
                  : isPostRemoved
                  ? Colors.red
                  : isReportReceived
                  ? Colors.blue
                  : Colors.orange;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isRead
                        ? Colors.grey.shade200
                        : notificationColor.withValues(alpha: 0.12),
                    child: Icon(
                      isAdminWarning
                          ? Icons.shield_outlined
                          : isPostRemoved
                          ? Icons.delete_outline
                          : isReportReceived
                          ? Icons.flag_outlined
                          : Icons.notifications_outlined,
                      color: notificationColor,
                    ),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          notificationTitle,
                          style: TextStyle(
                            fontWeight: isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'BARU',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (formattedDate.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              formattedDate,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.deepPurple.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Catatan Admin',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                data['message'] ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: isRead
                      ? null
                      : const Icon(
                          Icons.circle,
                          size: 10,
                          color: Colors.deepPurple,
                        ),
                  onTap: () async {
                    if (!isRead) {
                      await doc.reference.update({'read': true});
                    }

                    final artworkId = data['artworkId'];
                    if (artworkId == null || artworkId.toString().isEmpty) {
                      return;
                    }

                    final artworkDoc = await FirebaseFirestore.instance
                        .collection('artworks')
                        .doc(artworkId)
                        .get();

                    if (!context.mounted) return;

                    if (!artworkDoc.exists) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Karya ini sudah tidak tersedia.'),
                        ),
                      );
                      return;
                    }

                    final artwork = Artwork.fromFirestore(
                      artworkDoc.id,
                      artworkDoc.data()!,
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailPostinganPage(artwork: artwork),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
