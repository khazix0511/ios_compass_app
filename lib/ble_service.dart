import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  BluetoothDevice? device;
  BluetoothCharacteristic? compassChar;

  final String serviceUuid = "12345678-1234-1234-1234-1234567890ab";
  final String compassUuid = "12345678-1234-1234-1234-1234567890c1";

  Future<void> connectToEsp32() async {
    if (device != null) return;

    // Bắt đầu quét ESP32
    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
    );

    await for (final results in FlutterBluePlus.scanResults) {
      for (final r in results) {
        if (r.device.platformName == "ESP32-Gateway") {
          device = r.device;
          await FlutterBluePlus.stopScan();
          await device!.connect();
          await _discoverServices();
          return;
        }
      }
    }

    // Không tìm thấy thì dừng scan
    await FlutterBluePlus.stopScan();
  }

  Future<void> _discoverServices() async {
    if (device == null) return;

    final services = await device!.discoverServices();
    for (final s in services) {
      if (s.uuid.toString() == serviceUuid) {
        for (final c in s.characteristics) {
          if (c.uuid.toString() == compassUuid) {
            compassChar = c;
          }
        }
      }
    }
  }

  Future<void> sendCompass(double heading) async {
    if (compassChar == null) return;

    final text = heading.toStringAsFixed(1); // ví dụ "303.4"
    await compassChar!.write(
      text.codeUnits,
      withoutResponse: true,
    );
  }
}
