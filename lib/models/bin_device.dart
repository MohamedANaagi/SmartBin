class BinDevice {
  final String id;
  final String name;
  final String bluetoothAddress;
  final bool isConnected;

  BinDevice({
    required this.id,
    required this.name,
    required this.bluetoothAddress,
    this.isConnected = false,
  });

  factory BinDevice.fromQR(String qrData) {
    // QR format: "SMART_BIN:ID:NAME:BLUETOOTH_ADDRESS"
    final parts = qrData.split(':');
    if (parts.length >= 4 && parts[0] == 'SMART_BIN') {
      return BinDevice(
        id: parts[1],
        name: parts[2],
        bluetoothAddress: parts[3],
      );
    }
    throw FormatException('Invalid QR Code format');
  }
}

