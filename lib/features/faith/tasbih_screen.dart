import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import 'faith_providers.dart';

class _Dhikr {
  const _Dhikr(this.name, this.arabic, this.meaning, this.target);
  final String name;
  final String arabic;
  final String meaning;
  final int target;
}

const _presets = <_Dhikr>[
  _Dhikr('SubhanAllah', 'سُبْحَانَ ٱللَّٰهِ', 'Glory be to Allah', 33),
  _Dhikr('Alhamdulillah', 'ٱلْحَمْدُ لِلَّٰهِ', 'All praise is for Allah', 33),
  _Dhikr('Allahu Akbar', 'ٱللَّٰهُ أَكْبَرُ', 'Allah is the Greatest', 34),
  _Dhikr('La ilaha illallah', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
      'There is no god but Allah', 100),
  _Dhikr('Astaghfirullah', 'أَسْتَغْفِرُ ٱللَّٰهَ', 'I seek Allah’s forgiveness',
      100),
  _Dhikr('Salawat', 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
      'O Allah, send blessings upon Muhammad', 100),
];

class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});

  @override
  ConsumerState<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends ConsumerState<TasbihScreen> {
  int _selected = 0;
  int _count = 0;
  int _rounds = 0;

  _Dhikr get _dhikr => _presets[_selected];

  void _tap() {
    setState(() => _count++);
    if (_count % _dhikr.target == 0) {
      _rounds++;
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _save({bool reset = true}) async {
    if (_count == 0) return;
    await ref.read(databaseProvider).addDhikr(_dhikr.name, _count);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved $_count × ${_dhikr.name}')));
    if (reset) setState(() => _count = _rounds = 0);
  }

  Future<void> _switchTo(int i) async {
    if (i == _selected) return;
    await _save();
    setState(() {
      _selected = i;
      _count = _rounds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = ref.watch(dhikrTodayProvider).value ?? 0;
    final inRound = _count % _dhikr.target;
    final progress =
        _count > 0 && inRound == 0 ? 1.0 : inRound / _dhikr.target;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _count > 0) {
          ref.read(databaseProvider).addDhikr(_dhikr.name, _count);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tasbih'),
          actions: [
            TextButton(
              onPressed: _count == 0 ? null : _save,
              child: const Text('Save'),
            ),
          ],
        ),
        body: Column(children: [
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _presets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_presets[i].name),
                selected: i == _selected,
                onSelected: (_) => _switchTo(i),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _tap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_dhikr.arabic,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                          fontFamily: 'AmiriQuran', fontSize: 34)),
                  Text(_dhikr.meaning,
                      style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: Stack(fit: StackFit.expand, children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        backgroundColor: scheme.surfaceContainerHighest,
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$_count',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge
                                    ?.copyWith(fontWeight: FontWeight.w800)),
                            Text('target ${_dhikr.target}'
                                '${_rounds > 0 ? ' · $_rounds rounds' : ''}'),
                          ],
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Text('Tap anywhere to count',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Row(children: [
              Expanded(
                child: Text('Today: $today',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              OutlinedButton.icon(
                onPressed: _count == 0
                    ? null
                    : () => setState(() => _count = _rounds = 0),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
