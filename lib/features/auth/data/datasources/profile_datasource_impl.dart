import 'package:auth_flow_app/core/error/exceptions.dart';
import 'package:auth_flow_app/core/network/supabase/auth_client.dart';
import 'package:auth_flow_app/core/network/supabase/storage_client.dart';
import 'package:auth_flow_app/features/auth/data/datasources/profile_datasource.dart';
import 'package:auth_flow_app/features/auth/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;
import 'dart:io';

class ProfileDataSourceImpl implements ProfileDataSource {
  final AuthClient _authClient;
  final StorageClient _storageClient;

  ProfileDataSourceImpl(this._authClient, this._storageClient);

  @override
  Future<UserModel> updateProfile({String? displayName, String? photoUrl}) async {
    try {
      final currentMetaData = _authClient.currentUser?.userMetadata;
      final updatedMetaData = {
        ...currentMetaData ?? {},
        if (displayName != null) ...{'display_name': displayName, 'name': displayName, 'full_name': displayName},
        if (photoUrl != null) ...{'photo_url': photoUrl, 'avatar_url': photoUrl},
      };
      final response = await _authClient.updateUser(UserAttributes(data: updatedMetaData));
      if (response.user == null) {
        throw ServerException('Failed to update profile');
      }
      return UserModel.fromSupabaseUser(response.user!);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to update profile: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadProfilePicture({required String filePath}) async {
    try {
      final userId = _authClient.currentUser?.id;
      final fileExtension = filePath.split('.').last;
      final storagePath = '$userId/avatar.$fileExtension';

      await _storageClient.uploadFile(
        bucketName: 'avatars',
        filePath: storagePath,
        file: File(filePath),
        fileOptions: const FileOptions(upsert: true),
      );

      final baseUrl = _storageClient.getPublicUrl(bucketName: 'avatars', filePath: storagePath);
      final cacheBustedUrl = '$baseUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      await updateProfile(photoUrl: cacheBustedUrl);
      return cacheBustedUrl;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to upload profile picture: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _authClient.deleteAccount();
    } on AuthException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to delete account: ${e.toString()}');
    }
  }
}
