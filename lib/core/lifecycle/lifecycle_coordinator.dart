import 'dart:async';

import 'package:flutter/widgets.dart';

import 'pausable_subscription.dart';

/// Failure to resume one subscription after `AppLifecycleState.resumed`.
class ResumeFailure {
  const ResumeFailure({
    required this.subscriptionName,
    required this.error,
    this.stackTrace,
  });

  final String subscriptionName;
  final Object error;
  final StackTrace? stackTrace;

  /// Human-readable reason shown by the demo (Req. 13.4).
  String get reason => error.toString();
}

/// Pauses registered subscriptions on `paused` and resumes only those that
/// were active before the pause, reporting failures per subscription
/// (Req. 13.1-13.4, 13.8; Property 24).
class LifecycleCoordinator {
  /// Creates the coordinator. When [attach] is true (default) it listens to
  /// the app lifecycle through [AppLifecycleListener]; tests may pass false
  /// and call [handleStateChange] directly.
  LifecycleCoordinator({this.onResumeFailure, bool attach = true}) {
    if (attach) {
      _listener = AppLifecycleListener(onStateChange: handleStateChange);
    }
  }

  /// Called once per subscription that fails to resume.
  void Function(ResumeFailure failure)? onResumeFailure;

  final List<PausableSubscription> _registry = [];
  final Set<PausableSubscription> _pausedByLifecycle = {};
  final StreamController<ResumeFailure> _failures =
      StreamController<ResumeFailure>.broadcast();
  AppLifecycleListener? _listener;

  /// Stream of resume failures (alternative to [onResumeFailure]).
  Stream<ResumeFailure> get failures => _failures.stream;

  /// Registered subscriptions (read-only view).
  List<PausableSubscription> get subscriptions => List.unmodifiable(_registry);

  void register(PausableSubscription subscription) {
    if (!_registry.contains(subscription)) _registry.add(subscription);
  }

  void unregister(PausableSubscription subscription) {
    _registry.remove(subscription);
    _pausedByLifecycle.remove(subscription);
  }

  /// Dispatches lifecycle transitions.
  void handleStateChange(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        unawaited(pauseAll());
      case AppLifecycleState.resumed:
        unawaited(resumeAll());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Pauses every active subscription and remembers which ones were active.
  Future<void> pauseAll() async {
    // Do not overwrite the remembered set if already paused (repeated event).
    final active = _registry.where((s) => s.isActive).toList();
    _pausedByLifecycle.addAll(active);
    await Future.wait(
      active.map((s) async {
        try {
          await s.pause();
        } on Object catch (_) {
          // Pause errors are non-fatal; subscription is already inactive.
        }
      }),
    );
  }

  /// Resumes only the subscriptions paused by [pauseAll]. Returns the failures;
  /// each is also emitted via [failures] and [onResumeFailure].
  Future<List<ResumeFailure>> resumeAll() async {
    final toResume = _pausedByLifecycle.where(_registry.contains).toList();
    _pausedByLifecycle.clear();

    final failures = <ResumeFailure>[];
    await Future.wait(
      toResume.map((s) async {
        try {
          await s.resume();
        } on Object catch (e, st) {
          s.markInactive();
          failures.add(
            ResumeFailure(subscriptionName: s.name, error: e, stackTrace: st),
          );
        }
      }),
    );

    for (final failure in failures) {
      if (!_failures.isClosed) _failures.add(failure);
      onResumeFailure?.call(failure);
    }
    return failures;
  }

  Future<void> dispose() async {
    _listener?.dispose();
    _listener = null;
    _registry.clear();
    _pausedByLifecycle.clear();
    await _failures.close();
  }
}
