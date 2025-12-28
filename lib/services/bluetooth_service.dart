import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/waste_type.dart';

class BluetoothService {
  // UUIDs للخدمة والخاصية (يمكن تغييرها حسب إعدادات الجهاز)
  // إذا كنت تستخدم UUIDs محددة في الجهاز، غيّرها هنا
  static const String? serviceUUID = null; // null = البحث عن أي خدمة
  static const String? characteristicUUID = null; // null = البحث عن أي خاصية قابلة للكتابة

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _commandCharacteristic;

  Future<bool> connectToDevice(String address) async {
    try {
      BluetoothDevice? targetDevice;
      
      // Scan for the device
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
      await Future.delayed(const Duration(seconds: 4));
      
      // Get scan results
      final scanResults = FlutterBluePlus.lastScanResults;
      for (var result in scanResults) {
        if (result.device.remoteId.str == address || 
            result.device.platformName.contains(address) ||
            result.device.remoteId.toString().contains(address)) {
          targetDevice = result.device;
          break;
        }
      }
      
      await FlutterBluePlus.stopScan();

      if (targetDevice == null) {
        return false;
      }

      await targetDevice.connect();
      _connectedDevice = targetDevice;

      // Discover services
      final services = await targetDevice.discoverServices();
      
      // Find command service and characteristic
      // البحث عن الخدمة والخاصية المحددة أو أي خاصية قابلة للكتابة
      for (var service in services) {
        // إذا كان هناك UUID محدد للخدمة، ابحث عنه
        if (serviceUUID != null && service.uuid.toString().toUpperCase() != serviceUUID!.toUpperCase()) {
          continue;
        }
        
        for (var characteristic in service.characteristics) {
          // التحقق من أن الخاصية قابلة للكتابة
          if (!characteristic.properties.write) {
            continue;
          }
          
          // إذا كان هناك UUID محدد للخاصية، ابحث عنه
          if (characteristicUUID != null) {
            if (characteristic.uuid.toString().toUpperCase() == characteristicUUID!.toUpperCase()) {
              _commandCharacteristic = characteristic;
              break;
            }
          } else {
            // استخدام أول خاصية قابلة للكتابة
            _commandCharacteristic = characteristic;
            break;
          }
        }
        if (_commandCharacteristic != null) break;
      }

      return _commandCharacteristic != null;
    } catch (e) {
      return false;
    }
  }

  Future<bool> openBin(WasteType wasteType) async {
    // في وضع الاختبار (عندما لا يوجد اتصال حقيقي)، نعيد true مباشرة
    if (_commandCharacteristic == null && _connectedDevice == null) {
      // وضع الاختبار - نعيد true بعد تأخير قصير لمحاكاة العملية
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }

    if (_commandCharacteristic == null) return false;

    try {
      // Send command to open specific bin
      // Command format: "OPEN:PLASTIC", "OPEN:PAPER", etc.
      final command = 'OPEN:${wasteType.name.toUpperCase()}';
      await _commandCharacteristic!.write(
        command.codeUnits,
        withoutResponse: false,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> closeBin() async {
    // في وضع الاختبار (عندما لا يوجد اتصال حقيقي)، نعيد true مباشرة
    if (_commandCharacteristic == null && _connectedDevice == null) {
      // وضع الاختبار - نعيد true بعد تأخير قصير لمحاكاة العملية
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }

    if (_commandCharacteristic == null) return false;

    try {
      final command = 'CLOSE';
      await _commandCharacteristic!.write(
        command.codeUnits,
        withoutResponse: false,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> disconnect() async {
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
      _connectedDevice = null;
      _commandCharacteristic = null;
    }
  }

  bool get isConnected => _connectedDevice != null;
}

