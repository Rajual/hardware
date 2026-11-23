import 'package:pigeon/pigeon.dart';

/// Definición única del canal de información del dispositivo (Req. 11.13).
/// Regenerar con: dart run pigeon --input lib/features/platform_channels/platform/native/device_info.dart
@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'hardware',
    dartOut: 'lib/data/native/device_info_api.g.dart',
    kotlinOut:
        'android/app/src/main/kotlin/com/example/hardware/DeviceInfoApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.example.hardware'),
    swiftOut: 'ios/Runner/DeviceInfoApi.g.swift',
  ),
)
class DeviceInfoDto {
  DeviceInfoDto({
    required this.model,
    required this.osVersion,
    required this.manufacturer,
  });

  String model;
  String osVersion;
  String manufacturer;
}

@HostApi()
abstract class DeviceInfoApi {
  DeviceInfoDto getDeviceInfo();
}
