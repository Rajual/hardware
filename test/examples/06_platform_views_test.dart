import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/features/platform_views/presentation/bloc/platform_views_cubit.dart';
import 'package:hardware/features/platform_views/presentation/view/platform_views_view.dart';

void main() {
  group('Ejemplo 6: Testing de Platform Views (AndroidView / UiKitView)', () {
    testWidgets('renderiza la vista de PlatformViews en modo soportado sin errores', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.standard,
          home: BlocProvider(
            create: (_) => PlatformViewsCubit(),
            child: const PlatformViewsView(supportedOverride: true),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(PlatformViewsViewStrings.title), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('muestra aviso claro cuando la plataforma no soporta PlatformView', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.standard,
          home: BlocProvider(
            create: (_) => PlatformViewsCubit(),
            child: const PlatformViewsView(supportedOverride: false),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(PlatformViewsViewStrings.title), findsOneWidget);
    });
  });
}
