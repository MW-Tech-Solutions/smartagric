import 'package:equatable/equatable.dart';

class DiseaseInfo extends Equatable {
  final String name;
  final String treatment;
  final double confidence;

  const DiseaseInfo({
    required this.name,
    required this.treatment,
    required this.confidence,
  });

  @override
  List<Object?> get props => [name, treatment, confidence];
}
