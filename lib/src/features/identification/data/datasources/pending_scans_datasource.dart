import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class PendingScansDatasource {
  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/pending_scans.json');
  }

  Future<List<String>> getPendingScans() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) {
        return [];
      }
      final contents = await file.readAsString();
      final List<dynamic> list = json.decode(contents) as List<dynamic>;
      return list.cast<String>();
    } catch (e) {
      print('Error reading pending scans: $e');
      return [];
    }
  }

  Future<void> addPendingScan(String filePath) async {
    try {
      final file = await _localFile;
      final currentList = await getPendingScans();
      if (!currentList.contains(filePath)) {
        currentList.add(filePath);
        await file.writeAsString(json.encode(currentList));
      }
    } catch (e) {
      print('Error adding pending scan: $e');
    }
  }

  Future<void> removePendingScan(String filePath) async {
    try {
      final file = await _localFile;
      final currentList = await getPendingScans();
      if (currentList.contains(filePath)) {
        currentList.remove(filePath);
        await file.writeAsString(json.encode(currentList));
      }
    } catch (e) {
      print('Error removing pending scan: $e');
    }
  }

  Future<void> clearPendingScans() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error clearing pending scans: $e');
    }
  }
}
