import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'faith_providers.dart';
import 'quran/quran_data.dart';

/// A dua taken directly from the Quran, referenced by verse range so the
/// displayed text always comes from the verified Tanzil source.
class _QuranDua {
  const _QuranDua(this.title, this.category, this.surah, this.from, [int? to])
      : to = to ?? from;
  final String title;
  final String category;
  final int surah, from, to;
}

const _quranDuas = <_QuranDua>[
  _QuranDua('Good in this life and the next', 'Everyday', 2, 201),
  _QuranDua('Do not burden us beyond our strength', 'Forgiveness', 2, 286),
  _QuranDua('Patience and steadfastness', 'Hardship', 2, 250),
  _QuranDua('Keep our hearts firm after guidance', 'Guidance', 3, 8),
  _QuranDua('Forgive our sins and excesses', 'Forgiveness', 3, 147),
  _QuranDua('The dua of Adam', 'Forgiveness', 7, 23),
  _QuranDua('Make me steadfast in prayer', 'Family', 14, 40, 41),
  _QuranDua('Mercy for my parents', 'Family', 17, 24),
  _QuranDua('Mercy and right guidance', 'Guidance', 18, 10),
  _QuranDua('Expand my chest, ease my task', 'Hardship', 20, 25, 28),
  _QuranDua('Increase me in knowledge', 'Knowledge', 20, 114),
  _QuranDua('The dua of Yunus', 'Hardship', 21, 87),
  _QuranDua('The dua of Zakariya for a child', 'Family', 21, 89),
  _QuranDua('Forgive and have mercy', 'Forgiveness', 23, 118),
  _QuranDua('Comfort of our eyes in family', 'Family', 25, 74),
  _QuranDua('In need of whatever good You send', 'Hardship', 28, 24),
  _QuranDua('Gratitude for Your favours', 'Everyday', 46, 15),
  _QuranDua('Perfect our light', 'Forgiveness', 66, 8),
];

class DuasScreen extends ConsumerStatefulWidget {
  const DuasScreen({super.key});

  @override
  ConsumerState<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends ConsumerState<DuasScreen> {
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final q = ref.watch(quranDataProvider).value;
    final custom = ref.watch(customDuasProvider).value ?? const <CustomDua>[];
    final categories = {
      'All',
      ..._quranDuas.map((d) => d.category),
      if (custom.isNotEmpty) 'My duas',
    };

    final quranList = _quranDuas.where(
        (d) => _category == 'All' || d.category == _category);
    final customList = custom.where((d) =>
        _category == 'All' || _category == 'My duas' || d.category == _category);

    return Scaffold(
      appBar: AppBar(title: const Text('Duas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addDua(context),
        icon: const Icon(Icons.add),
        label: const Text('Add my own'),
      ),
      body: q == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final c in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c),
                            selected: c == _category,
                            onSelected: (_) => setState(() => _category = c),
                          ),
                        ),
                    ],
                  ),
                ),
                for (final d in customList)
                  _DuaCard(
                    title: d.title,
                    arabic: d.arabic,
                    english: d.translation,
                    source: 'Added by you',
                    onDelete: () =>
                        ref.read(databaseProvider).deleteCustomDua(d.id),
                  ),
                for (final d in quranList)
                  _DuaCard(
                    title: d.title,
                    arabic: [
                      for (var a = d.from; a <= d.to; a++)
                        q.displayText(q.ayah(d.surah, a)).text,
                    ].join(' ۝ '),
                    english: [
                      for (var a = d.from; a <= d.to; a++)
                        q.ayah(d.surah, a).english,
                    ].join(' '),
                    source: 'Quran ${q.surah(d.surah).name} '
                        '${d.surah}:${d.from}${d.to != d.from ? '–${d.to}' : ''}',
                  ),
              ],
            ),
    );
  }

  Future<void> _addDua(BuildContext context) async {
    final title = TextEditingController();
    final arabic = TextEditingController();
    final meaning = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Add a dua', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          TextField(
            controller: arabic,
            textDirection: TextDirection.rtl,
            decoration:
                const InputDecoration(labelText: 'Arabic (optional)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: meaning,
            maxLines: 3,
            decoration:
                const InputDecoration(labelText: 'Meaning / your words'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Save')),
          ),
        ]),
      ),
    );
    if (ok != true ||
        title.text.trim().isEmpty ||
        meaning.text.trim().isEmpty) {
      return;
    }
    await ref.read(databaseProvider).insertCustomDua(CustomDuasCompanion.insert(
          createdAt: DateTime.now(),
          title: title.text.trim(),
          translation: meaning.text.trim(),
          arabic: Value(
              arabic.text.trim().isEmpty ? null : arabic.text.trim()),
        ));
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({
    required this.title,
    required this.arabic,
    required this.english,
    required this.source,
    this.onDelete,
  });
  final String title;
  final String? arabic;
  final String english;
  final String source;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(child: Text(title, style: t.titleMedium)),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
            ]),
            if (arabic != null) ...[
              const SizedBox(height: 8),
              Text(arabic!,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontFamily: 'AmiriQuran', fontSize: 24, height: 2)),
            ],
            const SizedBox(height: 8),
            Text(english, style: t.bodyLarge),
            const SizedBox(height: 8),
            Text(source,
                style: t.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary)),
          ],
        ),
      ),
    );
  }
}
