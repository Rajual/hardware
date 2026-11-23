import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../bloc/platform_views_cubit.dart';
import '../native_view.dart';

abstract final class PlatformViewsViewStrings {
  static const String title = 'Platform Views';
  static const String text = 'Texto de la vista';
  static const String color = 'Color de la vista';
  static String colorName(int i) => 'Color ${i + 1}';
}

/// Vista de Platform Views (Req. 11.9-11.11, Stitch Feature 20).
class PlatformViewsView extends StatefulWidget {
  const PlatformViewsView({
    this.onOpenTheory,
    this.onBack,
    this.supportedOverride,
    super.key,
  });

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final bool? supportedOverride;

  @override
  State<PlatformViewsView> createState() => _PlatformViewsViewState();
}

class _PlatformViewsViewState extends State<PlatformViewsView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<PlatformViewsCubit>().state.text,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final supported = widget.supportedOverride ?? platformViewsSupported();
    return BlocBuilder<PlatformViewsCubit, PlatformViewsState>(
      builder: (context, state) {
        final cubit = context.read<PlatformViewsCubit>();
        return DemoScaffold(
          title: PlatformViewsViewStrings.title,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DsSectionCard(
                eyebrow: 'COMPOSICIÓN HÍBRIDA • ANDROIDVIEW / UIKITVIEW',
                title: 'Lienzo de vista nativa embebida',
                trailing: DsBadge(
                  label: supported ? 'Nativa' : 'Simulada',
                  tone: supported ? DsTone.success : DsTone.info,
                  showDot: true,
                ),
                child: ClipRRect(
                  borderRadius: DsRadius.mdAll,
                  child: SizedBox(
                    height: 200,
                    child: NativeView(
                      color: state.color,
                      text: state.text,
                      supportedOverride: supported,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DsSectionCard(
                eyebrow: 'PUENTE DE PROPIEDADES EN TIEMPO REAL',
                title: 'Parámetros de sincronización',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const Key('pv_text'),
                      controller: _controller,
                      maxLength: kNativeViewTextMax,
                      decoration: const InputDecoration(
                        labelText: PlatformViewsViewStrings.text,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: cubit.setText,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      PlatformViewsViewStrings.color,
                      style: TextStyle(fontSize: kMinFontSize),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < kNativeViewColors.length; i++)
                          Semantics(
                            button: true,
                            selected: state.color == kNativeViewColors[i],
                            label: PlatformViewsViewStrings.colorName(i),
                            child: FocusRing(
                              borderRadius: 0,
                              child: InkWell(
                                key: Key('pv_color_$i'),
                                onTap: () =>
                                    cubit.setColor(kNativeViewColors[i]),
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: kNativeViewColors[i],
                                    border: Border.all(
                                      width: state.color == kNativeViewColors[i]
                                          ? 4
                                          : 1,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DsMissionChecklistCard(
                title: 'Reto Composición Híbrida',
                missions: [
                  const DsMissionItem(
                    title: '1. Montar contenedor de vista nativa',
                    subtitle: 'Incrusta la vista de plataforma en el árbol Flutter.',
                    done: true,
                  ),
                  DsMissionItem(
                    title: '2. Actualizar texto hacia la vista nativa',
                    subtitle: 'Edita el campo de texto para propagar el cambio.',
                    done: state.text != 'Vista nativa',
                  ),
                  DsMissionItem(
                    title: '3. Cambiar color de superficie nativa',
                    subtitle: 'Selecciona otra muestra cromática del panel.',
                    done: state.color != kNativeViewColors.first,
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
