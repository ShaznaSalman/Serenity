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
        if (_mode == 'prayer')
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: value.anchor,
                decoration: const InputDecoration(labelText: 'Prayer'),
                items: [
                  for (final e in anchorLabels.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (a) => onChanged(TimeSpec(
                    minutes: value.minutes, anchor: a, offset: value.offset)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _offsets.contains(value.offset) ? value.offset : 0,
                decoration: const InputDecoration(labelText: 'When'),
                items: [
                  for (final o in _offsets)
                    DropdownMenuItem(
                      value: o,
                      child: Text(o == 0
                          ? 'At the time'
                          : '${o.abs()} min ${o < 0 ? 'before' : 'after'}'),
                    ),
                ],
                onChanged: (o) => onChanged(TimeSpec(
                    minutes: value.minutes,
                    anchor: value.anchor,
                    offset: o ?? 0)),
              ),
            ),
          ]),
      ],
    );
  }

  static const _offsets = [-30, -20, -15, -10, -5, 0, 5, 10, 15, 20, 30, 45, 60];
}

class _DurationField extends StatelessWidget {
  const _DurationField({required this.seconds, required this.onChanged});
  final int? seconds;
  final ValueChanged<int?> onChanged;

  static const _choices = [
    null, 15, 30, 45, 60, 90, 120, 180, 300, 600, 900, 1200, 1800, 2700, 3600
  ];

  static String label(int? s) {
    if (s == null) return 'No timer';
    if (s < 60) return '$s sec';
    if (s % 60 == 0) return '${s ~/ 60} min';
    return '${s ~/ 60} min ${s % 60} sec';
  }

  @override
  Widget build(BuildContext context) {
    final choices = _choices.contains(seconds) ? _choices : [..._choices, seconds];
    return DropdownButtonFormField<int?>(
      initialValue: seconds,
      decoration: const InputDecoration(labelText: 'Timer'),
      items: [
        for (final c in choices) DropdownMenuItem(value: c, child: Text(label(c))),
      ],
      onChanged: onChanged,
    );
  }
}

/// Add or edit a step. Returns the companion to save, or null if cancelled.
/// Pass [existing] to edit; the result then has no routineId/position.
Future<RoutineStepsCompanion?> showStepEditor(BuildContext context,
    {RoutineStep? existing}) {
  return showModalBottomSheet<RoutineStepsCompanion>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StepEditor(existing: existing),
  );
}

class _StepEditor extends StatefulWidget {
  const _StepEditor({this.existing});
  final RoutineStep? existing;

  @override
  State<_StepEditor> createState() => _StepEditorState();
}

class _StepEditorState extends State<_StepEditor> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _note = TextEditingController(text: widget.existing?.note);
  late int? _seconds = widget.existing?.durationSeconds;
  late TimeSpec _time = TimeSpec(
    minutes: widget.existing?.timeOfDay,
    anchor: widget.existing?.anchor,
    offset: widget.existing?.offsetMinutes ?? 0,
  );
  late bool _remind = widget.existing?.remind ?? false;

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final note = _note.text.trim();
    Navigator.pop(
      context,
      RoutineStepsCompanion(
        title: Value(title),
        note: Value(note.isEmpty ? null : note),
        durationSeconds: Value(_seconds),
        timeOfDay: Value(_time.minutes),
        anchor: Value(_time.anchor),
        offsetMinutes: Value(_time.offset),
        remind: Value(_remind && !_time.isNone),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.existing == null ? 'Add step' : 'Edit step',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              autofocus: widget.existing == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Step'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Note (optional)', hintText: 'e.g. 3 × 15 reps'),
            ),
            const SizedBox(height: 12),
            _DurationField(
                seconds: _seconds, onChanged: (s) => setState(() => _seconds = s)),
            const SizedBox(height: 16),
            Text('Time on Today’s plan',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            TimeSpecField(
              value: _time,
              noneLabel: 'None',
              onChanged: (t) => setState(() => _time = t),
            ),
            if (!_time.isNone && !kIsWeb) // reminders are phone-only
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Remind me'),
                value: _remind,
                onChanged: (v) => setState(() => _remind = v),
              ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}

const routineColors = [
  0xFF4E9B8F, 0xFFE9A23B, 0xFF6C63B5, 0xFFD0646B,
  0xFF3E8ED0, 0xFF8BAA4B, 0xFFB5679E, 0xFF7A7A7A,
];

/// Create or edit a routine's own settings. Returns a companion or null.
Future<RoutinesCompanion?> showRoutineEditor(BuildContext context,
    {Routine? existing}) {
  return showModalBottomSheet<RoutinesCompanion>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RoutineEditor(existing: existing),
  );
}

class _RoutineEditor extends StatefulWidget {
  const _RoutineEditor({this.existing});
  final Routine? existing;

  @override
  State<_RoutineEditor> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends State<_RoutineEditor> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _emoji = TextEditingController(text: widget.existing?.emoji ?? '✨');
  late int _color = widget.existing?.colorValue ?? routineColors.first;
  late int _days = widget.existing?.days ?? 127;
  late TimeSpec _time = TimeSpec(
    minutes: widget.existing?.timeOfDay,
    anchor: widget.existing?.anchor,
    offset: widget.existing?.offsetMinutes ?? 0,
  );
  late bool _remind = widget.existing?.remind ?? false;

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty || _days == 0) return;
    final emoji = _emoji.text.trim();
    Navigator.pop(
      context,
      RoutinesCompanion(
        name: Value(name),
        emoji: Value(emoji.isEmpty ? null : emoji),
        colorValue: Value(_color),
        days: Value(_days),
        timeOfDay: Value(_time.minutes),
        anchor: Value(_time.anchor),
        offsetMinutes: Value(_time.offset),
        remind: Value(_remind && !_time.isNone),
        createdAt: widget.existing == null
            ? Value(DateTime.now())
            : const Value.absent(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.existing == null ? 'New routine' : 'Routine settings',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(children: [
              SizedBox(
                width: 72,
                child: TextField(
                  controller: _emoji,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24),
                  decoration: const InputDecoration(labelText: 'Icon'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _name,
                  autofocus: widget.existing == null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Wrap(spacing: 10, children: [
              for (final c in routineColors)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(c),
                    child: c == _color
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            Text('Days', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(spacing: 6, children: [
              for (var i = 0; i < 7; i++)
                FilterChip(
                  label: Text(weekdayLetters[i]),
                  showCheckmark: false,
                  selected: _days & (1 << i) != 0,
                  onSelected: (on) => setState(
                      () => _days = on ? _days | (1 << i) : _days & ~(1 << i)),
                ),
            ]),
            const SizedBox(height: 16),
            Text('Start time', style: Theme.of(context).textTheme.labelLarge),
            Text(
              'With a start time the whole routine shows as one entry on '
              'Today’s plan. Without one, its timed steps show individually.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TimeSpecField(
              value: _time,
              noneLabel: 'None',
              onChanged: (t) => setState(() => _time = t),
            ),
            if (!_time.isNone && !kIsWeb) // reminders are phone-only
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Remind me to start'),
                value: _remind,
                onChanged: (v) => setState(() => _remind = v),
              ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}

String durationLabel(int? s) => _DurationField.label(s);
