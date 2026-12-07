import 'dart:io';

import 'package:auth_flow_app/core/network/supabase/storage_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageClientImpl implements StorageClient {
  final SupabaseStorageClient supabaseStorageClient;
  StorageClientImpl(this.supabaseStorageClient);
  @override
  Future<String> uploadFile({
    required String bucketName,
    required String filePath,
    required File file,
    required FileOptions fileOptions,
  }) async {
    return await supabaseStorageClient.from(bucketName).upload(filePath, file, fileOptions: fileOptions);
  }

  @override
  String getPublicUrl({required String bucketName, required String filePath}) {
    return supabaseStorageClient.from(bucketName).getPublicUrl(filePath);
  }
}
