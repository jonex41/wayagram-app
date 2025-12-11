import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class WayaSecureStorageService {
  final FlutterSecureStorage storage = FlutterSecureStorage();

  Future<void> write<T>({required String key, required T value}) async {
    try {
      await storage.write(key: key, value: value.toString());
    } on PlatformException catch (e) {
      // Handle the case where item already exists in keychain (-25299)
      if (e.code == '-25299' || e.message?.contains('already exists') == true) {
        // Delete the existing item and write the new one
        await storage.delete(key: key);
        await storage.write(key: key, value: value.toString());
      } else {
        // Re-throw other platform exceptions
        rethrow;
      }
    }
  }

  Future<String?> read<T>({required String key}) async {
    return await storage.read(key: key);
  }

  Future<void> delete({required String key}) async {
    await storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await storage.deleteAll();
  }

  Future<dynamic> readAll({required Map<String, String> values}) async {
    Map<String, String> allValues = await storage.readAll();
    values.addAll(allValues);
  }
}
