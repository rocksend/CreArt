import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Artwork {
  final String id;
  final String ownerUid;
  final String? creatorUid;
  final String title;
  final String creator;
  final String category;
  final String description;
  final String? imageUrl;
  final List<String> imageUrls;
  final Color color1;
  final Color color2;
  final DateTime createdAt;

  int likes;
  bool isLiked;
  bool isSaved;
  String status;
  final List<String> savedBy;
  final List<String> likedBy;

  Artwork({
    required this.id,
    this.ownerUid = '',
    String? creatorUid,
    required this.title,
    required this.creator,
    required this.category,
    required this.description,
    String? imageUrl,
    List<String> imageUrls = const [],
    this.color1 = const Color(0xFFE9DDFB),
    this.color2 = const Color(0xFFF3C7A7),
    this.likes = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.status = 'aktif',
    List<String> savedBy = const [],
    List<String> likedBy = const [],
    DateTime? createdAt,
  }) : creatorUid = creatorUid ?? (ownerUid.isNotEmpty ? ownerUid : null),
       savedBy = List<String>.from(savedBy),
       likedBy = List<String>.from(likedBy),
       imageUrls = List<String>.unmodifiable(
         imageUrls.isNotEmpty
             ? imageUrls
             : (imageUrl == null || imageUrl.isEmpty ? [] : [imageUrl]),
       ),
       imageUrl = imageUrls.isNotEmpty ? imageUrls.first : imageUrl,
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'creatorUid': creatorUid ?? ownerUid,
      'title': title,
      'creator': creator,
      'category': category,
      'description': description,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'color1': color1.toARGB32(),
      'color2': color2.toARGB32(),
      'likes': likes,
      'likedBy': likedBy,
      'savedBy': savedBy,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Artwork.fromFirestore(
    String docId,
    Map<String, dynamic> data, {
    String? currentUserId,
  }) {
    final ts = data['createdAt'];
    final rawImageUrl = data['imageUrl'];
    final rawImageUrls = data['imageUrls'];
    final imageUrls = rawImageUrls is List
        ? rawImageUrls
              .whereType<String>()
              .where((url) => url.isNotEmpty)
              .toList()
        : <String>[];
    if (imageUrls.isEmpty &&
        rawImageUrl is String &&
        rawImageUrl.isNotEmpty) {
      imageUrls.add(rawImageUrl);
    }
    final rawSavedBy = data['savedBy'];
    final savedBy = rawSavedBy is List
        ? rawSavedBy.whereType<String>().toList()
        : <String>[];

    final rawLikedBy = data['likedBy'];
    final likedBy = rawLikedBy is List
        ? rawLikedBy.whereType<String>().toList()
        : <String>[];

    final resolvedUid =
        (data['ownerUid'] as String?) ??
        (data['creatorUid'] as String?) ??
        '';

    return Artwork(
      id: docId,
      ownerUid: resolvedUid,
      creatorUid: resolvedUid.isNotEmpty ? resolvedUid : null,
      title: data['title'] ?? '',
      creator: data['creator'] ?? '',
      category: data['category'] ?? 'Lainnya',
      description: data['description'] ?? '',
      imageUrl: imageUrls.isEmpty ? null : imageUrls.first,
      imageUrls: imageUrls,
      color1: Color(data['color1'] ?? 0xFFE9DDFB),
      color2: Color(data['color2'] ?? 0xFFF3C7A7),
      likes: data['likes'] ?? 0,
      isLiked: currentUserId != null && likedBy.contains(currentUserId),
      isSaved: currentUserId != null && savedBy.contains(currentUserId),
      status: data['status'] ?? 'aktif',
      savedBy: savedBy,
      likedBy: likedBy,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

class ArtworkComment {
  final String id;
  final String artworkId;
  final String authorUid;
  final String authorName;
  final String text;
  final DateTime createdAt;

  ArtworkComment({
    required this.id,
    required this.artworkId,
    required this.authorUid,
    required this.authorName,
    required this.text,
    required this.createdAt,
  });

  factory ArtworkComment.fromFirestore(
    String docId,
    Map<String, dynamic> data,
  ) {
    final ts = data['createdAt'];
    return ArtworkComment(
      id: docId,
      artworkId: (data['artworkId'] as String?) ?? '',
      authorUid: (data['authorUid'] as String?) ?? '',
      authorName: (data['authorName'] as String?) ?? 'Pengguna',
      text: (data['text'] as String?) ?? '',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

class CreArtStore extends ChangeNotifier {
  CreArtStore._() {
    FirebaseAuth.instance.authStateChanges().listen(_handleAuthChange);
    _handleAuthChange(FirebaseAuth.instance.currentUser);
    initFirestoreListener();
  }

  static final CreArtStore instance = CreArtStore._();

  static const String _cloudinaryCloudName = 'wbesiexk';
  static const String _cloudinaryUploadPreset = 'creart_unsigned';

  final _artworksRef = FirebaseFirestore.instance.collection('artworks');
  final _usersRef = FirebaseFirestore.instance.collection('users');
  final _commentsRef = FirebaseFirestore.instance.collection('comments');
  final _notificationsRef =
      FirebaseFirestore.instance.collection('notifications');

  StreamSubscription? _userProfileSubscription;
  StreamSubscription? _notificationsSubscription;

  String userName = '';
  String username = '';
  String email = '';
  String phoneNumber = '';
  String bio = '';
  String? profilePhotoUrl;
  String? profileLoadError;
  Map<String, dynamic>? moderationData;
  String? _currentUserId;
  Set<String> _creatorNames = {};
  int unreadNotificationsCount = 0;

  List<String> following = [];
  List<String> followers = [];

  List<Artwork> artworks = [];
  List<String> comments = [];
  bool isLoading = true;
  bool isProfileLoading = false;

  bool get isCurrentUserAdmin => moderationData?['role'] == 'admin';
  String? get currentUserId => _currentUserId;

  bool isFollowing(String targetUid) =>
      targetUid.isNotEmpty && following.contains(targetUid);

  void _handleAuthChange(User? user) {
    _userProfileSubscription?.cancel();
    _userProfileSubscription = null;
    _notificationsSubscription?.cancel();
    _notificationsSubscription = null;
    _currentUserId = user?.uid;

    if (user == null) {
      userName = '';
      username = '';
      email = '';
      phoneNumber = '';
      bio = '';
      profilePhotoUrl = null;
      profileLoadError = null;
      moderationData = null;
      unreadNotificationsCount = 0;
      following = [];
      followers = [];
      isProfileLoading = false;
      _creatorNames = {};
      artworks = artworks
          .map(
            (artwork) => _withUserState(
              artwork,
              isSaved: false,
              isLiked: false,
            ),
          )
          .toList();
      notifyListeners();
      return;
    }

    userName = user.displayName ?? '';
    username = '';
    email = user.email ?? '';
    phoneNumber = '';
    bio = '';
    profilePhotoUrl = null;
    profileLoadError = null;
    moderationData = null;
    unreadNotificationsCount = 0;
    following = [];
    followers = [];
    isProfileLoading = true;
    _creatorNames = userName.isEmpty ? {} : {userName};
    _loadUserProfile(user);
    _listenToUserProfile(user);
    _listenToNotifications(user);

    artworks = artworks
        .map(
          (artwork) => _withUserState(
            artwork,
            isSaved: artwork.savedBy.contains(user.uid),
            isLiked: artwork.likedBy.contains(user.uid),
          ),
        )
        .toList();
    notifyListeners();
  }

  void _listenToNotifications(User user) {
    _notificationsSubscription = _notificationsRef
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .listen((snapshot) {
          if (_currentUserId != user.uid) return;
          int unread = 0;
          for (final doc in snapshot.docs) {
            final data = doc.data();
            final isRead = (data['isRead'] == true) || (data['read'] == true);
            if (!isRead) unread++;
          }
          unreadNotificationsCount = unread;
          notifyListeners();
        });
  }

  void _listenToUserProfile(User user) {
    _userProfileSubscription = _usersRef.doc(user.uid).snapshots().listen(
      (snapshot) {
        if (_currentUserId != user.uid) return;
        final data = snapshot.data();
        if (data == null) return;

        moderationData = data;
        final rawFollowing = data['following'];
        final rawFollowers = data['followers'];
        following = rawFollowing is List
            ? rawFollowing.whereType<String>().toList()
            : [];
        followers = rawFollowers is List
            ? rawFollowers.whereType<String>().toList()
            : [];

        final status = (data['status'] as String?) ?? 'active';

        if (status == 'deactivated' || status == 'banned') {
          FirebaseAuth.instance.signOut();
          return;
        }

        if (status == 'suspended') {
          final endTs = data['moderationEndDate'];
          final endDate = endTs is Timestamp ? endTs.toDate() : null;
          if (endDate == null || DateTime.now().isBefore(endDate)) {
            FirebaseAuth.instance.signOut();
            return;
          }
        }

        notifyListeners();
      },
    );
  }

  Future<void> _loadUserProfile(User user) async {
    try {
      final profile = await _usersRef.doc(user.uid).get();
      if (_currentUserId != user.uid) return;

      final data = profile.data() ?? {};
      moderationData = data;

      final rawFollowing = data['following'];
      final rawFollowers = data['followers'];
      following = rawFollowing is List
          ? rawFollowing.whereType<String>().toList()
          : [];
      followers = rawFollowers is List
          ? rawFollowers.whereType<String>().toList()
          : [];

      final authenticatedEmail = user.email;
      final profileEmail = data['email'] as String?;
      if (authenticatedEmail != null && profileEmail != authenticatedEmail) {
        final userRef = _usersRef.doc(user.uid);
        final currentUsername = data['username'] as String? ?? '';
        await FirebaseFirestore.instance.runTransaction((transaction) async {
          final usernameRef = FirebaseFirestore.instance
              .collection('usernames')
              .doc(currentUsername.toLowerCase());
          await transaction.get(userRef);
          if (currentUsername.isNotEmpty) await transaction.get(usernameRef);
          transaction.set(userRef, {
            'email': authenticatedEmail,
            'pendingEmail': FieldValue.delete(),
          }, SetOptions(merge: true));
          if (currentUsername.isNotEmpty) {
            transaction.set(usernameRef, {
              'uid': user.uid,
              'email': authenticatedEmail,
            }, SetOptions(merge: true));
          }
        });
      }

      userName = data['displayName'] as String? ?? user.displayName ?? '';
      username = data['username'] as String? ?? '';
      email = authenticatedEmail ?? profileEmail ?? '';
      phoneNumber = data['phoneNumber'] as String? ?? '';
      bio = data['bio'] as String? ?? '';
      profilePhotoUrl = data['photoUrl'] as String?;
      final creatorNames = data['creatorNames'];
      _creatorNames = creatorNames is List
          ? creatorNames.whereType<String>().toSet()
          : {};
      if (userName.isNotEmpty) _creatorNames.add(userName);
      profileLoadError = null;
      isProfileLoading = false;
      notifyListeners();
    } catch (error) {
      if (_currentUserId != user.uid) return;
      profileLoadError = error.toString();
      isProfileLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) await _loadUserProfile(user);
  }

  Future<void> loadModerationData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final doc = await _usersRef.doc(currentUser.uid).get();
    moderationData = doc.data();
    notifyListeners();
  }

  bool get isPostingRestricted {
    final data = moderationData;
    if (data == null) return false;

    final status = (data['status'] as String?) ?? 'active';
    if (status == 'active') return false;

    if (status == 'deactivated' || status == 'banned') return true;

    if (status == 'needs_attention' ||
        status == 'sanctioned' ||
        status == 'suspended') {
      final endTs = data['moderationEndDate'];
      final endDate = endTs is Timestamp ? endTs.toDate() : null;
      if (endDate == null || DateTime.now().isBefore(endDate)) {
        return true;
      }
    }
    return false;
  }

  String get postingRestrictionMessage {
    final data = moderationData;
    if (data == null) return 'Akun Anda sedang dibatasi oleh Admin.';
    final reason = (data['moderationReason'] as String?) ??
        'Pelanggaran pedoman komunitas';
    final endTs = data['moderationEndDate'];
    final endDate = endTs is Timestamp
        ? endTs.toDate().toString().substring(0, 10)
        : null;
    final untilText = endDate != null ? ' hingga $endDate' : '';
    return 'Anda sementara tidak dapat mengunggah karya$untilText. Alasan: $reason';
  }

  void initFirestoreListener() {
    _artworksRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            artworks = snapshot.docs
                .map(
                  (doc) => Artwork.fromFirestore(
                    doc.id,
                    doc.data(),
                    currentUserId: _currentUserId,
                  ),
                )
                .toList();
            isLoading = false;
            notifyListeners();
          },
          onError: (error) {
            isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<String> _uploadToCloudinary(
    Uint8List imageBytes, {
    String fileName = 'upload.jpg',
  }) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _cloudinaryUploadPreset
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: fileName,
        ),
      );

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();

    if (streamedResponse.statusCode != 200 &&
        streamedResponse.statusCode != 201) {
      throw Exception(
        'Upload ke Cloudinary gagal (${streamedResponse.statusCode}): $responseBody',
      );
    }

    final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
    final secureUrl = decoded['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('URL gambar tidak ditemukan pada respons Cloudinary.');
    }

    return secureUrl;
  }

  Future<void> updateProfilePhoto(
    Uint8List imageBytes, {
    String fileName = 'profile.jpg',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Tidak ada pengguna yang masuk.');

    final photoUrl = await _uploadToCloudinary(imageBytes, fileName: fileName);
    await _usersRef.doc(user.uid).set({
      'photoUrl': photoUrl,
    }, SetOptions(merge: true));
    profilePhotoUrl = photoUrl;
    notifyListeners();
  }

  Future<void> addArtwork({
    required String title,
    required String description,
    required String category,
    List<Uint8List> imageBytes = const [],
    List<String> imageNames = const [],
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      throw Exception('Kamu harus login untuk membuat postingan.');
    }

    if (isPostingRestricted) {
      throw Exception(postingRestrictionMessage);
    }

    final uploadedImageUrls = await _uploadArtworkImages(
      imageBytes,
      imageNames,
    );

    final newArt = Artwork(
      id: '',
      ownerUid: currentUser.uid,
      creatorUid: currentUser.uid,
      title: title,
      creator: userName.isNotEmpty
          ? userName
          : (currentUser.displayName ?? 'Kreator'),
      category: category,
      description: description,
      imageUrls: uploadedImageUrls,
      status: 'aktif',
    );

    await _artworksRef.add(newArt.toMap());
  }

  Future<void> updateArtwork({
    required String id,
    required String title,
    required String description,
    required String category,
    required List<String> retainedImageUrls,
    List<Uint8List> imageBytes = const [],
    List<String> imageNames = const [],
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Kamu harus login untuk mengedit postingan.');
    }

    final artworkRef = _artworksRef.doc(id);
    final currentSnapshot = await artworkRef.get();
    final currentData = currentSnapshot.data();
    if (!currentSnapshot.exists || currentData == null) {
      throw StateError('Postingan tidak ditemukan.');
    }
    _ensureArtworkOwner(currentData, user.uid);
    _ensureRetainedArtworkImages(currentData, retainedImageUrls);
    if (currentData['status'] == 'terhapus') {
      throw StateError('Postingan ini sudah dihapus.');
    }

    final uploadedImageUrls = await _uploadArtworkImages(
      imageBytes,
      imageNames,
    );

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(artworkRef);
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw StateError('Postingan tidak ditemukan.');
      }
      _ensureArtworkOwner(data, user.uid);
      _ensureRetainedArtworkImages(data, retainedImageUrls);
      if (data['status'] == 'terhapus') {
        throw StateError('Postingan ini sudah dihapus.');
      }

      final imageUrls = [...retainedImageUrls, ...uploadedImageUrls];
      transaction.update(artworkRef, {
        'title': title,
        'description': description,
        'category': category,
        'imageUrls': imageUrls,
        'imageUrl': imageUrls.isEmpty ? null : imageUrls.first,
      });
    });
  }

  Future<List<String>> _uploadArtworkImages(
    List<Uint8List> imageBytes,
    List<String> imageNames,
  ) async {
    if (imageBytes.length != imageNames.length) {
      throw ArgumentError('Jumlah nama file dan gambar tidak sesuai.');
    }

    final imageUrls = <String>[];
    for (var index = 0; index < imageBytes.length; index++) {
      imageUrls.add(
        await _uploadToCloudinary(
          imageBytes[index],
          fileName: imageNames[index].isEmpty
              ? 'artwork_${index + 1}.jpg'
              : imageNames[index],
        ),
      );
    }
    return imageUrls;
  }

  void _ensureRetainedArtworkImages(
    Map<String, dynamic> data,
    List<String> retainedImageUrls,
  ) {
    final existingImageUrls = _imageUrlsFromData(data).toSet();
    if (retainedImageUrls.any((url) => !existingImageUrls.contains(url))) {
      throw StateError('Gambar postingan tidak valid.');
    }
  }

  List<String> _imageUrlsFromData(Map<String, dynamic> data) {
    final rawImageUrls = data['imageUrls'];
    final imageUrls = rawImageUrls is List
        ? rawImageUrls
              .whereType<String>()
              .where((url) => url.isNotEmpty)
              .toList()
        : <String>[];
    final legacyImageUrl = data['imageUrl'];
    if (imageUrls.isEmpty &&
        legacyImageUrl is String &&
        legacyImageUrl.isNotEmpty) {
      imageUrls.add(legacyImageUrl);
    }
    return imageUrls;
  }

  Future<void> deleteOwnedArtwork(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Kamu harus login untuk menghapus postingan.');
    }

    final artworkRef = _artworksRef.doc(id);
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(artworkRef);
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw StateError('Postingan tidak ditemukan.');
      }
      _ensureArtworkOwner(data, user.uid);

      transaction.delete(artworkRef);
    });

    artworks.removeWhere((artwork) => artwork.id == id);
    notifyListeners();
  }

  void _ensureArtworkOwner(Map<String, dynamic> data, String userId) {
    final ownerUid =
        (data['ownerUid'] as String?) ?? (data['creatorUid'] as String?) ?? '';
    if (ownerUid.isEmpty || ownerUid != userId) {
      throw StateError(
        'Kamu tidak memiliki izin untuk mengubah postingan ini.',
      );
    }
  }

  Future<void> toggleLike(Artwork artwork) async {
    if (artwork.status == 'terhapus') return;

    final userId = _currentUserId;
    if (userId == null) throw StateError('Tidak ada pengguna yang masuk.');

    final shouldLike = !artwork.isLiked;
    final nextLikes = (artwork.likes + (shouldLike ? 1 : -1)).clamp(0, 999999);

    artwork.isLiked = shouldLike;
    artwork.likes = nextLikes;
    if (shouldLike) {
      if (!artwork.likedBy.contains(userId)) artwork.likedBy.add(userId);
    } else {
      artwork.likedBy.remove(userId);
    }
    notifyListeners();

    if (artwork.id.isNotEmpty) {
      await _artworksRef.doc(artwork.id).update({
        'likes': nextLikes,
        'likedBy': shouldLike
            ? FieldValue.arrayUnion([userId])
            : FieldValue.arrayRemove([userId]),
      });
    }
  }

  Future<void> toggleSave(Artwork artwork) async {
    if (artwork.status == 'terhapus') return;

    final userId = _currentUserId;
    if (userId == null) throw StateError('Tidak ada pengguna yang masuk.');

    final shouldSave = !artwork.isSaved;
    if (artwork.id.isNotEmpty) {
      await _artworksRef.doc(artwork.id).update({
        'savedBy': shouldSave
            ? FieldValue.arrayUnion([userId])
            : FieldValue.arrayRemove([userId]),
      });
    }

    artwork.isSaved = shouldSave;
    if (shouldSave) {
      artwork.savedBy.add(userId);
    } else {
      artwork.savedBy.remove(userId);
    }
    notifyListeners();
  }

  Future<void> toggleFollow(String targetUid) async {
    final userId = _currentUserId;
    if (userId == null) throw StateError('Tidak ada pengguna yang masuk.');
    if (targetUid.isEmpty || targetUid == userId) return;

    final shouldFollow = !following.contains(targetUid);

    if (shouldFollow) {
      following.add(targetUid);
    } else {
      following.remove(targetUid);
    }
    notifyListeners();

    final batch = FirebaseFirestore.instance.batch();
    batch.set(_usersRef.doc(userId), {
      'following': shouldFollow
          ? FieldValue.arrayUnion([targetUid])
          : FieldValue.arrayRemove([targetUid]),
    }, SetOptions(merge: true));

    batch.set(_usersRef.doc(targetUid), {
      'followers': shouldFollow
          ? FieldValue.arrayUnion([userId])
          : FieldValue.arrayRemove([userId]),
    }, SetOptions(merge: true));

    await batch.commit();

    if (shouldFollow) {
      final followerName = userName.isNotEmpty ? userName : 'Seseorang';
      await _notificationsRef.add({
        'userId': targetUid,
        'artworkId': '',
        'title': 'Pengikut Baru',
        'message': '$followerName mulai mengikuti akun kamu.',
        'type': 'follow',
        'isRead': false,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<List<ArtworkComment>> commentsStream(String artworkId) {
    return _commentsRef
        .where('artworkId', isEqualTo: artworkId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => ArtworkComment.fromFirestore(doc.id, doc.data()))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> addArtworkComment({
    required Artwork artwork,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Silakan login terlebih dahulu.');

    final authorName = userName.isNotEmpty
        ? userName
        : (user.displayName ?? 'Pengguna');

    await _commentsRef.add({
      'artworkId': artwork.id,
      'artworkTitle': artwork.title,
      'authorUid': user.uid,
      'authorName': authorName,
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final ownerUid = artwork.ownerUid.isNotEmpty
        ? artwork.ownerUid
        : (artwork.creatorUid ?? '');

    if (ownerUid.isNotEmpty && ownerUid != user.uid) {
      await _notificationsRef.add({
        'userId': ownerUid,
        'artworkId': artwork.id,
        'artworkTitle': artwork.title,
        'title': 'Komentar Baru',
        'message': '$authorName mengomentari karya "${artwork.title}": "$trimmed"',
        'type': 'comment',
        'isRead': false,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> deleteComment({
    required ArtworkComment comment,
    bool byAdmin = false,
    String moderationReason =
        'Komentar kamu dihapus oleh Admin karena tidak sesuai pedoman komunitas CreArt.',
  }) async {
    await _commentsRef.doc(comment.id).delete();

    if (byAdmin && comment.authorUid.isNotEmpty) {
      await sendModerationNotification(
        userId: comment.authorUid,
        artworkId: comment.artworkId,
        message: moderationReason,
      );
    }
  }

  List<Artwork> get activeArtworks =>
      artworks.where((art) => art.status != 'terhapus').toList();

  List<Artwork> get deletedArtworks =>
      artworks.where((art) => art.status == 'terhapus').toList();

  int get totalActiveArtworks => activeArtworks.length;
  int get totalDeletedArtworks => deletedArtworks.length;

  List<Artwork> get savedArtworks =>
      activeArtworks.where((art) => art.isSaved).toList();

  List<Artwork> get likedArtworks =>
      activeArtworks.where((art) => art.isLiked).toList();

  List<Artwork> get myArtworks => activeArtworks
      .where(
        (art) =>
            (_currentUserId != null &&
                (art.creatorUid == _currentUserId ||
                    art.ownerUid == _currentUserId)) ||
            (art.creator.isNotEmpty && _creatorNames.contains(art.creator)),
      )
      .toList();

  Artwork? getArtworkById(String id) {
    try {
      return artworks.firstWhere((art) => art.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteArtwork(
    String id, {
    String moderationMessage =
        'Postingan kamu dihapus oleh Admin karena tidak sesuai pedoman komunitas CreArt.',
  }) async {
    final artwork = getArtworkById(id);

    if (artwork == null || artwork.status == 'terhapus') {
      return false;
    }

    try {
      await _artworksRef.doc(id).update({'status': 'terhapus'});

      artwork.status = 'terhapus';
      notifyListeners();

      final targetUid = artwork.ownerUid.isNotEmpty
          ? artwork.ownerUid
          : (artwork.creatorUid ?? '');

      if (targetUid.isNotEmpty) {
        await sendModerationNotification(
          userId: targetUid,
          artworkId: artwork.id,
          message: moderationMessage,
        );
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> restrictUserPosting({
    required String targetUid,
    required String reason,
    int durationDays = 3,
    String status = 'needs_attention',
  }) async {
    final endDate = DateTime.now().add(Duration(days: durationDays));
    await _usersRef.doc(targetUid).set({
      'status': status,
      'moderationReason': reason,
      'moderationDuration': durationDays,
      'moderationEndDate': Timestamp.fromDate(endDate),
    }, SetOptions(merge: true));

    await sendModerationNotification(
      userId: targetUid,
      artworkId: '',
      message:
          'Akun kamu sementara tidak dapat mengunggah karya selama $durationDays hari. Alasan: $reason',
    );
  }

  Future<void> deactivateUserAccount({
    required String targetUid,
    required String reason,
  }) async {
    await _usersRef.doc(targetUid).set({
      'status': 'deactivated',
      'moderationReason': reason,
    }, SetOptions(merge: true));

    await sendModerationNotification(
      userId: targetUid,
      artworkId: '',
      message: 'Akun kamu telah dinonaktifkan oleh Admin. Alasan: $reason',
    );
  }

  Future<void> sendModerationNotification({
    required String userId,
    required String artworkId,
    required String message,
  }) async {
    await _notificationsRef.add({
      'userId': userId,
      'artworkId': artworkId,
      'title': 'Pemberitahuan Moderasi',
      'message': message,
      'type': 'moderation',
      'isRead': false,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void addComment(String comment) {
    if (comment.trim().isEmpty) return;

    comments.insert(0, comment.trim());
    notifyListeners();
  }

  Artwork _withUserState(
    Artwork artwork, {
    required bool isSaved,
    required bool isLiked,
  }) {
    return Artwork(
      id: artwork.id,
      ownerUid: artwork.ownerUid,
      creatorUid: artwork.creatorUid,
      title: artwork.title,
      creator: artwork.creator,
      category: artwork.category,
      description: artwork.description,
      imageUrl: artwork.imageUrl,
      imageUrls: artwork.imageUrls,
      color1: artwork.color1,
      color2: artwork.color2,
      likes: artwork.likes,
      isLiked: isLiked,
      isSaved: isSaved,
      status: artwork.status,
      savedBy: artwork.savedBy,
      likedBy: artwork.likedBy,
      createdAt: artwork.createdAt,
    );
  }

  bool login(String identifier, String password) {
    if (identifier.trim().isEmpty || password.trim().isEmpty) return false;
    return true;
  }
}
