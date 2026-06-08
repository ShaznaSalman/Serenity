import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Everything that doesn't have its own tab.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const sections = <(String, List<(IconData, String, String, String)>)>[
      ('Plan', [
        (Icons.view_timeline_outlined, 'Today’s plan', 'Your day, hour by hour', '/plan'),
        (Icons.list_alt, 'Routines', 'Morning, evening and your own', '/routines'),
      ]),
      ('Mind', [
        (Icons.auto_stories_outlined, 'Journal', 'Write freely', '/journal'),
        (Icons.mood_outlined, 'Mood', 'Check in and see your trends', '/mood'),
        (Icons.air, 'Breathing', 'Guided breathing exercises', '/breathing'),
      ]),
      ('App', [
        (Icons.settings_outlined, 'Settings', 'Theme and preferences', '/settings'),
      ]),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          for (final (title, items) in sections) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
            Card(
              child: Column(children: [
                for (final (icon, label, sub, path) in items)
                  ListTile(
                    leading: Icon(icon),
                    title: Text(label),
                    subtitle: Text(sub),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(path),
                  ),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}
