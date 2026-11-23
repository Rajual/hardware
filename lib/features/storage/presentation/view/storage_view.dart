import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../../domain/storage_service.dart';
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

/// Página de la demo de almacenamiento (Req. 10.4-10.9, Stitch Feature 16).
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
  final TextEditingController _controller = TextEditingController();
  bool _switchedDirectory = false;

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
        final savedOk = state.message != null && !state.isError;
        final readOk = state.content != null && state.content!.isNotEmpty;

        return DsActionDemoTemplate(
          title: StorageStrings.title,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: ListView(
            padding: DsSpacing.pagePadding,
            children: [
              DsSectionCard(
                eyebrow: 'SISTEMA DE ARCHIVOS • SANDBOX',
                title: StorageStrings.location,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                      onSelectionChanged: (s) {
                        setState(() => _switchedDirectory = true);
                        bloc.add(StorageLocationChanged(s.first));
                      },
                    ),
                    const SizedBox(height: DsSpacing.lg),
                    TextField(
                      controller: _controller,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: StorageStrings.textLabel,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: DsSpacing.md),
                    Wrap(
                      spacing: DsSpacing.md,
                      runSpacing: DsSpacing.md,
                      children: [
                        DsActionButton(
                          label: StorageStrings.save,
                          icon: Icons.save,
                          loading: state.busy,
                          onPressed: () =>
                              bloc.add(StorageSaveRequested(_controller.text)),
                        ),
                        DsActionButton(
                          label: StorageStrings.read,
                          icon: Icons.folder_open,
                          variant: DsButtonVariant.secondary,
                          onPressed: state.busy
                              ? null
                              : () => bloc.add(const StorageReadRequested()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (state.message != null)
                Padding(
                  padding: const EdgeInsets.only(top: DsSpacing.md),
                  child: DsBanner(
                    message: state.message!,
                    tone: state.isError ? DsTone.danger : DsTone.info,
                  ),
                ),
              if (state.content != null) ...[
                const SizedBox(height: DsSpacing.lg),
                DsSectionCard(
                  eyebrow: 'INSPECTOR DE BLOQUES',
                  title: StorageStrings.content,
                  trailing: DsBadge(
                    label: '${state.content!.length} chars',
                    tone: DsTone.success,
                  ),
                  child: SelectableText(state.content!),
                ),
              ],
              const SizedBox(height: DsSpacing.lg),
              DsMissionChecklistCard(
                title: 'Reto Ciclo de Persistencia',
                missions: [
                  DsMissionItem(
                    title: '1. Escribir archivo en sandbox',
                    subtitle: 'Guarda un texto válido de 1 a 1000 caracteres.',
                    done: savedOk || readOk,
                  ),
                  DsMissionItem(
                    title: '2. Leer y verificar integridad',
                    subtitle: 'Recupera el contenido almacenado en disco.',
                    done: readOk,
                  ),
                  DsMissionItem(
                    title: '3. Explorar partición Temporal / Documentos',
                    subtitle: 'Alterna entre los directorios del sandbox.',
                    done: _switchedDirectory,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
