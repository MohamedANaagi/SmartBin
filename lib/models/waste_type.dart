import 'package:flutter/material.dart';

enum WasteType {
  plastic('بلاستيك', Icons.water_drop, Color(0xFF2196F3)),
  paper('ورق', Icons.description, Color(0xFFFF9800)),
  food('طعام', Icons.restaurant, Color(0xFF4CAF50)),
  general('مخلفات عامة', Icons.delete, Color(0xFF9E9E9E));

  final String arabicName;
  final IconData icon;
  final Color color;

  const WasteType(this.arabicName, this.icon, this.color);
}

