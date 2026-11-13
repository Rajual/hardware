import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec.yaml no incluye dependencias de analítica ni publicidad', () {
    final lines = File('pubspec.yaml').readAsLinesSync();
    final deps = <String>{};
    for (final line in lines) {
      final m = RegExp(r'^\s{2}([a-z0-9_]+):').firstMatch(line);
      if (m != null) deps.add(m.group(1)!);
    }
    const bannedFragments = [
      'analytics',
      'firebase',
      'crashlytics',
      'sentry',
      'mixpanel',
      'amplitude',
      'appsflyer',
      'adjust_sdk',
      'facebook_app_events',
      'google_mobile_ads',
      'admob',
      'applovin',
      'unity_ads',
      'ironsource',
      'audience_network',
      'segment',
    ];
    final found = [
      for (final d in deps)
        if (bannedFragments.any(d.contains)) d,
    ];
    expect(found, isEmpty, reason: 'dependencias prohibidas: $found');
  });
}
