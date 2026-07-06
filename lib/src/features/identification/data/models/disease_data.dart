class DiseaseData {
  static const Map<String, String> treatments = {
    'Apple Scab': 'Apply fungicides like captan or sulfur. Remove fallen leaves to reduce overwintering spores.',
    'Apple Black Rot': 'Prune out dead or infected branches. Apply fungicides during the growing season.',
    'Cedar Apple Rust': 'Remove nearby cedar trees if possible. Use rust-resistant apple varieties or fungicides.',
    'Potato Early blight': 'Ensure proper crop rotation. Apply copper-based fungicides and avoid overhead irrigation.',
    'Tomato Late blight': 'Destroy infected plants immediately. Use resistant varieties and apply preventative fungicides.',
    'Tomato Bacterial spot': 'Use pathogen-free seeds. Apply copper sprays and avoid working with wet plants.',
    'Healthy': 'Your plant looks healthy! Keep up the good work with regular watering and nutrition.',
    'default': 'Consult a local agronomist. Ensure proper hydration and nutrition for the plant.'
  };

  static String cleanLabel(String label) {
    var cleaned = label.replaceAll('\r', '').trim();
    if (cleaned.toLowerCase().endsWith('healthy')) {
      return 'Healthy';
    }
    cleaned = cleaned.replaceAll('___', ' ').replaceAll('_', ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    // Capitalize words
    return cleaned.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  static String getTreatment(String diseaseName) {
    final cleaned = cleanLabel(diseaseName).toLowerCase();
    for (final key in treatments.keys) {
      if (key.toLowerCase() == cleaned) {
        return treatments[key]!;
      }
    }
    return treatments['default']!;
  }
}
