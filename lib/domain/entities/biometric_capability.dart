import 'package:equatable/equatable.dart';

enum BiometricKind { fingerprint, face, iris, strong, weak }

class BiometricCapability extends Equatable {
  const BiometricCapability({
    required this.supported,
    this.enrolled = const {},
  });

  final bool supported;
  final Set<BiometricKind> enrolled;

  @override
  List<Object?> get props => [supported, enrolled];
}
