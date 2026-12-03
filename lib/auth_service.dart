import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreArtAuthService {
  CreArtAuthService._();

  static final instance = CreArtAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late final _users = _firestore.collection('users');
  late final _usernames = _firestore.collection('usernames');

  Future<String> _emailForIdentifier(String identifier) async {
    final value = identifier.trim();
    if (value.contains('@')) return value.toLowerCase();

    final username = value.toLowerCase();
    final snapshot = await _usernames.doc(username).get();
    final email = snapshot.data()?['email'];
    if (email is! String || email.isEmpty) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    return email;
  }

  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    final email = await _emailForIdentifier(identifier);
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      final profile = await _users.doc(user.uid).get();
      final data = profile.data();
      final status = (data?['status'] as String?) ?? 'active';
      final reason = (data?['moderationReason'] as String?) ?? '';

      if (status == 'deactivated' || status == 'banned') {
        await _auth.signOut();
        throw FirebaseAuthException(
          code: 'account-deactivated',
          message: reason.isNotEmpty
              ? 'Akun Anda telah dinonaktifkan oleh Admin. Alasan: $reason'
              : 'Akun Anda telah dinonaktifkan oleh Admin.',
        );
      }

      if (status == 'suspended') {
        final endTimestamp = data?['moderationEndDate'];
        final endDate =
            endTimestamp is Timestamp ? endTimestamp.toDate() : null;
        if (endDate == null || DateTime.now().isBefore(endDate)) {
          await _auth.signOut();
          final untilText = endDate != null
              ? ' hingga ${endDate.toString().substring(0, 10)}'
              : '';
          throw FirebaseAuthException(
            code: 'account-suspended',
            message: reason.isNotEmpty
                ? 'Akun Anda sedang disuspend$untilText. Alasan: $reason'
                : 'Akun Anda sedang dalam masa suspensi$untilText.',
          );
        } else {
          await _users.doc(user.uid).set({
            'status': 'active',
          }, SetOptions(merge: true));
        }
      }
    }
  }

  Future<void> register({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final user = credential.user!;

    final userRef = _users.doc(user.uid);
    final usernameRef = _usernames.doc(normalizedUsername);

    try {
      await user.updateDisplayName(fullName.trim());
      await _firestore.runTransaction((transaction) async {
        final existingUsername = await transaction.get(usernameRef);
        if (existingUsername.exists) throw _UsernameAlreadyTaken();

        transaction.set(userRef, {
          'uid': user.uid,
          'displayName': fullName.trim(),
          'creatorNames': [fullName.trim()],
          'username': username.trim(),
          'usernameLowercase': normalizedUsername,
          'email': normalizedEmail,
          'role': 'user',
          'status': 'active',
          'createdAt': FieldValue.serverTimestamp(),
        });
        transaction.set(usernameRef, {
          'uid': user.uid,
          'email': normalizedEmail,
        });
      });
      await _auth.signOut();
    } on _UsernameAlreadyTaken {
      await user.delete();
      throw FirebaseAuthException(code: 'username-already-in-use');
    } on FirebaseException {
      await user.delete();
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String identifier) async {
    final email = await _emailForIdentifier(identifier);
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<bool> updateProfile({
    required String fullName,
    required String username,
    required String email,
    required String phoneNumber,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Tidak ada pengguna yang masuk.');

    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    final displayName = fullName.trim();
    final previousDisplayName = user.displayName;
    final normalizedPhoneNumber = phoneNumber.trim();
    if (!RegExp(r'^[a-zA-Z0-9._]{3,20}$').hasMatch(username.trim())) {
      throw ArgumentError('Format nama pengguna tidak valid.');
    }

    final usernameSnapshot = await _usernames.doc(normalizedUsername).get();
    if (usernameSnapshot.exists &&
        usernameSnapshot.data()?['uid'] != user.uid) {
      throw FirebaseAuthException(code: 'username-already-in-use');
    }

    final emailUpdatePending = normalizedEmail != user.email?.toLowerCase();
    if (emailUpdatePending) {
      await user.verifyBeforeUpdateEmail(normalizedEmail);
    }
    if (displayName != user.displayName) {
      await user.updateDisplayName(displayName);
    }

    final userRef = _users.doc(user.uid);
    await _firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      final oldUsername = (userSnapshot.data()?['username'] as String? ?? '')
          .toLowerCase();
      final usernameRef = _usernames.doc(normalizedUsername);
      final usernameSnap = await transaction.get(usernameRef);
      if (usernameSnap.exists && usernameSnap.data()?['uid'] != user.uid) {
        throw FirebaseAuthException(code: 'username-already-in-use');
      }
Object? oldUsernameData;
      DocumentReference? oldUsernameRef;
      if (oldUsername.isNotEmpty && oldUsername != normalizedUsername) {
        final ref = _usernames.doc(oldUsername);
        oldUsernameRef = ref;
        final oldSnap = await transaction.get(ref);
        oldUsernameData = oldSnap.data();
      }

      transaction.set(userRef, {
        'uid': user.uid,
        'displayName': displayName,
        'creatorNames': FieldValue.arrayUnion([
          if (previousDisplayName != null && previousDisplayName.isNotEmpty)
            previousDisplayName,
          displayName,
        ]),
        'username': username.trim(),
        'usernameLowercase': normalizedUsername,
        'email': user.email,
        if (emailUpdatePending) 'pendingEmail': normalizedEmail,
        if (!emailUpdatePending) 'pendingEmail': FieldValue.delete(),
        'phoneNumber': normalizedPhoneNumber,
      }, SetOptions(merge: true));
      transaction.set(usernameRef, {'uid': user.uid, 'email': user.email});
      if (oldUsernameRef != null &&
          oldUsernameData is Map &&
          oldUsernameData['uid'] == user.uid) {
        transaction.delete(oldUsernameRef);
      }
    });
    return emailUpdatePending;
  }

  Future<bool> isAdmin(String uid) async {
    final profile = await _users.doc(uid).get();
    return profile.data()?['role'] == 'admin';
  }

  Future<void> signOut() => _auth.signOut();
}

class _UsernameAlreadyTaken implements Exception {}

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'account-deactivated' =>
        error.message ?? 'Akun Anda telah dinonaktifkan oleh Admin.',
      'account-suspended' =>
        error.message ?? 'Akun Anda sedang dalam masa suspensi.',
      'invalid-email' => 'Format email belum benar.',
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        'Email/nama pengguna atau kata sandi tidak sesuai.',
      'email-already-in-use' => 'Email ini sudah terdaftar.',
      'username-already-in-use' => 'Nama pengguna sudah dipakai.',
      'weak-password' =>
        'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat.',
      'requires-recent-login' => 'Masuk kembali sebelum mengubah email akun.',
      'network-request-failed' => 'Koneksi internet bermasalah. Coba lagi.',
      _ => error.message ?? 'Autentikasi gagal. Silakan coba lagi.',
    };
  }
  if (error is FirebaseException) {
    return 'Tidak dapat mengakses data akun. Periksa koneksi dan aturan Firebase.';
  }
  return 'Terjadi kesalahan. Silakan coba lagi.';
}