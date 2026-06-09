class ScanRecord {
  final String id;
  final String userEmail;
  final DateTime timestamp;
  final bool hasTumor;
  final double confidence;
  final String report;
  final int detectionCount;
  final String? visualizationPath;
  final String? originalImagePath;
  final String? thumbnailBase64;

  ScanRecord({
    required this.id,
    required this.userEmail,
    required this.timestamp,
    required this.hasTumor,
    required this.confidence,
    required this.report,
    this.detectionCount = 0,
    this.visualizationPath,
    this.originalImagePath,
    this.thumbnailBase64,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userEmail': userEmail,
    'timestamp': timestamp.toIso8601String(),
    'hasTumor': hasTumor,
    'confidence': confidence,
    'report': report,
    'detectionCount': detectionCount,
    'visualizationPath': visualizationPath,
    'originalImagePath': originalImagePath,
    'thumbnailBase64': thumbnailBase64,
  };

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
    id: json['id'],
    userEmail: json['userEmail'],
    timestamp: DateTime.parse(json['timestamp']),
    hasTumor: json['hasTumor'],
    confidence: (json['confidence'] as num).toDouble(),
    report: json['report'],
    detectionCount: json['detectionCount'] ?? 0,
    visualizationPath: json['visualizationPath'],
    originalImagePath: json['originalImagePath'],
    thumbnailBase64: json['thumbnailBase64'],
  );
}