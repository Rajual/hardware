import 'component_id.dart';

class TheoryTopic {
  const TheoryTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.codeSnippet,
    required this.relatedDemo,
  });

  final String id;
  final String title;
  final String summary;
  final String codeSnippet;
  final ComponentId relatedDemo;
}
