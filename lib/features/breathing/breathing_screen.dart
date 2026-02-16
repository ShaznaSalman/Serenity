import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';

class _BreathPhase {
  const _BreathPhase(this.label, this.seconds, this.from, this.to);
  final String label;
  final int seconds;
  final double from;
  final double to;
}

enum BreathingTechnique { box, relax478 }

const _techniques = <BreathingTechnique, List<_BreathPhase>>{
  BreathingTechnique.box: [
    _BreathPhase('Breathe in', 4, 0.55, 1.0),
    _BreathPhase('Hold', 4, 1.0, 1.0),
