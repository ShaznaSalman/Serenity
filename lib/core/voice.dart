import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'app_providers.dart';

/// Spoken cues ("Rest over", "Next: Plank, 30 seconds") using the phone's
/// own text-to-speech engine. Works offline; nothing leaves the device.
class VoiceCoach {
  VoiceCoach(this._enabled);

  final bool Function() _enabled;
  FlutterTts? _tts;
  bool _broken = false;

  Future<FlutterTts?> _engine() async {
    if (_broken) return null;
    if (_tts != null) return _tts;
    try {
      final tts = FlutterTts();
