/// Multi-week training programs, written for Serenity.
///
/// Main lifts are prescribed as a % of a *training max* (90 % of the user's
/// one-rep max); everything else progresses by sets/reps/seconds per week.
library;

/// Fraction of the entered 1RM used as the training max.
const trainingMaxFraction = 0.9;

class ProgramSlot {
  const ProgramSlot(this.key,
      {this.main = false, this.sets = 3, this.reps, this.seconds, this.rest = 90});
  final String key;

  /// Main lifts follow the program's %-of-training-max scheme.
  final bool main;
  final int sets;
  final int? reps;
  final int? seconds;
  final int rest;
}

class ProgramDay {
  const ProgramDay(this.name, this.slots);
  final String name;
  final List<ProgramSlot> slots;
}

/// One week of the main-lift scheme.
class MainWeek {
  const MainWeek(this.percent, this.sets, this.reps);
  final double percent;
  final int sets;
  final int reps;
}

/// One week of accessory progression: absolute sets, plus extra reps/seconds.
class AccessoryWeek {
  const AccessoryWeek(this.sets, {this.extraReps = 0, this.extraSeconds = 0});
  final int sets;
  final int extraReps;
  final int extraSeconds;
}

class ProgramDef {
  const ProgramDef({
    required this.key,
    required this.name,
    required this.summary,
    required this.level,
    required this.equipment,
    required this.days,
    required this.accessoryWeeks,
    this.mainWeeks = const [],
  });
  final String key;
  final String name;
  final String summary;
  final String level;
  final String equipment;
  final List<ProgramDay> days;
  final List<MainWeek> mainWeeks;
  final List<AccessoryWeek> accessoryWeeks;

  int get weeks => accessoryWeeks.length;
  int get sessions => weeks * days.length;

  /// Exercise keys whose 1RM the program needs.
  Set<String> get mainLifts => {
        for (final d in days)
          for (final s in d.slots)
            if (s.main) s.key,
      };

  bool isDeload(int week) =>
      mainWeeks.isNotEmpty && mainWeeks[week].percent < 0.65;
}

/// What to do for one exercise in one session.
class Prescription {
  const Prescription({
    required this.key,
    required this.sets,
    this.reps,
    this.seconds,
    this.weight,
    this.percent,
    required this.rest,
  });
  final String key;
  final int sets;
  final int? reps;
  final int? seconds;

  /// Kg to load, when the main lift's 1RM is known.
  final double? weight;
  final double? percent;
  final int rest;
}

double roundTo(double kg, [double step = 2.5]) =>
    (kg / step).round() * step;

/// Prescriptions for [week]/[day] (both 0-based), given 1RMs by exercise key.
List<Prescription> prescribe(
    ProgramDef p, int week, int day, Map<String, double> oneRepMaxes) {
  final acc = p.accessoryWeeks[week];
  return [
    for (final s in p.days[day].slots)
      if (s.main && p.mainWeeks.isNotEmpty)
        () {
          final mw = p.mainWeeks[week];
          final orm = oneRepMaxes[s.key];
          return Prescription(
            key: s.key,
            sets: mw.sets,
            reps: mw.reps,
            percent: mw.percent,
            weight: orm == null
                ? null
                : roundTo(orm * trainingMaxFraction * mw.percent),
            rest: s.rest,
          );
        }()
      else
        Prescription(
          key: s.key,
          sets: (acc.sets + (s.sets - 3)).clamp(1, 10),
          reps: s.reps == null ? null : s.reps! + acc.extraReps,
          seconds: s.seconds == null ? null : s.seconds! + acc.extraSeconds,
          rest: s.rest,
        ),
  ];
}

const _dayLetters = ['A', 'B', 'C', 'D'];
String sessionLabel(ProgramDef p, int week, int day) =>
    'Week ${week + 1} · Day ${_dayLetters[day]}: ${p.days[day].name}';

const programLibrary = <ProgramDef>[
  ProgramDef(
    key: 'strength_foundations',
    name: 'Strength foundations',
    summary: 'Build real strength on the four big lifts with a simple '
        'percentage plan. Week 4 is a lighter recovery week; week 8 '
        'peaks heavy.',
    level: 'Intermediate',
    equipment: 'Gym: barbell, bench, cables',
    mainWeeks: [
      MainWeek(0.70, 3, 8),
      MainWeek(0.725, 3, 8),
      MainWeek(0.75, 4, 6),
      MainWeek(0.60, 2, 8), // recovery
      MainWeek(0.775, 4, 5),
      MainWeek(0.80, 4, 5),
      MainWeek(0.85, 5, 3),
      MainWeek(0.90, 3, 2),
    ],
    accessoryWeeks: [
      AccessoryWeek(3),
      AccessoryWeek(3, extraReps: 1),
      AccessoryWeek(3, extraReps: 2),
      AccessoryWeek(2),
      AccessoryWeek(4),
      AccessoryWeek(4, extraReps: 1),
      AccessoryWeek(4, extraReps: 2),
      AccessoryWeek(3),
    ],
    days: [
      ProgramDay('Squat + bench', [
        ProgramSlot('barbell_squat', main: true, rest: 180),
        ProgramSlot('bench_press', main: true, rest: 150),
        ProgramSlot('seated_cable_row', reps: 10),
        ProgramSlot('plank', seconds: 30, rest: 60),
      ]),
      ProgramDay('Deadlift + press', [
        ProgramSlot('deadlift', main: true, rest: 180),
        ProgramSlot('overhead_press', main: true, rest: 150),
        ProgramSlot('lat_pulldown', reps: 10),
        ProgramSlot('leg_raise', reps: 12, rest: 60),
      ]),
      ProgramDay('Volume', [
        ProgramSlot('barbell_squat', main: true, rest: 180),
        ProgramSlot('dumbbell_bench_press', reps: 10),
        ProgramSlot('romanian_deadlift', reps: 8),
        ProgramSlot('hip_thrust', reps: 10),
        ProgramSlot('face_pull', reps: 15, rest: 60),
      ]),
    ],
  ),
  ProgramDef(
    key: 'dumbbell_home',
    name: 'Dumbbells at home',
    summary: 'Three full-body sessions a week with just a pair of dumbbells. '
        'Reps and sets climb each week; the last week eases off.',
    level: 'Beginner–intermediate',
    equipment: 'Dumbbells',
    accessoryWeeks: [
      AccessoryWeek(3),
      AccessoryWeek(3, extraReps: 2, extraSeconds: 5),
      AccessoryWeek(4, extraSeconds: 5),
      AccessoryWeek(4, extraReps: 2, extraSeconds: 10),
      AccessoryWeek(4, extraReps: 4, extraSeconds: 15),
      AccessoryWeek(3),
    ],
    days: [
      ProgramDay('Full body A', [
        ProgramSlot('goblet_squat', reps: 10),
        ProgramSlot('push_up', reps: 8),
        ProgramSlot('dumbbell_row', reps: 10),
        ProgramSlot('dumbbell_rdl', reps: 10),
        ProgramSlot('plank', seconds: 30, rest: 45),
      ]),
      ProgramDay('Full body B', [
        ProgramSlot('dumbbell_lunge', reps: 8),
        ProgramSlot('shoulder_press_db', reps: 10),
        ProgramSlot('glute_bridge', reps: 15),
        ProgramSlot('bicep_curl', reps: 10, rest: 60),
        ProgramSlot('russian_twist', reps: 16, rest: 45),
      ]),
      ProgramDay('Full body C', [
        ProgramSlot('goblet_squat', reps: 12),
        ProgramSlot('dumbbell_row', reps: 12),
        ProgramSlot('knee_push_up', reps: 12),
        ProgramSlot('lateral_raise', reps: 12, rest: 60),
        ProgramSlot('overhead_tricep_extension', reps: 10, rest: 60),
        ProgramSlot('dead_bug', reps: 10, rest: 45),
      ]),
    ],
  ),
  ProgramDef(
    key: 'bodyweight_start',
    name: 'Bodyweight start',
    summary: 'A gentle first month: no equipment, short sessions, and a '
        'little more each week.',
    level: 'Beginner',
    equipment: 'None',
    accessoryWeeks: [
      AccessoryWeek(2),
      AccessoryWeek(3),
      AccessoryWeek(3, extraReps: 2, extraSeconds: 10),
      AccessoryWeek(3, extraReps: 4, extraSeconds: 15),
    ],
    days: [
      ProgramDay('Day A', [
        ProgramSlot('bodyweight_squat', reps: 12, rest: 45),
        ProgramSlot('knee_push_up', reps: 8, rest: 45),
        ProgramSlot('glute_bridge', reps: 15, rest: 45),
        ProgramSlot('bird_dog', reps: 10, rest: 30),
        ProgramSlot('plank', seconds: 20, rest: 30),
      ]),
      ProgramDay('Day B', [
        ProgramSlot('step_up', reps: 10, rest: 45),
        ProgramSlot('wall_push_up', reps: 12, rest: 45),
        ProgramSlot('side_leg_raise', reps: 12, rest: 30),
        ProgramSlot('dead_bug', reps: 10, rest: 30),
        ProgramSlot('side_plank', seconds: 20, rest: 30),
      ]),
      ProgramDay('Day C', [
        ProgramSlot('walking_lunge', reps: 10, rest: 45),
        ProgramSlot('knee_push_up', reps: 8, rest: 45),
        ProgramSlot('mountain_climbers', reps: 20, rest: 45),
        ProgramSlot('bicycle_crunch', reps: 16, rest: 30),
        ProgramSlot('plank', seconds: 20, rest: 30),
      ]),
    ],
  ),
  ProgramDef(
    key: 'glutes_core',
    name: 'Glutes and core',
    summary: 'Six weeks of lower-body and core work with a band and '
        'dumbbells: bridges, hinges, squats and steady core holds.',
    level: 'All levels',
    equipment: 'Dumbbells, resistance band',
    accessoryWeeks: [
      AccessoryWeek(3),
      AccessoryWeek(3, extraReps: 2, extraSeconds: 5),
      AccessoryWeek(4, extraSeconds: 5),
      AccessoryWeek(4, extraReps: 2, extraSeconds: 10),
      AccessoryWeek(4, extraReps: 4, extraSeconds: 15),
      AccessoryWeek(3),
    ],
    days: [
      ProgramDay('Glutes + core', [
        ProgramSlot('glute_bridge', reps: 15, rest: 60),
        ProgramSlot('dumbbell_rdl', reps: 10),
        ProgramSlot('side_leg_raise', reps: 15, rest: 45),
        ProgramSlot('glute_kickback', reps: 15, rest: 45),
        ProgramSlot('dead_bug', reps: 10, rest: 45),
        ProgramSlot('plank', seconds: 30, rest: 45),
      ]),
      ProgramDay('Legs + obliques', [
        ProgramSlot('goblet_squat', reps: 12),
        ProgramSlot('step_up', reps: 10),
        ProgramSlot('thigh_squeeze', seconds: 30, rest: 30),
        ProgramSlot('mini_squat_squeeze', reps: 15, rest: 45),
        ProgramSlot('russian_twist', reps: 16, rest: 45),
        ProgramSlot('side_plank', seconds: 20, rest: 30),
      ]),
      ProgramDay('Full lower + back', [
        ProgramSlot('dumbbell_lunge', reps: 10),
        ProgramSlot('glute_bridge', reps: 20, rest: 60),
        ProgramSlot('band_row', reps: 12, rest: 60),
        ProgramSlot('leg_raise', reps: 12, rest: 45),
        ProgramSlot('mountain_climbers', reps: 20, rest: 45),
        ProgramSlot('bird_dog', reps: 10, rest: 30),
      ]),
    ],
  ),
];

ProgramDef? programByKey(String key) =>
    programLibrary.where((p) => p.key == key).firstOrNull;
