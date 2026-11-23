import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';
import 'package:hardware/core/platform/availability.dart';

/// Textos en español de la sección teórica.
abstract final class TheoryStrings {
  static const String title = 'Teoría';
  static const String openDemo = 'Abrir demo';
  static const String bestPracticesTitle = 'Tabla de buenas prácticas';
  static const String practice = 'Práctica';
  static const String description = 'Descripción';
  static const String privacyTitle = 'Resumen de normativas de privacidad';
  static const String unsupportedPrefix = 'No se puede abrir la demo: ';
}

/// Sección teórica alimentada dinámicamente por los temas de cada feature
/// (Req. 11.12, 14.11, 17.1–17.7, 17.11).
class TheoryPage extends StatefulWidget {
  const TheoryPage({
    required this.topics,
    required this.availability,
    required this.onOpenDemo,
    this.initialTopicId,
    super.key,
  });

  final List<TheoryTopic> topics;
  final Map<ComponentId, Availability> availability;
  final void Function(ComponentId id) onOpenDemo;
  final String? initialTopicId;

  @override
  State<TheoryPage> createState() => _TheoryPageState();
}

class _TheoryPageState extends State<TheoryPage> {
  late final Map<String, GlobalKey> _topicKeys = {
    for (final t in widget.topics) t.id: GlobalKey(),
  };

  final Map<String, String> _blocked = {};

  @override
  void initState() {
    super.initState();
    final id = widget.initialTopicId;
    if (id != null && _topicKeys.containsKey(id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _topicKeys[id]?.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(ctx, duration: Duration.zero);
        }
      });
    }
  }

  void _open(TheoryTopic topic) {
    final avail =
        widget.availability[topic.relatedDemo] ?? Availability.available;
    final reason = demoBlockedReason(avail);
    if (reason != null) {
      setState(() => _blocked[topic.id] = reason);
      return;
    }
    if (_blocked.containsKey(topic.id)) {
      setState(() => _blocked.remove(topic.id));
    }
    widget.onOpenDemo(topic.relatedDemo);
  }

  @override
  Widget build(BuildContext context) {
    return DsReferenceTemplate(
      title: TheoryStrings.title,
      storageKey: const PageStorageKey<String>('theory_scroll'),
      children: [
        for (final topic in widget.topics)
          _TopicCard(
            key: _topicKeys[topic.id],
            topic: topic,
            blockedMessage: _blocked[topic.id],
            onOpen: () => _open(topic),
            extra: _buildExtra(topic),
          ),
      ],
    );
  }

  Widget? _buildExtra(TheoryTopic topic) {
    if (topic.bestPractices.isNotEmpty) {
      return _BestPracticesTable(practices: topic.bestPractices);
    }
    if (topic.privacyItems.isNotEmpty) {
      return _PrivacySummary(items: topic.privacyItems);
    }
    return null;
  }
}

const TextStyle _body = TextStyle(fontSize: kMinFontSize, height: 1.4);
const TextStyle _bold = TextStyle(
  fontSize: kMinFontSize,
  fontWeight: FontWeight.bold,
);

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.onOpen,
    this.blockedMessage,
    this.extra,
    super.key,
  });

  final TheoryTopic topic;
  final VoidCallback onOpen;
  final String? blockedMessage;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return DsSectionCard(
      margin: const EdgeInsets.only(bottom: DsSpacing.lg),
      eyebrow: 'Fundamento técnico',
      title: topic.title,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DsActionButton(
            label: TheoryStrings.openDemo,
            icon: Icons.open_in_new,
            onPressed: onOpen,
          ),
          if (blockedMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: DsSpacing.sm),
              child: DsBanner(
                message: '${TheoryStrings.unsupportedPrefix}$blockedMessage',
                tone: DsTone.danger,
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(topic.summary, style: _body),
          const SizedBox(height: DsSpacing.md),
          DsCodeBlock(
            code: topic.codeSnippet,
            semanticsLabel: 'Fragmento de código de ${topic.title}',
          ),
          if (extra != null) ...[
            const SizedBox(height: DsSpacing.lg),
            extra!,
          ],
        ],
      ),
    );
  }
}

class _BestPracticesTable extends StatelessWidget {
  const _BestPracticesTable({required this.practices});

  final List<BestPractice> practices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DsSectionHeader(title: TheoryStrings.bestPracticesTitle),
        const SizedBox(height: DsSpacing.sm),
        Table(
          border: TableBorder.all(color: Theme.of(context).dividerColor),
          columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(3)},
          children: [
            const TableRow(
              children: [
                _Cell(TheoryStrings.practice, style: _bold),
                _Cell(TheoryStrings.description, style: _bold),
              ],
            ),
            for (final p in practices)
              TableRow(
                children: [
                  _Cell(p.name, style: _bold),
                  _Cell(p.description),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text, {this.style = _body});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(DsSpacing.sm),
    child: Text(text, style: style),
  );
}

class _PrivacySummary extends StatelessWidget {
  const _PrivacySummary({required this.items});

  final List<PrivacyItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const DsSectionHeader(title: TheoryStrings.privacyTitle),
        const SizedBox(height: DsSpacing.sm),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: _bold),
                Text(item.summary, style: _body),
                Text(item.relatedComponents, style: _body),
              ],
            ),
          ),
      ],
    );
  }
}
