import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../faith_providers.dart';
import '../faith_settings.dart';
import 'quran_data.dart';

const arabicFont = 'AmiriQuran';

/// Surah index with search, bookmarks and "continue reading".
class QuranHomeScreen extends ConsumerStatefulWidget {
  const QuranHomeScreen({super.key});

  @override
  ConsumerState<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends ConsumerState<QuranHomeScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(quranDataProvider);
    final settings = ref.watch(faithSettingsProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quran'),
          actions: [
            IconButton(
              tooltip: 'About the text',
              icon: const Icon(Icons.info_outline),
              onPressed: () => showQuranCredit(context),
            ),
          ],
          bottom: const TabBar(tabs: [
            Tab(text: 'Surahs'),
            Tab(text: 'Bookmarks'),
          ]),
        ),
        body: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load the Quran: $e')),
          data: (q) {
            final needle = _query.toLowerCase();
            final surahs = q.surahs.where((s) =>
                needle.isEmpty ||
                s.name.toLowerCase().contains(needle) ||
                s.englishName.toLowerCase().contains(needle) ||
                s.arabicName.contains(_query) ||
                '${s.number}' == needle);
            return TabBarView(children: [
              ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  if (settings.lastReadSurah != null && _query.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Card(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: ListTile(
                          leading: const Icon(Icons.play_circle_outline),
                          title: const Text('Continue reading'),
                          subtitle: Text(
                              '${q.surah(settings.lastReadSurah!).name} · '
                              'Ayah ${settings.lastReadAyah ?? 1}'),
                          onTap: () => context.push(
                              '/faith/quran/${settings.lastReadSurah}'
                              '?ayah=${settings.lastReadAyah ?? 1}'),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search surah name or number',
                      ),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                  ),
                  for (final s in surahs)
                    ListTile(
                      leading: CircleAvatar(child: Text('${s.number}')),
                      title: Text(s.name),
                      subtitle: Text(
                          '${s.englishName} · ${s.revelation} · ${s.ayahCount} ayahs'),
                      trailing: Text(s.arabicName,
                          style: const TextStyle(
                              fontFamily: arabicFont, fontSize: 22)),
                      onTap: () => context.push('/faith/quran/${s.number}'),
                    ),
                ],
              ),
              const _BookmarksTab(),
            ]);
          },
        ),
      ),
    );
  }
}

class _BookmarksTab extends ConsumerWidget {
  const _BookmarksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranDataProvider).value;
    final marks = ref.watch(bookmarksProvider).value ?? const [];
    if (q == null) return const SizedBox.shrink();
    if (marks.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Tap an ayah while reading to bookmark it.',
              textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      children: [
        for (final b in marks)
          ListTile(
            leading: const Icon(Icons.bookmark),
            title: Text('${q.surah(b.surah).name} ${b.surah}:${b.ayah}'),
            subtitle: Text(
              q.ayah(b.surah, b.ayah).english,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () =>
                context.push('/faith/quran/${b.surah}?ayah=${b.ayah}'),
          ),
      ],
    );
  }
}

/// Reads one surah. Logs reading time toward the daily goal when closed.
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({super.key, required this.surah, this.initialAyah});
  final int surah;
  final int? initialAyah;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final _items = ItemScrollController();
  final _positions = ItemPositionsListener.create();
  final _opened = DateTime.now();
  // Captured up front: `ref` can't be used in dispose().
  late final AppDatabase _db;
  late final FaithSettingsNotifier _settings;
  int _topAyah = 1;

  @override
  void initState() {
    super.initState();
    _db = ref.read(databaseProvider);
    _settings = ref.read(faithSettingsProvider.notifier);
    _topAyah = widget.initialAyah ?? 1;
    _positions.itemPositions.addListener(_trackTop);
  }

  void _trackTop() {
    final visible = _positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0.15);
    if (visible.isEmpty) return;
    final first =
        visible.reduce((a, b) => a.index < b.index ? a : b).index;
    _topAyah = first < 1 ? 1 : first; // index 0 is the header
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_trackTop);
    final secs = DateTime.now().difference(_opened).inSeconds;
    // Ignore accidental opens; cap a single session at 3 hours.
    if (secs >= 20) _db.addQuranSession(secs.clamp(0, 3 * 3600), widget.surah);
    // Defer: changing provider state while the tree is tearing down asserts.
    final surah = widget.surah, ayah = _topAyah, settings = _settings;
    Future(() => settings.setLastRead(surah, ayah));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(quranDataProvider);
    final settings = ref.watch(faithSettingsProvider);
    final marks = {
      for (final b in ref.watch(bookmarksProvider).value ?? const [])
        if (b.surah == widget.surah) b.ayah,
    };

    return data.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (q) {
        final s = q.surah(widget.surah);
        final ayahs = q.ayahsOf(widget.surah);
        final scheme = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(
            title: Text(s.name),
            actions: [
              IconButton(
                tooltip: 'Go to ayah',
                icon: const Icon(Icons.format_list_numbered),
                onPressed: () => _goToAyah(s.ayahCount),
              ),
              IconButton(
                tooltip: 'Reading settings',
                icon: const Icon(Icons.text_fields),
                onPressed: () => _readingSettings(context),
              ),
            ],
          ),
          body: ScrollablePositionedList.builder(
            itemScrollController: _items,
            itemPositionsListener: _positions,
            initialScrollIndex: (widget.initialAyah ?? 0).clamp(0, s.ayahCount),
            padding: const EdgeInsets.only(bottom: 48),
            itemCount: ayahs.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return _SurahHeader(surah: s, data: q);
              final a = ayahs[i - 1];
              final text = q.displayText(a).text;
              final marked = marks.contains(a.number);
              return InkWell(
                onTap: () => _ayahActions(context, q, a, marked),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: scheme.outlineVariant)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: scheme.secondaryContainer,
                          child: Text('${a.number}',
                              style: Theme.of(context).textTheme.labelSmall),
                        ),
                        if (marked) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.bookmark, size: 18, color: scheme.primary),
                        ],
                      ]),
                      const SizedBox(height: 8),
                      Text(
                        text,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontFamily: arabicFont,
                          fontSize: settings.quranFontSize,
                          height: 2.1,
                        ),
                      ),
                      if (settings.showTranslation) ...[
                        const SizedBox(height: 8),
                        Text(a.english,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _goToAyah(int count) async {
    final controller = TextEditingController();
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Go to ayah (1–$count)'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          onSubmitted: (v) => Navigator.pop(ctx, int.tryParse(v)),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
              onPressed: () =>
                  Navigator.pop(ctx, int.tryParse(controller.text)),
              child: const Text('Go')),
        ],
      ),
    );
    if (n != null && n >= 1 && n <= count) {
      _items.scrollTo(
          index: n, duration: const Duration(milliseconds: 400));
    }
  }

  void _ayahActions(BuildContext context, QuranData q, Ayah a, bool marked) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(marked ? Icons.bookmark_remove : Icons.bookmark_add),
            title: Text(marked ? 'Remove bookmark' : 'Bookmark this ayah'),
            onTap: () {
              _db.toggleBookmark(a.surah, a.number);
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Mark as where I stopped'),
            onTap: () {
              _topAyah = a.number;
              _settings.setLastRead(a.surah, a.number);
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text('Copy ayah'),
            onTap: () {
              Clipboard.setData(ClipboardData(
                  text: '${a.arabic}\n\n${a.english}\n'
                      '— Quran ${a.surah}:${a.number}'));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied')));
            },
          ),
        ]),
      ),
    );
  }

  void _readingSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Consumer(builder: (ctx, ref, _) {
        final s = ref.watch(faithSettingsProvider);
        final n = ref.read(faithSettingsProvider.notifier);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                const Text('Arabic size'),
                Expanded(
                  child: Slider(
                    value: s.quranFontSize,
                    min: 18,
                    max: 48,
                    divisions: 15,
                    label: s.quranFontSize.round().toString(),
                    onChanged: n.setQuranFontSize,
                  ),
                ),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show English translation'),
                value: s.showTranslation,
                onChanged: n.setShowTranslation,
              ),
            ]),
          ),
        );
      }),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah, required this.data});
  final Surah surah;
  final QuranData data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showBasmala = surah.number != 1 && surah.number != 9;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(children: [
        Text(surah.arabicName,
            style: const TextStyle(fontFamily: arabicFont, fontSize: 34)),
        Text('${surah.englishName} · ${surah.revelation} · '
            '${surah.ayahCount} ayahs · Juz ${data.juzOf(surah.number, 1)}'),
        if (showBasmala) ...[
          const SizedBox(height: 12),
          Text(data.basmala,
              textDirection: TextDirection.rtl,
              style: const TextStyle(fontFamily: arabicFont, fontSize: 26)),
        ],
      ]),
    );
  }
}

void showQuranCredit(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('About the Quran text'),
      content: const Text('$quranCredit\n\n'
          'The text is shipped exactly as published by Tanzil. '
          'Check tanzil.net for updates.\n\n'
          'Arabic font: Amiri Quran, SIL Open Font License 1.1.'),
      actions: [
        TextButton(
          onPressed: () => launchUrl(Uri.parse(tanzilUrl),
              mode: LaunchMode.externalApplication),
          child: const Text('Open tanzil.net'),
        ),
        TextButton(
            onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
      ],
    ),
  );
}
