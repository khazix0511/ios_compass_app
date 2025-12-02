import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'ble_service.dart';

void main() {
  runApp(const CompassApp());
}

class CompassApp extends StatelessWidget {
  const CompassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iOS Compass → ESP32',
      theme: ThemeData.dark(),
      home: const CompassPage(),
    );
  }
}

class CompassPage extends StatefulWidget {
  const CompassPage({super.key});
  @override
  State<CompassPage> createState() => _CompassPageState();
}

class _CompassPageState extends State<CompassPage> {
  final BleService ble = BleService();
  double? heading;
  String status = "Chưa kết nối";

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() => status = "Đang kết nối ESP32...");
    await ble.connectToEsp32();
    setState(() => status = "Đã kết nối ESP32, đang gửi la bàn...");

    FlutterCompass.events?.listen((event) {
      final h = event.heading;
      if (h != null) {
        setState(() => heading = h);
        ble.sendCompass(h);
      }
    });
  }

  String headingToDirVN(double deg) {
    deg = (deg % 360 + 360) % 360;
    const dirs = ["B", "ĐB", "Đ", "ĐN", "N", "TN", "T", "TB"];
    final idx = (deg / 45).round() % 8;
    return dirs[idx];
  }

  @override
  Widget build(BuildContext context) {
    final h = heading ?? 0;
    final dir = headingToDirVN(h);

    return Scaffold(
      appBar: AppBar(title: const Text('La bàn → ESP32')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(status),
            const SizedBox(height: 24),
            Text(
              heading == null
                  ? 'Đang đo...'
                  : '${h.toStringAsFixed(0)}° $dir', // 303° TB
              style: const TextStyle(fontSize: 40),
            ),
          ],
        ),
      ),
    );
  }
}
