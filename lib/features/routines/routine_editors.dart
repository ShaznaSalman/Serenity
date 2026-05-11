import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import 'routine_logic.dart';

/// When something happens: not scheduled, at a fixed time, or relative to a
/// prayer (with the fixed time kept as a fallback when there's no location).
class TimeSpec {
  const TimeSpec({this.minutes, this.anchor, this.offset = 0});
  final int? minutes;
  final String? anchor;
  final int offset;

  bool get isNone => minutes == null && anchor == null;
}

/// Picker for a [TimeSpec]. Used by both editors.
class TimeSpecField extends StatelessWidget {
  const TimeSpecField({
    super.key,
    required this.value,
    required this.onChanged,
    this.noneLabel = 'No set time',
  });
  final TimeSpec value;
  final ValueChanged<TimeSpec> onChanged;
  final String noneLabel;

  String get _mode =>
      value.anchor != null ? 'prayer' : (value.minutes != null ? 'fixed' : 'none');

  Future<void> _pickTime(BuildContext context) async {
    final m = value.minutes ?? 8 * 60;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (t != null) {
      onChanged(TimeSpec(
          minutes: t.hour * 60 + t.minute,
          anchor: value.anchor,
          offset: value.offset));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'none', label: Text(noneLabel)),
            const ButtonSegment(value: 'fixed', label: Text('Clock time')),
            const ButtonSegment(value: 'prayer', label: Text('Prayer')),
          ],
          selected: {_mode},
          onSelectionChanged: (s) {
            switch (s.first) {
              case 'none':
                onChanged(const TimeSpec());
              case 'fixed':
                onChanged(TimeSpec(minutes: value.minutes ?? 8 * 60));
              case 'prayer':
                onChanged(TimeSpec(
                    minutes: value.minutes,
                    anchor: value.anchor ?? 'fajr',
                    offset: value.offset));
            }
          },
        ),
        const SizedBox(height: 12),
        if (_mode == 'fixed')
          OutlinedButton.icon(
            onPressed: () => _pickTime(context),
            icon: const Icon(Icons.schedule),
            label: Text(formatMinutes(value.minutes!)),
          ),
