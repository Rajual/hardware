import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';

import '../bloc/nfc_bloc.dart';

/// Textos en español de la demo NFC.
abstract final class NfcStrings {
  static const String title = 'NFC';
  static const String reason =
      'La demo NFC necesita usar el lector NFC para leer y escribir etiquetas.';
  static const String read = 'Leer etiqueta';
  static const String write = 'Escribir texto';
  static const String cancel = 'Cancelar';
  static const String textLabel = 'Texto a escribir (1–500 caracteres)';
  static const String waiting = 'Acerca una etiqueta NFC (máximo 30 s)…';
  static const String disabled =
      'El NFC está desactivado en el dispositivo. Actívalo desde los ajustes.';
  static const String unsupported = 'Este dispositivo no soporta NFC.';
  static const String openSettings = 'Abrir ajustes';
  static const String writeOk = 'Texto escrito correctamente en la etiqueta.';
  static const String technology = 'Tecnología';
  static const String records = 'Registros NDEF';
  static const String noRecords = 'La etiqueta no contiene registros NDEF.';
}

/// Vista de la demo NFC (Req. 8.11–8.14, 8.16, Stitch Feature 10).
class NfcView extends StatelessWidget {
  const NfcView({
    required this.createBloc,
    required this.permissionGateway,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final NfcBloc Function() createBloc;
  final PermissionGateway permissionGateway;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NfcBloc>(
      create: (_) => createBloc(),
      child: BlocBuilder<NfcBloc, NfcState>(
        buildWhen: (a, b) => a.busy != b.busy,
        builder: (context, state) => DemoScaffold(
          title: NfcStrings.title,
          subscriptionActive: state.busy,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: PermissionFlowGate(
            gateway: permissionGateway,
            permission: AppPermission.nfc,
            reason: NfcStrings.reason,
            onReturnToMenu: onBack,
            builder: (context, _) =>
                _NfcContent(permissionGateway: permissionGateway),
          ),
        ),
      ),
    );
  }
}

class _NfcContent extends StatefulWidget {
  const _NfcContent({required this.permissionGateway});

  final PermissionGateway permissionGateway;

  @override
  State<_NfcContent> createState() => _NfcContentState();
}

class _NfcContentState extends State<_NfcContent> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<NfcBloc>();
    _controller = TextEditingController(text: bloc.state.text);
    bloc.add(const NfcStarted());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NfcBloc, NfcState>(
      builder: (context, state) {
        final bloc = context.read<NfcBloc>();
        final unavailable = state.available == false;
        final blocked = unavailable || state.disabled;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (unavailable)
              const _Notice(text: NfcStrings.unsupported)
            else if (state.disabled)
              _Notice(
                text: NfcStrings.disabled,
                action: TextButton(
                  onPressed: widget.permissionGateway.openSettings,
                  child: const Text(NfcStrings.openSettings),
                ),
              ),
            DsSectionCard(
              eyebrow: 'CAMPO INDUCTIVO • 13.56 MHZ',
              title: 'Transceptor NFC / NDEF',
              trailing: DsBadge(
                label: state.busy ? 'Campo RF Activo' : 'En reposo',
                tone: state.busy ? DsTone.info : DsTone.neutral,
                showDot: true,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _controller,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: NfcStrings.textLabel,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => bloc.add(NfcTextChanged(v)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: DsSpacing.minButtonSize,
                          shape: RoundedRectangleBorder(
                            borderRadius: DsRadius.lgAll,
                          ),
                        ),
                        onPressed: blocked || state.busy
                            ? null
                            : () => bloc.add(const NfcReadRequested()),
                        child: const Text(NfcStrings.read),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: DsSpacing.minButtonSize,
                          shape: RoundedRectangleBorder(
                            borderRadius: DsRadius.lgAll,
                          ),
                        ),
                        onPressed: blocked || state.busy
                            ? null
                            : () => bloc.add(const NfcWriteRequested()),
                        child: const Text(NfcStrings.write),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: DsSpacing.minButtonSize,
                          shape: RoundedRectangleBorder(
                            borderRadius: DsRadius.lgAll,
                          ),
                        ),
                        onPressed: state.busy
                            ? () => bloc.add(const NfcCancelRequested())
                            : null,
                        child: const Text(NfcStrings.cancel),
                      ),
                    ],
                  ),
                  if (state.busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(NfcStrings.waiting),
                    ),
                  if (state.writeSucceeded)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(NfcStrings.writeOk),
                    ),
                ],
              ),
            ),
            if (state.failure != null) _Notice(text: state.failure!.message),
            if (state.tag != null) ...[
              const SizedBox(height: 12),
              DsSectionCard(
                eyebrow: 'ETIQUETA DECODIFICADA',
                title: NfcStrings.records,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${NfcStrings.technology}: ${state.tag!.technology}'),
                    const SizedBox(height: 8),
                    if (state.tag!.records.isEmpty)
                      const Text(NfcStrings.noRecords)
                    else
                      for (final r in state.tag!.records) Text(r),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            DsMissionChecklistCard(
              title: 'Reto Laboratorio NDEF',
              missions: [
                DsMissionItem(
                  title: '1. Activar campo de lectura/escritura',
                  subtitle: 'Inicia una sesión de acoplamiento inductivo.',
                  done: state.busy || state.tag != null || state.writeSucceeded,
                ),
                DsMissionItem(
                  title: '2. Decodificar etiqueta NFC',
                  subtitle: 'Lee la tecnología y registros NDEF de una tarjeta.',
                  done: state.tag != null,
                ),
                DsMissionItem(
                  title: '3. Grabar payload de texto NDEF',
                  subtitle: 'Escribe un mensaje válido de 1 a 500 caracteres.',
                  done: state.writeSucceeded,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.sm),
      child: DsBanner(
        message: text,
        tone: DsTone.warning,
        actions: [if (action != null) action!],
      ),
    );
  }
}
