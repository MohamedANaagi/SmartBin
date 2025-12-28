import 'package:flutter/material.dart';
import '../models/bin_device.dart';
import '../models/waste_type.dart';
import '../services/storage_service.dart';
import '../services/bluetooth_service.dart';

class AppProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final BluetoothService _bluetoothService = BluetoothService();

  BinDevice? _connectedDevice;
  int _points = 0;
  bool _isLoading = false;

  BinDevice? get connectedDevice => _connectedDevice;
  int get points => _points;
  bool get isLoading => _isLoading;

  AppProvider() {
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    _points = await _storageService.getUserPoints();
    notifyListeners();
  }

  Future<bool> connectToDevice(BinDevice device) async {
    _isLoading = true;
    notifyListeners();

    try {
      final connected = await _bluetoothService.connectToDevice(
        device.bluetoothAddress,
      );

      if (connected) {
        _connectedDevice = device;
        await _storageService.saveConnectedDevice(device.id);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> openBin(WasteType wasteType) async {
    if (_connectedDevice == null) return false;
    return await _bluetoothService.openBin(wasteType);
  }

  Future<bool> closeBin() async {
    return await _bluetoothService.closeBin();
  }

  Future<void> disposeBin() async {
    await _bluetoothService.closeBin();
    await _bluetoothService.disconnect();
    _connectedDevice = null;
    await _storageService.clearConnectedDevice();
    notifyListeners();
  }

  Future<void> addDisposalPoints() async {
    await _storageService.addPoints(10);
    await _loadPoints();
  }

  Future<void> skipConnectionForTesting() async {
    // إنشاء جهاز وهمي للاختبار
    _connectedDevice = BinDevice(
      id: 'test-device-001',
      name: 'جهاز اختبار',
      bluetoothAddress: '00:00:00:00:00:00',
    );
    await _storageService.saveConnectedDevice(_connectedDevice!.id);
    notifyListeners();
  }
}

