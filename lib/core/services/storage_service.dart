import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Wraps Firebase Storage for the one real upload flow this app currently
/// needs: a profile photo. `firebase_storage` has been a listed dependency
/// since the start, and `firebase/storage.rules` already has a
/// `schools/{schoolId}/avatars/{userId}/{fileName}` path carved out for
/// exactly this — but nothing in the app ever actually called it. This
/// fills that gap.
///
/// Demo mode / no Firebase project configured yet → every method here is a
/// no-op returning null, exactly like the rest of this app's demo/real
/// split; callers should check [isAvailable] before offering the upload UI
/// at all (there's no point showing a picker that can't go anywhere).
class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  final ImagePicker _picker = ImagePicker();

  bool get isAvailable => Firebase.apps.isNotEmpty;

  /// Opens the OS image picker (gallery) and returns whatever was picked,
  /// with no upload — just the local file. Split out from
  /// [pickAndUploadAvatar] for forms that *create* a person (Add Student,
  /// Add Teacher, Add Staff, Add Parent): those need to let the admin pick
  /// a photo before the new person's uid exists, since the Storage path and
  /// the `users/{userId}` doc this class writes to are both keyed by uid.
  /// The caller holds onto the returned [XFile] and uploads it afterwards,
  /// once [CloudFunctionsService.createSchoolUser] has returned a real uid,
  /// via [uploadAvatarFile]. Returns null if the user cancelled — callers
  /// should treat that as "no photo", not an error; the photo is optional.
  Future<XFile?> pickImage() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
  }

  /// Uploads an already-picked [file] to
  /// `schools/{schoolId}/avatars/{userId}/avatar.jpg` and returns its public
  /// download URL, merging it onto `users/{userId}` as `photoUrl` along the
  /// way. Returns null if Firebase isn't configured or the upload failed —
  /// callers should treat that the same as "no photo was set", since the
  /// photo is always optional and never blocks creating the person's record.
  Future<String?> uploadAvatarFile({
    required String schoolId,
    required String userId,
    required XFile file,
  }) async {
    if (!isAvailable) return null;

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('schools')
          .child(schoolId)
          .child('avatars')
          .child(userId)
          .child('avatar.jpg');

      if (kIsWeb) {
        await ref.putData(
          await file.readAsBytes(),
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        await ref.putFile(
          File(file.path),
          SettableMetadata(contentType: 'image/jpeg'),
        );
      }

      final url = await ref.getDownloadURL();

      // Persist straight onto the user's own doc — the same lightweight
      // pattern NotificationService uses for fcmTokens, rather than
      // threading a new method through AuthRepository/AuthRemoteDataSource
      // for a single field.
      await FirebaseFirestore.instance.collection('users').doc(userId).set(
        {'photoUrl': url},
        SetOptions(merge: true),
      );

      return url;
    } catch (e) {
      debugPrint('StorageService: avatar upload failed — $e');
      return null;
    }
  }

  /// Opens the OS image picker (gallery) and, if the person picks a photo,
  /// uploads it to `schools/{schoolId}/avatars/{userId}/avatar.jpg` and
  /// returns its public download URL. Returns null if the user cancelled,
  /// Firebase isn't configured, or the upload failed. Used by the "change my
  /// own photo" flow, where [userId] already exists; see [pickImage] +
  /// [uploadAvatarFile] for the create-a-new-person flows, where it doesn't.
  Future<String?> pickAndUploadAvatar({
    required String schoolId,
    required String userId,
  }) async {
    if (!isAvailable) return null;
    final picked = await pickImage();
    if (picked == null) return null;
    return uploadAvatarFile(schoolId: schoolId, userId: userId, file: picked);
  }

  /// Opens the OS image picker and, if a photo is picked, uploads it to
  /// `schools/{schoolId}/logo/logo.jpg` and returns its download URL. Used
  /// only by the Super Admin panel when branding a school. Returns null on
  /// cancel, when Firebase isn't configured, or on upload failure — the
  /// caller falls back to letting the admin paste a logo URL instead.
  Future<String?> pickAndUploadSchoolLogo({required String schoolId}) async {
    if (!isAvailable) return null;

    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 90,
    );
    if (picked == null) return null;

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('schools')
          .child(schoolId)
          .child('logo')
          .child('logo.jpg');

      if (kIsWeb) {
        await ref.putData(
          await picked.readAsBytes(),
          SettableMetadata(contentType: 'image/jpeg'),
        );
      } else {
        await ref.putFile(
          File(picked.path),
          SettableMetadata(contentType: 'image/jpeg'),
        );
      }

      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('StorageService: school logo upload failed — $e');
      return null;
    }
  }
}
