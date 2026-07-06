import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class SettingsDatasource {
  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/settings.json');
  }

  Future<String?> getApiKey() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) {
        return null;
      }
      final contents = await file.readAsString();
      final data = json.decode(contents) as Map<String, dynamic>;
      return data['gemini_api_key'] as String?;
    } catch (e) {
      print('Error reading API Key: $e');
      return null;
    }
  }

  Future<void> saveApiKey(String key) async {
    try {
      final file = await _localFile;
      Map<String, dynamic> data = {};
      if (await file.exists()) {
        final contents = await file.readAsString();
        data = json.decode(contents) as Map<String, dynamic>;
      }
      data['gemini_api_key'] = key;
      await file.writeAsString(json.encode(data));
    } catch (e) {
      print('Error saving API Key: $e');
    }
  }
}
