import 'package:flutter/material.dart';

/// Central theme for Serenity.
///
/// Calm, low-contrast palette seeded from a soft sage/teal. Material 3,
/// with matching light and dark schemes. Typography uses Nunito (rounded,
/// friendly) for a gentle self-care feel.
///
/// Nunito is bundled as an asset (`assets/fonts/Nunito.ttf`, declared in
/// pubspec) so text renders instantly and fully offline — no network fetch.
class AppTheme {
  AppTheme._();

  static const String _fontFamily = 'Nunito';
  static const Color _seed = Color(0xFF4E9B8F); // soft teal/sage

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
