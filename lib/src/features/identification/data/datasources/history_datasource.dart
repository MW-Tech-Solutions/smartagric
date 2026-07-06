import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/scan_history_model.dart';

class HistoryDatasource {
  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/scan_history.json');
  }

  Future<List<ScanHistoryModel>> getHistory() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) {
        return [];
      }
      final contents = await file.readAsString();
      final List<dynamic> jsonList = json.decode(contents) as List<dynamic>;
      return jsonList
          .map((jsonItem) => ScanHistoryModel.fromJson(jsonItem as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error reading history: $e');
      return [];
    }
  }

  Future<void> saveScan(ScanHistoryModel scan) async {
    try {
      final file = await _localFile;
      final currentHistory = await getHistory();
      // Insert at the beginning of the list to display newest first
      currentHistory.insert(0, scan);
      final jsonString = json.encode(currentHistory.map((item) => item.toJson()).toList());
      await file.writeAsString(jsonString);
    } catch (e) {
      print('Error saving scan to history: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error clearing history: $e');
    }
  }
}
