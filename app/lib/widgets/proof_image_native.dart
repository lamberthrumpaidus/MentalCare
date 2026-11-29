import 'dart:io';
import 'package:flutter/material.dart';

Widget proofImage(String proof, {required double height}) => Image.file(File(proof),
  height: height, width: double.infinity, fit: BoxFit.contain,
  errorBuilder: (context, error, stack) => const Text('Foto tidak dapat dibuka.'));
