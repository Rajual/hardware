import 'package:hardware/core/feature/component_id.dart';

/// Fila de la tabla de buenas prácticas (Req. 17.7).
class BestPractice {
  const BestPractice(this.name, this.description);
  final String name;
  final String description;
}

/// Normativa o política de privacidad y su relación con los componentes
/// (Req. 14.11).
class PrivacyItem {
  const PrivacyItem(this.name, this.summary, this.relatedComponents);
  final String name;
  final String summary;
  final String relatedComponents;
}

class TheoryTopic {
  const TheoryTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.codeSnippet,
    required this.relatedDemo,
    this.bestPractices = const [],
    this.privacyItems = const [],
  });

  final String id;
  final String title;
  final String summary;
  final String codeSnippet;
  final ComponentId relatedDemo;
  final List<BestPractice> bestPractices;
  final List<PrivacyItem> privacyItems;
}
