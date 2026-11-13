import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../widgets/demo_scaffold.dart';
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

/// Vista de FFI (Req. 11.6-11.8). Requiere un [FfiCubit] en un ancestro.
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
        return DemoScaffold(
          title: FfiViewStrings.title,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (onlyDart) const Text(FfiViewStrings.noNative, style: body),
              TextField(
                key: const Key('ffi_input'),
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: FfiViewStrings.input,
                  errorText: state.error,
                ),
                onSubmitted: cubit.run,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                key: const Key('ffi_run'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: state.running
                    ? null
                    : () => cubit.run(_controller.text),
                child: const Text(FfiViewStrings.run),
              ),
              if (r != null) ...[
                const SizedBox(height: 24),
                Text(FfiViewStrings.result, style: textTheme.titleMedium),
                Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        FfiViewStrings.value(r.value),
                        key: const Key('ffi_value'),
                        style: body,
                      ),
                      if (r.nativeMicros != null)
                        Text(
                          FfiViewStrings.native(r.nativeMicros!),
                          key: const Key('ffi_native_us'),
                          style: body,
                        ),
                      Text(
                        FfiViewStrings.dart(r.dartMicros),
                        key: const Key('ffi_dart_us'),
                        style: body,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
