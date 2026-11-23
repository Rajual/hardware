import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/learning/code_insights.dart';

import '../bloc/ffi_cubit.dart';

abstract final class FfiViewStrings {
  static const String title = 'FFI';
  static const String input = 'n (0 a 90)';
  static const String run = 'Ejecutar';
  static const String result = 'Resultado';
  static const String noNative =
      'dart:ffi no está disponible: se usa solo la implementación en Dart.';
  static String native(int us) => 'C (dart:ffi): $us µs';
  static String dart(int us) => 'Dart: $us µs';
  static String value(int v) => 'fib = $v';
}

/// Vista de FFI (Req. 11.6-11.8, Stitch Feature 21: Direct Native Interop
/// con bindings `ffigen` y modo `Isolate.run`).
class FfiView extends StatefulWidget {
  const FfiView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<FfiView> createState() => _FfiViewState();
}

class _FfiViewState extends State<FfiView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FfiCubit, FfiState>(
      builder: (context, state) {
        final cubit = context.read<FfiCubit>();
        final textTheme = Theme.of(context).textTheme;
        final r = state.result;
        final onlyDart = !cubit.nativeAvailable || state.onlyDart;
        const body = TextStyle(fontSize: kMinFontSize);
        final insight = codeInsightFor(ComponentId.ffi);

        return DemoScaffold(
          title: FfiViewStrings.title,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (onlyDart)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: DsBanner(
                    message: FfiViewStrings.noNative,
                    tone: DsTone.warning,
                  ),
                ),
              DsSectionCard(
                eyebrow: 'DIRECT NATIVE INTEROP • FFIGEN + DART:FFI',
                title: 'Cálculo nativo de Fibonacci (64-bit)',
                trailing: DsBadge(
                  label: onlyDart ? 'Modo Dart' : 'ffigen Activo',
                  tone: onlyDart ? DsTone.warning : DsTone.success,
                  showDot: true,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const Key('ffi_input'),
                      controller: _controller,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: FfiViewStrings.input,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DsChipSelector<bool>(
                      label: 'Modelo de hilo (Direct Native Interop)',
                      options: const [false, true],
                      selected: state.useIsolate,
                      labelOf: (iso) => iso
                          ? 'Isolate.run (Sin bloqueo UI)'
                          : 'Hilo principal (Síncrono)',
                      onSelected: (iso) =>
                          cubit.setIsolateMode(useIsolate: iso),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      key: const Key('ffi_run'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: state.running
                          ? null
                          : () => cubit.run(_controller.text),
                      child: Text(
                        state.running ? 'Calculando…' : FfiViewStrings.run,
                      ),
                    ),
                    if (state.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          state.error!,
                          key: const Key('ffi_error'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: kMinFontSize,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (r != null) ...[
                const SizedBox(height: 16),
                DsSectionCard(
                  eyebrow: 'BENCHMARK DE MICROSEGUNDOS',
                  title: FfiViewStrings.result,
                  trailing: DsBadge(
                    label: state.useIsolate ? 'Vía Isolate.run' : 'Síncrono',
                    tone: DsTone.info,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        FfiViewStrings.value(r.value),
                        key: const Key('ffi_value'),
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: DsTypography.tabularFigures,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        FfiViewStrings.dart(r.dartMicros),
                        key: const Key('ffi_dart_time'),
                        style: body.copyWith(
                          fontFeatures: DsTypography.tabularFigures,
                        ),
                      ),
                      if (r.nativeMicros != null)
                        Text(
                          FfiViewStrings.native(r.nativeMicros!),
                          key: const Key('ffi_native_time'),
                          style: body.copyWith(
                            fontFeatures: DsTypography.tabularFigures,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              DsMissionChecklistCard(
                title: 'Reto Direct Native Interop (ffigen)',
                missions: [
                  DsMissionItem(
                    title: '1. Invocar binding tipado ffigen (64 bits)',
                    subtitle: 'Ingresa un valor n (0 a 90) y pulsa Ejecutar.',
                    done: r != null,
                  ),
                  DsMissionItem(
                    title: '2. Probar descarga a Isolate.run',
                    subtitle: 'Selecciona Isolate.run para no bloquear el hilo UI.',
                    done: state.useIsolate && r != null,
                  ),
                  DsMissionItem(
                    title: '3. Calcular orden alto (n ≥ 40)',
                    subtitle: 'Prueba un término grande sin desbordar 64 bits.',
                    done: r != null && r.value >= 102334155,
                  ),
                ],
              ),
              if (insight != null) ...[
                const SizedBox(height: 16),
                CodeInsightCard(
                  insight: insight,
                  onOpenTheory: widget.onOpenTheory,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
