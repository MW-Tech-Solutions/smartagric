import 'dart:io';
import '../entities/disease_info.dart';
import '../../data/models/scan_history_model.dart';

abstract class IdentificationRepository {
  Future<void> initialize();
  Future<DiseaseInfo> identifyDisease(File image);
  Future<List<ScanHistoryModel>> getScanHistory();
  Future<void> clearScanHistory();
  Future<void> saveApiKey(String key);
  Future<String?> getApiKey();
  Future<List<String>> getPendingScans();
  Future<void> savePendingScan(File file);
  Future<void> deletePendingScan(String path);
}
