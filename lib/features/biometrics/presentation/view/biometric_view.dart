import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/biometric_capability.dart';
import '../bloc/biometric_bloc.dart';

/// Textos en español de la demo de biometría.
abstract final class BiometricStrings {
  static const String title = 'Biometría';
  static const String loading = 'Consultando soporte biométrico…';
  static const String authenticating = 'Esperando al sistema…';
  static const String supported = 'Biometría soportada';
  static const String notSupported = 'Biometría no soportada';
  static const String enrolledPrefix = 'Tipos inscritos: ';
  static const String noneEnrolled = 'No hay biometría inscrita.';
  static const String authenticate = 'Autenticar con biometría';
  static const String authenticatePin =
      'Autenticar con PIN, patrón o contraseña';
  static const String retry = 'Reintentar';
  static const String success = 'Resultado: éxito';
  static const String failure = 'Resultado: fallo';
  static const String lockoutTemporary =
      'Biometría bloqueada temporalmente por intentos fallidos.';
  static const String lockoutPermanent =
      'Biometría bloqueada de forma permanente por intentos fallidos.';
  static const String secureEnclave =
      'La comprobación biométrica ocurre en el enclave seguro del '
      'dispositivo. La aplicación solo recibe un resultado booleano, '
      'nunca datos biométricos.';
  static const String failurePrefix = 'Error: ';

  static const Map<BiometricKind, String> kinds = {
    BiometricKind.fingerprint: 'huella',
    BiometricKind.face: 'rostro',
    BiometricKind.iris: 'iris',
    BiometricKind.strong: 'biometría fuerte',
    BiometricKind.weak: 'biometría débil',
  };
}

/// Vista de la demo de biometría (Req. 3.3, 3.5, 3.6, 3.8, 3.9, 3.10,
/// Stitch Feature 14: Bóveda TEE / Keystore).
class BiometricView extends StatelessWidget {
  const BiometricView({this.onOpenTheory, super.key});

  final VoidCallback? onOpenTheory;

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: BiometricStrings.title,
      onOpenTheory: onOpenTheory,
      body: BlocBuilder<BiometricBloc, BiometricState>(
        builder: (context, state) {
          final unlocked = state is BiometricResult && state.success;
          final probed = state is! BiometricLoading;
          final attempted = state is BiometricResult;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DsSectionCard(
                eyebrow: 'ENCLAVE SEGURO • TEE / KEYSTORE',
                title: 'Bóveda de autenticación biométrica',
                trailing: DsBadge(
                  label: unlocked ? 'Desbloqueada' : 'Protegida',
                  tone: unlocked ? DsTone.success : DsTone.info,
                  showDot: true,
                ),
                child: _StateSection(state: state),
              ),
              const SizedBox(height: 16),
              const DsBanner(
                icon: Icons.shield_outlined,
                tone: DsTone.info,
                message: BiometricStrings.secureEnclave,
              ),
              const SizedBox(height: 16),
              DsMissionChecklistCard(
                title: 'Reto Bóveda Biométrica',
                missions: [
                  DsMissionItem(
                    title: '1. Sondear capacidades del enclave',
                    subtitle: 'Consulta si el hardware soporta biometría fuerte.',
                    done: probed,
                  ),
                  DsMissionItem(
                    title: '2. Invocar prompt del sistema operativo',
                    subtitle: 'Inicia una solicitud de huella, rostro o PIN.',
                    done: attempted || state is BiometricAuthenticating,
                  ),
                  DsMissionItem(
                    title: '3. Desbloquear bóveda con éxito',
                    subtitle: 'Recibe el token booleano positivo del enclave.',
                    done: unlocked,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StateSection extends StatelessWidget {
  const _StateSection({required this.state});

  final BiometricState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BiometricBloc>();
    return switch (state) {
      BiometricLoading() => const _Status(
        icon: Icons.hourglass_empty,
        text: BiometricStrings.loading,
        busy: true,
      ),
      BiometricAuthenticating() => const _Status(
        icon: Icons.fingerprint,
        text: BiometricStrings.authenticating,
        busy: true,
      ),
      BiometricFailureState(:final failure) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Status(
            icon: Icons.error_outline,
            text: '${BiometricStrings.failurePrefix}${_failureLabel(failure)}',
            isError: true,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => bloc.add(const BiometricStarted()),
            icon: const Icon(Icons.refresh),
            label: const Text(BiometricStrings.retry),
          ),
        ],
      ),
      BiometricReady() => _Actions(
        bloc: bloc,
        canAuthenticate: (state as BiometricReady).canAuthenticate,
        header: _readyHeader(state as BiometricReady),
      ),
      BiometricResult(:final success, :final message) => _Actions(
        bloc: bloc,
        canAuthenticate: true,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Status(
              icon: success ? Icons.check_circle : Icons.cancel,
              text: success
                  ? BiometricStrings.success
                  : BiometricStrings.failure,
              isError: !success,
            ),
            if (message != null && !success) ...[
              const SizedBox(height: 8),
              Text(message),
            ],
          ],
        ),
      ),
    };
  }

  Widget _readyHeader(BiometricReady ready) {
    final enrolled = ready.capability.enrolled
        .map((k) => BiometricStrings.kinds[k] ?? k.name)
        .join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Status(
          icon: ready.capability.supported
              ? Icons.verified_user
              : Icons.gpp_bad,
          text: ready.capability.supported
              ? BiometricStrings.supported
              : BiometricStrings.notSupported,
        ),
        const SizedBox(height: 8),
        Text(
          ready.noneEnrolled
              ? BiometricStrings.noneEnrolled
              : '${BiometricStrings.enrolledPrefix}$enrolled',
        ),
        if (ready.lockout != null) ...[
          const SizedBox(height: 8),
          _Status(
            icon: Icons.lock,
            text: ready.lockout!.permanent
                ? BiometricStrings.lockoutPermanent
                : BiometricStrings.lockoutTemporary,
            isError: true,
          ),
        ],
      ],
    );
  }

  static String _failureLabel(HardwareFailure failure) {
    final type = switch (failure) {
      PermissionFailure() => 'permiso denegado',
      UnsupportedFailure() => 'no soportado',
      TimeoutFailure() => 'tiempo agotado',
      CancelledFailure() => 'cancelado',
      LockedOutFailure() => 'bloqueado',
      NotEnrolledFailure() => 'sin biometría inscrita',
      DeviceBusyFailure() => 'dispositivo ocupado',
      IoFailure() => 'error de entrada/salida',
      UnknownFailure() => 'desconocido',
    };
    return failure.message.isEmpty ? type : '$type. ${failure.message}';
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.bloc,
    required this.canAuthenticate,
    required this.header,
  });

  final BiometricBloc bloc;
  final bool canAuthenticate;
  final Widget header;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: DsSpacing.minButtonSize,
            shape: RoundedRectangleBorder(borderRadius: DsRadius.lgAll),
          ),
          onPressed: canAuthenticate
              ? () => bloc.add(const BiometricAuthRequested())
              : null,
          icon: const Icon(Icons.fingerprint),
          label: const Text(BiometricStrings.authenticate),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: DsSpacing.minButtonSize,
            shape: RoundedRectangleBorder(borderRadius: DsRadius.lgAll),
          ),
          onPressed: () =>
              bloc.add(const BiometricAuthRequested(biometricOnly: false)),
          icon: const Icon(Icons.pin),
          label: const Text(BiometricStrings.authenticatePin),
        ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({
    required this.icon,
    required this.text,
    this.isError = false,
    this.busy = false,
  });

  final IconData icon;
  final String text;
  final bool isError;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = isError ? Theme.of(context).colorScheme.error : null;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        children: [
          if (busy)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          else
            Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}
