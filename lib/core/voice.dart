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
      await tts.setSpeechRate(0.5);
      await tts.setLanguage('en-US');
      return _tts = tts;
    } catch (e) {
      // No TTS engine (or tests): stay silent from now on.
      debugPrint('Voice cues unavailable: $e');
      _broken = true;
      return null;
    }
  }

  /// Speaks [text] if voice cues are on, interrupting anything playing.
  Future<void> say(String text) async {
    if (!_enabled()) return;
    final tts = await _engine();
    if (tts == null) return;
    try {
      await tts.stop();
      await tts.speak(text);
    } catch (e) {
      debugPrint('Voice cue failed: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

/// Whether spoken cues are on (persisted). Off by default.
class VoiceEnabledNotifier extends Notifier<bool> {
  static const _key = 'voice.enabled';

  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(_key) ?? false;

  Future<void> set(bool v) async {
    state = v;
    await ref.read(sharedPreferencesProvider).setBool(_key, v);
  }
}

final voiceEnabledProvider =
    NotifierProvider<VoiceEnabledNotifier, bool>(VoiceEnabledNotifier.new);

final voiceCoachProvider = Provider<VoiceCoach>((ref) {
  final coach = VoiceCoach(() => ref.read(voiceEnabledProvider));
  ref.onDispose(coach.stop);
  return coach;
});

/// "1 minute 30 seconds", "45 seconds" — for speaking durations.
String spokenDuration(int seconds) {
  final m = seconds ~/ 60, s = seconds % 60;
  final parts = [
    if (m > 0) '$m minute${m == 1 ? '' : 's'}',
    if (s > 0) '$s second${s == 1 ? '' : 's'}',
  ];
  return parts.isEmpty ? '0 seconds' : parts.join(' ');
}

/// Speaker on/off button for app bars of guided screens.
class VoiceToggleButton extends ConsumerWidget {
  const VoiceToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(voiceEnabledProvider);
    return IconButton(
      tooltip: on ? 'Turn voice off' : 'Turn voice on',
      icon: Icon(on ? Icons.volume_up : Icons.volume_off_outlined),
      onPressed: () {
        ref.read(voiceEnabledProvider.notifier).set(!on);
        if (on) ref.read(voiceCoachProvider).stop();
      },
    );
  }
}
