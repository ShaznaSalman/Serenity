import 'package:drift/drift.dart' show Value;

import '../../core/database/app_database.dart';

/// A ready-made routine the user can add and then edit freely.
class RoutineTemplate {
  const RoutineTemplate({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.description,
    required this.steps,
  });
  final String id;
  final String name;
  final String emoji;
  final int color;
  final String description;
  final List<StepTemplate> steps;

  bool get isDayPlan => steps.any((s) => s.time != null || s.anchor != null);
}

class StepTemplate {
  const StepTemplate(
    this.title, {
    this.time,
    this.anchor,
    this.offset = 0,
    this.seconds,
    this.note,
    this.link,
  });
  final String title;

  /// "HH:MM" fixed time (also the fallback for anchored steps).
  final String? time;
  final String? anchor;
  final int offset;
  final int? seconds;
  final String? note;
  final String? link;

  int? get minutes {
    if (time == null) return null;
    final p = time!.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }
}

/// Inserts [t] as a new routine. Returns the new routine id.
Future<int> installTemplate(AppDatabase db, RoutineTemplate t) {
  return db.createRoutine(
    RoutinesCompanion.insert(
      name: t.name,
      emoji: Value(t.emoji),
      colorValue: t.color,
      createdAt: DateTime.now(),
    ),
    [
      for (final s in t.steps)
        RoutineStepsCompanion.insert(
          routineId: 0, // replaced by createRoutine
          position: 0, // replaced by createRoutine
          title: s.title,
          note: Value(s.note),
          durationSeconds: Value(s.seconds),
          timeOfDay: Value(s.minutes),
          anchor: Value(s.anchor),
          offsetMinutes: Value(s.offset),
          link: Value(s.link),
        ),
    ],
  );
}

const routineTemplates = <RoutineTemplate>[
  RoutineTemplate(
    id: 'early_riser',
    name: 'Early riser day',
    emoji: '🌅',
    color: 0xFF4E9B8F,
    description: 'A full day from 4:15 am to 10 pm: worship, yoga, study, '
        'meals and self-care. Prayer steps follow your real prayer times.',
    steps: [
      StepTemplate('Wake up', time: '04:15'),
      StepTemplate('Herbal drink 1',
          time: '04:20', note: 'Chew 7 black seeds, first thing'),
      StepTemplate('Tahajjud', time: '04:20', note: '4 rakah'),
      StepTemplate('Recite Quran',
          time: '04:30', note: 'Half a juz', link: '/faith/quran'),
      StepTemplate('Sunnah before Fajr',
          time: '04:45', anchor: 'fajr', offset: -5, note: '2 rakah'),
      StepTemplate('Fajr', time: '04:50', anchor: 'fajr', note: '2 rakah'),
      StepTemplate('Herbal drink 2',
          time: '05:00', note: 'Cinnamon powder + hot water, empty stomach'),
      StepTemplate('Sun Salutation',
          time: '05:00',
          note: '5 rounds',
          link: '/body/yoga/flows/sun_salutation'),
      StepTemplate('Yoga flow',
          time: '05:10',
          seconds: 20 * 60,
          link: '/body/yoga/flows/main_flow'),
      StepTemplate('Face yoga',
          time: '05:30',
          seconds: 5 * 60,
          link: '/body/yoga/flows/face_yoga'),
      StepTemplate('Guided yoga', time: '05:40', seconds: 10 * 60),
      StepTemplate('Skipping', time: '05:50', seconds: 5 * 60),
      StepTemplate('Get ready', time: '06:00'),
      StepTemplate('Study', time: '06:30'),
      StepTemplate('Black coffee', time: '07:00', note: 'No sugar, no milk'),
      StepTemplate('Dhuha', time: '07:15', note: '2 rakah'),
      StepTemplate('Study', time: '07:30'),
      StepTemplate('Check planners', time: '08:15'),
      StepTemplate('Work / meeting', time: '09:00'),
      StepTemplate('Study / develop / lecture', time: '09:30'),
      StepTemplate('Sunnah before Dhuhr',
          time: '12:00', anchor: 'dhuhr', offset: -15, note: '4 rakah'),
      StepTemplate('Dhuhr', time: '12:15', anchor: 'dhuhr', note: '4 rakah'),
      StepTemplate('Sunnah after Dhuhr',
          time: '12:20', anchor: 'dhuhr', offset: 5, note: '2 rakah'),
      StepTemplate('Meal 1',
          time: '13:00',
          note: '1 spoon rice, 1 piece meat, veggies, cucumber salad'),
      StepTemplate('Study / develop / lecture', time: '13:30'),
      StepTemplate('Asr', time: '15:30', anchor: 'asr', note: '4 rakah'),
      StepTemplate('Snack 1',
          time: '15:45', note: 'Handful of nuts, very small portion'),
      StepTemplate('Warm-up and stretches', time: '17:00', seconds: 10 * 60),
      StepTemplate('Workout', time: '17:10', seconds: 35 * 60),
      StepTemplate('Snack 2',
          time: '18:10', note: 'Fruit, 3 crackers, a sliver of cheese'),
      StepTemplate('Maghrib',
          time: '18:30', anchor: 'maghrib', note: '3 rakah'),
      StepTemplate('Sunnah after Maghrib',
          time: '18:35', anchor: 'maghrib', offset: 5, note: '2 rakah'),
      StepTemplate('Recite Quran',
          time: '18:40',
          anchor: 'maghrib',
          offset: 10,
          note: 'Half a juz',
          link: '/faith/quran'),
      StepTemplate('Herbal drink 3',
          time: '19:00', note: 'Goraka mix + lots of water, 1 hr before meal'),
      StepTemplate('Isha', time: '19:30', anchor: 'isha', note: '4 rakah'),
      StepTemplate('Sunnah after Isha',
          time: '19:40', anchor: 'isha', offset: 10, note: '2 rakah'),
      StepTemplate('Study / class', time: '19:45'),
      StepTemplate('Meal 2', time: '20:00'),
      StepTemplate('Weigh in', time: '20:15'),
      StepTemplate('Bedtime yoga',
          time: '20:30',
          seconds: 10 * 60,
          link: '/body/yoga/flows/bedtime'),
      StepTemplate('Honey lemon tea',
          time: '20:45', note: '1 tsp lemon + ½ tsp honey + warm water'),
      StepTemplate('Study', time: '21:00'),
      StepTemplate('Witr', time: '21:30', note: '3 rakah'),
      StepTemplate('Relax', time: '21:40'),
      StepTemplate('Self-care', time: '21:45'),
      StepTemplate('Sleep', time: '22:00'),
    ],
  ),
  RoutineTemplate(
    id: 'morning',
    name: 'Morning routine',
    emoji: '☀️',
    color: 0xFFE9A23B,
    description: 'Wake the body up gently: warm drink, sun salutation, '
        'face yoga, skipping and skincare.',
    steps: [
      StepTemplate('Warm drink',
          seconds: 60, note: 'Cinnamon powder in hot water, empty stomach'),
      StepTemplate('Sun Salutation',
          seconds: 5 * 60,
          note: '5 rounds of the 12-pose flow',
          link: '/body/yoga/flows/sun_salutation'),
      StepTemplate('Face yoga',
          seconds: 5 * 60,
          note: 'Cheek puff, fish face, tongue stretch, kiss the sky, '
              'forehead smoother, jaw release'),
      StepTemplate('Skipping',
          seconds: 5 * 60,
          note: 'Comfortable pace, land softly, turn the rope with your wrists'),
      StepTemplate('Wash face',
          seconds: 60, note: 'Face wash or glycerine soap'),
      StepTemplate('Tone and moisturise',
          seconds: 2 * 60, note: 'Aloe gel, then face cream'),
      StepTemplate('Lips and hair', seconds: 2 * 60),
      StepTemplate('Brush teeth and mouthwash', seconds: 3 * 60),
    ],
  ),
  RoutineTemplate(
    id: 'wind_down',
    name: 'Evening wind-down',
    emoji: '🌙',
    color: 0xFF6C63B5,
    description: 'Cleanse, care and relax into sleep with bedtime yoga '
        'and box breathing.',
    steps: [
      StepTemplate('Cleanse face',
          seconds: 2 * 60, note: 'Soap or micellar water'),
      StepTemplate('Moisturise', seconds: 2 * 60),
      StepTemplate('Lip balm', seconds: 30),
      StepTemplate('Brush teeth and mouthwash', seconds: 3 * 60),
      StepTemplate("Child's pose",
          seconds: 2 * 60, note: 'Knees wide, arms forward, breathe deeply'),
      StepTemplate('Seated forward fold',
          seconds: 2 * 60, note: 'Inhale to lengthen, exhale to fold'),
      StepTemplate('Legs up the wall',
          seconds: 5 * 60, note: 'Slow, calm breathing'),
      StepTemplate('Box breathing',
          seconds: 5 * 60,
          note: 'In 4 s, hold 4 s, out 4 s, hold 4 s',
          link: '/breathing'),
    ],
  ),
  RoutineTemplate(
    id: 'hourly',
    name: 'Hourly movement break',
    emoji: '⏱️',
    color: 0xFFD0646B,
    description: 'Five low-impact minutes, no equipment. Repeat every hour '
        'or two while studying.',
    steps: [
      StepTemplate('Toe touches',
          seconds: 40, note: '10 reps. Hinge at the hips, reach for your toes'),
      StepTemplate('Standing knee raises',
          seconds: 40, note: '10 each side, core tight'),
      StepTemplate('Standing oblique crunch',
          seconds: 40, note: '10 each side, elbow to same-side knee'),
      StepTemplate('Wall push-ups',
          seconds: 40, note: '10 reps, body straight'),
      StepTemplate('Arm raises / shoulder circles',
          seconds: 40, note: '10 each'),
      StepTemplate('Glute squeeze + mini squat',
          seconds: 40, note: '10 reps'),
      StepTemplate('Standing glute kickbacks',
          seconds: 40, note: '10 each leg'),
      StepTemplate('Standing cat–cow',
          seconds: 40, note: '10 slow rounds'),
      StepTemplate('Forward fold',
          seconds: 30, note: 'Relax your neck and lower back'),
    ],
  ),
];
