import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/availability.dart';
import '../../domain/entities/component_id.dart';
import '../../domain/entities/theory_topic.dart';
import '../../domain/rules/card_rules.dart';
import 'theory_content.dart';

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

/// Sección teórica (Req. 11.12, 14.11, 17.1–17.7, 17.11).
///
/// - Muestra los ocho temas con resumen, fragmento de código y enlace a la
///   demo relacionada.
/// - Si la demo no está soportada, se mantiene en el tema y muestra el motivo
///   (Req. 17.4).
/// - [initialTopicId] desplaza la vista al tema indicado (Req. 17.6). Como la
///   página se apila sobre la demo, el estado de ésta se conserva al volver.
class TheoryPage extends StatefulWidget {
  const TheoryPage({
    required this.availability,
    required this.onOpenDemo,
    this.initialTopicId,
    super.key,
  });

  /// Disponibilidad resuelta de cada componente. Si falta, se asume
  /// disponible.
  final Map<ComponentId, Availability> availability;

  /// Abre la demo relacionada (debe completarse en menos de 1 s).
  final void Function(ComponentId id) onOpenDemo;

  final String? initialTopicId;

  @override
  State<TheoryPage> createState() => _TheoryPageState();
}

class _TheoryPageState extends State<TheoryPage> {
  final Map<String, GlobalKey> _topicKeys = {
    for (final t in theoryTopics) t.id: GlobalKey(),
  };

  /// Mensaje de "no soportado" por tema; el usuario permanece en el tema.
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
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(Navigator.of(context).maybePop()),
      },
      child: Focus(
        autofocus: true,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: _buildScaffold(),
        ),
      ),
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          TheoryStrings.title,
          style: TextStyle(fontSize: kMinFontSize),
        ),
      ),
      body: SingleChildScrollView(
        key: const PageStorageKey<String>('theory_scroll'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final topic in theoryTopics)
              _TopicCard(
                key: _topicKeys[topic.id],
                topic: topic,
                blockedMessage: _blocked[topic.id],
                onOpen: () => _open(topic),
                extra: switch (topic.id) {
                  'best_practices' => const _BestPracticesTable(),
                  'privacy' => const _PrivacySummary(),
                  _ => null,
                },
              ),
          ],
        ),
      ),
    );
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
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                topic.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(topic.summary, style: _body),
            const SizedBox(height: 12),
            Semantics(
              label: 'Fragmento de código de ${topic.title}',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SelectableText(
                    topic.codeSnippet,
                    style: const TextStyle(
                      fontSize: kMinFontSize,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ),
            if (extra != null) ...[const SizedBox(height: 16), extra!],
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: FilledButton.icon(
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new),
                label: const Text(
                  TheoryStrings.openDemo,
                  style: TextStyle(fontSize: kMinFontSize),
                ),
              ),
            ),
            if (blockedMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '${TheoryStrings.unsupportedPrefix}$blockedMessage',
                    style: _body.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BestPracticesTable extends StatelessWidget {
  const _BestPracticesTable();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: const Text(TheoryStrings.bestPracticesTitle, style: _bold),
        ),
        const SizedBox(height: 8),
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
            for (final p in bestPractices)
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
    padding: const EdgeInsets.all(8),
    child: Text(text, style: style),
  );
}

class _PrivacySummary extends StatelessWidget {
  const _PrivacySummary();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: const Text(TheoryStrings.privacyTitle, style: _bold),
        ),
        const SizedBox(height: 8),
        for (final item in privacySummaries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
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
