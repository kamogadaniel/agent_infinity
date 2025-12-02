import 'package:flutter/material.dart';

const double kPadding = 16.0;

LinearGradient primaryGradient() => const LinearGradient(
      colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

Widget statusChip(bool isActive, bool isExpired) {
  if (isExpired || !isActive) {
    return Chip(
      label: const Text('Expired', style: TextStyle(color: Colors.white)),
      backgroundColor: Colors.redAccent,
      avatar: const Icon(Icons.hourglass_disabled, color: Colors.white, size: 18),
    );
  }
  return Chip(
    label: const Text('Active', style: TextStyle(color: Colors.white)),
    backgroundColor: Colors.green,
    avatar: const Icon(Icons.check_circle, color: Colors.white, size: 18),
  );
}
