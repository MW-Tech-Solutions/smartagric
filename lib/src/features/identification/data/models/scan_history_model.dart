class ScanHistoryModel {
  final String diseaseName;
  final String treatment;
  final double confidence;
  final String imagePath;
  final DateTime timestamp;

  ScanHistoryModel({
    required this.diseaseName,
    required this.treatment,
    required this.confidence,
    required this.imagePath,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'diseaseName': diseaseName,
    'treatment': treatment,
    'confidence': confidence,
    'imagePath': imagePath,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ScanHistoryModel.fromJson(Map<String, dynamic> json) => ScanHistoryModel(
    diseaseName: json['diseaseName'] as String,
    treatment: json['treatment'] as String,
    confidence: (json['confidence'] as num).toDouble(),
    imagePath: json['imagePath'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}
