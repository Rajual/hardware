import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/storage_service.dart';
import '../../../widgets/demo_scaffold.dart';
import '../bloc/storage_bloc.dart';

/// Textos en español de la demo de almacenamiento.
abstract final class StorageStrings {
  static const String title = 'Almacenamiento';
  static const String textLabel = 'Texto (1 a 1000 caracteres)';
  static const String documents = 'Documentos';
  static const String temporary = 'Temporal';
  static const String location = 'Directorio';
  static const String save = 'Guardar';
  static const String read = 'Leer';
  static const String content = 'Contenido del archivo';
}

/// Página de la demo de almacenamiento (Req. 10.4-10.9).
class StorageDemoPage extends StatelessWidget {
  const StorageDemoPage({
    required this.serviceFor,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final StorageService Function(StorageLocation) serviceFor;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StorageBloc>(
      create: (_) => StorageBloc(serviceFor: serviceFor),
      child: StorageView(onOpenTheory: onOpenTheory, onBack: onBack),
    );
  }
}

class StorageView extends StatefulWidget {
  const StorageView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<StorageView> createState() => _StorageViewState();
}

class _StorageViewState extends State<StorageView> {
  // El controlador conserva el texto escrito ante cualquier error (Req. 10.5).
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StorageBloc, StorageState>(
      builder: (context, state) {
        final bloc = context.read<StorageBloc>();
        final scheme = Theme.of(context).colorScheme;
        return DemoScaffold(
          title: StorageStrings.title,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                StorageStrings.location,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SegmentedButton<StorageLocation>(
                segments: const [
                  ButtonSegment(
                    value: StorageLocation.documents,
                    label: Text(StorageStrings.documents),
                  ),
                  ButtonSegment(
                    value: StorageLocation.temporary,
                    label: Text(StorageStrings.temporary),
                  ),
                ],
                selected: {state.location},
                onSelectionChanged: (s) =>
                    bloc.add(StorageLocationChanged(s.first)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: StorageStrings.textLabel,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: state.busy
                        ? null
                        : () =>
                              bloc.add(StorageSaveRequested(_controller.text)),
                    icon: const Icon(Icons.save),
                    label: const Text(StorageStrings.save),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: state.busy
                        ? null
                        : () => bloc.add(const StorageReadRequested()),
                    icon: const Icon(Icons.folder_open),
                    label: const Text(StorageStrings.read),
                  ),
                ],
              ),
              if (state.message != null)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(12),
                    color: state.isError
                        ? scheme.errorContainer
                        : scheme.secondaryContainer,
                    child: Text(
                      state.message!,
                      style: TextStyle(
                        color: state.isError
                            ? scheme.onErrorContainer
                            : scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ),
              if (state.content != null) ...[
                const SizedBox(height: 16),
                Text(
                  StorageStrings.content,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SelectableText(state.content!),
              ],
            ],
          ),
        );
      },
    );
  }
}
