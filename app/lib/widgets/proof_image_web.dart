import 'dart:convert';
import 'package:flutter/material.dart';
Widget proofImage(String proof, {required double height}) {
  try {
    if (!proof.startsWith('data:image/')) return const Text('Foto tidak tersedia di browser.');
    return Image.memory(base64Decode(proof.split(',').last), height: height,
      width: double.infinity, fit: BoxFit.contain,
      errorBuilder: (context, error, stack) => const Text('Foto tidak dapat dibuka.'));
  } catch (_) { return const Text('Foto tidak dapat dibuka.'); }
}
