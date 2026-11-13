import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/permission_gateway.dart';
import '../../../permissions/permission_flow_gate.dart';
import '../../../widgets/demo_scaffold.dart';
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

/// Vista de la demo NFC (Req. 8.11–8.14, 8.16).
class NfcView extends StatelessWidget {
  const NfcView({
    required this.createBloc,
    required this.permissionGateway,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  /// `BlocProvider` cierra el bloc al salir y con ello la sesión NFC en
  /// < 500 ms (Req. 8.16).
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
                  onPressed: blocked || state.busy
                      ? null
                      : () => bloc.add(const NfcReadRequested()),
                  child: const Text(NfcStrings.read),
                ),
                FilledButton(
                  onPressed: blocked || state.busy
                      ? null
                      : () => bloc.add(const NfcWriteRequested()),
                  child: const Text(NfcStrings.write),
                ),
                OutlinedButton(
                  onPressed: state.busy
                      ? () => bloc.add(const NfcCancelRequested())
                      : null,
                  child: const Text(NfcStrings.cancel),
                ),
              ],
            ),
            if (state.busy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(NfcStrings.waiting),
              ),
            if (state.writeSucceeded)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(NfcStrings.writeOk),
              ),
            if (state.failure != null) _Notice(text: state.failure!.message),
            if (state.tag != null) ...[
              const SizedBox(height: 12),
              Text('${NfcStrings.technology}: ${state.tag!.technology}'),
              const SizedBox(height: 8),
              Text(
                NfcStrings.records,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (state.tag!.records.isEmpty)
                const Text(NfcStrings.noRecords)
              else
                for (final r in state.tag!.records) Text(r),
            ],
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
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: scheme.onSecondaryContainer)),
            ?action,
          ],
        ),
      ),
    );
  }
}
