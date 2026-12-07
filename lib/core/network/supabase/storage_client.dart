import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

abstract class StorageClient {
  Future<String> uploadFile({
    required String bucketName,
    required String filePath,
    required File file,
    required FileOptions fileOptions,
  });
  String getPublicUrl({required String bucketName, required String filePath});
}
