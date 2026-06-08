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
