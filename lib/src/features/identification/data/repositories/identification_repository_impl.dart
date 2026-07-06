import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../domain/entities/disease_info.dart';
import '../../domain/repositories/identification_repository.dart';
import '../datasources/tflite_datasource.dart';
import '../datasources/history_datasource.dart';
import '../datasources/settings_datasource.dart';
import '../datasources/pending_scans_datasource.dart';
import '../datasources/gemini_datasource.dart';
import '../models/disease_data.dart';
import '../models/scan_history_model.dart';

class IdentificationRepositoryImpl implements IdentificationRepository {
  final TFLiteDatasource datasource;
  final HistoryDatasource historyDatasource;
  final SettingsDatasource settingsDatasource;
  final PendingScansDatasource pendingScansDatasource;
  final GeminiDatasource geminiDatasource;

  IdentificationRepositoryImpl(
    this.datasource,
    this.historyDatasource,
    this.settingsDatasource,
    this.pendingScansDatasource,
    this.geminiDatasource,
  );

  @override
  Future<void> initialize() async {
    await datasource.init();
  }

  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup('google.com').timeout(
        const Duration(seconds: 4),
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<DiseaseInfo> identifyDisease(File image) async {
    final apiKey = await settingsDatasource.getApiKey();
    final isOnline = await _isOnline();

    if (apiKey != null && apiKey.isNotEmpty && isOnline) {
      try {
        final geminiResult = await geminiDatasource.identifyDiseaseWithGemini(image, apiKey);
        final label = geminiResult['label'] as String;
        final treatment = geminiResult['treatment'] as String;
        final confidence = geminiResult['confidence'] as double;

        final info = DiseaseInfo(
          name: label,
          treatment: treatment,
          confidence: confidence,
        );

        // Save to history (unless it's not a plant)
        if (label != 'Not a Plant') {
          await _saveToHistory(image, info);
        }

        return info;
      } catch (e) {
        print('Gemini identification failed, falling back to offline: $e');
        // Fall back to offline model if Gemini fails (e.g. invalid API key)
      }
    }

    // Offline TFLite fallback
    final result = await datasource.predict(image);
    final label = result['label'] as String;
    final confidence = result['confidence'] as double;

    if (confidence < 0.60) {
      return const DiseaseInfo(
        name: 'Plant / Disease Not Recognized',
        treatment: 'We could not confidently identify the plant or disease using the offline model. '
            'Please ensure the plant is well-lit and aligned inside the frame, or configure Gemini '
            'API key to perform a high-accuracy search online.',
        confidence: 0.0,
      );
    }

    final cleanName = DiseaseData.cleanLabel(label);
    final info = DiseaseInfo(
      name: cleanName,
      treatment: DiseaseData.getTreatment(label),
      confidence: confidence,
    );

    await _saveToHistory(image, info);
    return info;
  }

  Future<void> _saveToHistory(File image, DiseaseInfo info) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = p.basename(image.path);
      final persistedImage = await image.copy('${appDir.path}/$fileName');

      final scanItem = ScanHistoryModel(
        diseaseName: info.name,
        treatment: info.treatment,
        confidence: info.confidence,
        imagePath: persistedImage.path,
        timestamp: DateTime.now(),
      );
      await historyDatasource.saveScan(scanItem);
    } catch (e) {
      print('Failed to save to scan history: $e');
    }
  }

  @override
  Future<List<ScanHistoryModel>> getScanHistory() async {
    return await historyDatasource.getHistory();
  }

  @override
  Future<void> clearScanHistory() async {
    await historyDatasource.clearHistory();
  }

  @override
  Future<void> saveApiKey(String key) async {
    await settingsDatasource.saveApiKey(key);
  }

  @override
  Future<String?> getApiKey() async {
    return await settingsDatasource.getApiKey();
  }

  @override
  Future<List<String>> getPendingScans() async {
    return await pendingScansDatasource.getPendingScans();
  }

  @override
  Future<void> savePendingScan(File file) async {
    // Copy the file to a permanent directory first so it doesn't get cleared from temp directory
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = 'pending_${p.basename(file.path)}';
    final persistedFile = await file.copy('${appDir.path}/$fileName');
    await pendingScansDatasource.addPendingScan(persistedFile.path);
  }

  @override
  Future<void> deletePendingScan(String path) async {
    await pendingScansDatasource.removePendingScan(path);
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Failed to delete pending scan image file: $e');
    }
  }
}
