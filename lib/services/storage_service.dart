import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _pointsKey = 'user_points';
  static const String _connectedDeviceKey = 'connected_device';

  Future<int> getUserPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pointsKey) ?? 0;
  }

  Future<void> addPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPoints = await getUserPoints();
    await prefs.setInt(_pointsKey, currentPoints + points);
  }

  Future<void> saveConnectedDevice(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_connectedDeviceKey, deviceId);
  }

  Future<String?> getConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_connectedDeviceKey);
  }

  Future<void> clearConnectedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_connectedDeviceKey);
  }
}

