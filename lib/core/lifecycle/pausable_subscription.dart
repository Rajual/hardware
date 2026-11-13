import 'dart:async';

/// Wrapper around a pausable resource (usually a [StreamSubscription]) with a
/// name and an "active" flag, used by `LifecycleCoordinator` (Req. 13.1-13.4).
///
/// `resume` may throw (e.g. permission revoked while paused). In that case the
/// subscription stays inactive and the error is propagated to the caller.
class PausableSubscription {
  PausableSubscription({
    required this.name,
    required FutureOr<void> Function() onPause,
    required FutureOr<void> Function() onResume,
    bool active = true,
  }) : _onPause = onPause,
       _onResume = onResume,
       _active = active;

  /// Wraps a [StreamSubscription] using its native pause/resume.
  factory PausableSubscription.fromStream(
    String name,
    StreamSubscription<dynamic> subscription,
  ) {
    return PausableSubscription(
      name: name,
      onPause: subscription.pause,
      onResume: subscription.resume,
      active: !subscription.isPaused,
    );
  }

  final String name;
  final FutureOr<void> Function() _onPause;
  final FutureOr<void> Function() _onResume;
  bool _active;

  /// Whether the subscription is currently delivering data.
  bool get isActive => _active;

  /// Pauses the subscription. No-op when already inactive.
  Future<void> pause() async {
    if (!_active) return;
    // Mark inactive even if the underlying pause throws: it must not be
    // considered active afterwards.
    _active = false;
    await _onPause();
  }

  /// Resumes the subscription. No-op when already active. On failure the
  /// subscription remains inactive and the error is rethrown.
  Future<void> resume() async {
    if (_active) return;
    await _onResume();
    _active = true;
  }

  /// Marks the subscription as inactive without invoking callbacks (e.g. the
  /// user stopped the demo manually, or the demo was disposed).
  void markInactive() => _active = false;

  /// Marks the subscription as active without invoking callbacks (e.g. the
  /// user started it manually).
  void markActive() => _active = true;
}
