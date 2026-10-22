/// Key poses for every exercise and yoga pose, drawn for Serenity.
/// Looked up by exercise key or yoga pose key.
library;

import 'figure.dart';

// ---------------------------------------------------------- shared poses
const _stand = Fig(0, .91, 90, h: (.04, .88), f: (0, .06));
const _standF = Fig(0, .91, 90, h: (.24, .85), f: (.12, .06));
const _squat = Fig(-.28, .48, 58, h: (.48, .98), f: (0, .06), hd: 15);
const _fold = Fig(-.13, .88, -42, h: (.22, .05), f: (0, .06), c: .03, hd: -25);
const _fours = Fig(-.3, .5, 0, h: (.21, .04), f: (-.72, .06));
const _plankHigh = Fig(-.13, .47, 9, h: (.37, .04), f: (-.92, .13));
const _kneeUpA = Fig(0, .91, 90,
    h: (-.22, 1.0), h2: (.33, 1.12), f: (.4, .5), f2: (0, .06));
const _kneeUpB = Fig(0, .91, 90,
    h: (.33, 1.12), h2: (-.22, 1.0), f: (0, .06), f2: (.4, .5));
const _splitUp = Fig(0, .76, 90, h: (.03, .74), f: (.4, .06), f2: (-.42, .14));
const _splitDown =
    Fig(0, .5, 90, h: (.03, .5), f: (.4, .06), f2: (-.42, .14));
const _supine = Fig(.04, .1, 180, h: (.07, .06), f: (.46, .06));
const _bridgeUp = Fig(-.02, .34, 209, h: (.07, .05), f: (.46, .06), hd: -29);
const _bench = [Prop.box(-.75, .38, 1.05, .07), Prop.line(-.6, 0, -.6, .38), Prop.line(.15, 0, .15, .38)];
const _seat = [Prop.box(-.28, .38, .42, .07), Prop.line(-.07, 0, -.07, .38)];
const _wall = [Prop.line(.74, 0, .74, 1.8)];

const moves = <String, Move>{
  // -------------------------------------------------------------- warm-up
  'march_in_place': Move([_kneeUpA, _kneeUpB], secs: 1.6),
  'arm_circles': Move([
    Fig(0, .91, 90, h: (.67, 1.55), f: (.12, .06)),
    Fig(0, .91, 90, h: (.71, 1.38), f: (.12, .06)),
    Fig(0, .91, 90, h: (.67, 1.2), f: (.12, .06)),
    Fig(0, .91, 90, h: (.6, 1.38), f: (.12, .06)),
  ], front: true, secs: 2),
  'leg_swings': Move([
    Fig(0, .91, 92, h: (.1, .9), h2: (.42, 1.15), f: (.58, .33), f2: (0, .06)),
    Fig(0, .91, 86, h: (.1, .9), h2: (.42, 1.15), f: (-.5, .25), f2: (0, .06)),
  ], secs: 2),
  'jumping_jacks': Move([
    _standF,
    Fig(0, .9, 90, h: (.16, 1.9), f: (.42, .1)),
  ], front: true, secs: 1.3),
  'torso_twists': Move([
    Fig(0, .91, 90, h: (.6, 1.25), h2: (.2, 1.2), f: (.18, .06)),
    Fig(0, .91, 90, h: (-.2, 1.2), h2: (-.6, 1.25), f: (.18, .06)),
  ], front: true, secs: 2),
  'lunge_with_reach': Move([
    _splitUp,
    Fig(0, .5, 90, h: (.06, 1.53), f: (.4, .06), f2: (-.42, .14)),
  ]),

  // ------------------------------------------------------------ stretches
  'hamstring_stretch': Move([
    Fig(-.16, .84, 32, h: (.48, .68), f: (.45, .08), f2: (-.2, .06)),
  ]),
  'quad_stretch': Move([
    Fig(0, .91, 90,
        h: (-.2, .9), h2: (.4, 1.15), f: (-.2, .87), f2: (0, .06)),
  ]),
  'calf_stretch': Move([
    Fig(.02, .82, 74, h: (.68, 1.2), f: (.3, .06), f2: (-.42, .06)),
  ], props: _wall),
  'chest_stretch': Move([
    Fig(0, .91, 88, h: (-.5, 1.38), h2: (.05, .88), f: (.12, .06), f2: (-.1, .06)),
  ], props: [Prop.line(-.57, 0, -.57, 1.8)]),
  'shoulder_stretch': Move([
    Fig(0, .91, 90, h: (-.34, 1.3), h2: (-.06, 1.34), f: (.12, .06)),
  ], front: true),
  'hip_flexor_stretch': Move([
    Fig(.04, .48, 93, h: (.32, .58), f: (.42, .06), f2: (-.72, .06)),
  ]),
  'glute_stretch': Move([
    Fig(0, .1, 178, h: (-.08, .45), f: (.0, .52), f2: (.3, .62)),
  ]),
  'cat_cow': Move([
    Fig(-.3, .5, 0, h: (.21, .04), f: (-.72, .06), c: .12, hd: -55),
    Fig(-.3, .5, 0, h: (.21, .04), f: (-.72, .06), c: -.09, hd: 45),
  ], secs: 5),
  'childs_pose': Move([
    Fig(-.36, .27, -10, h: (.65, .05), f: (-.55, .06), c: .05),
  ]),
  'standing_forward_fold': Move([_fold]),

  // ----------------------------------------------------------------- core
  'crunch': Move([
    Fig(.04, .1, 180, h: (-.56, .24), f: (.46, .06)),
    Fig(.04, .1, 152, h: (-.46, .46), f: (.46, .06), c: .04, hd: -14),
  ]),
  'machine_crunch': Move([
    Fig(-.05, .55, 90, h: (.12, 1.2), f: (.35, .06)),
    Fig(-.05, .55, 52, h: (.38, 1.02), f: (.35, .06), c: .05),
  ], props: _seat),
  'leg_raise': Move([
    Fig(.04, .1, 180, h: (.07, .06), f: (.88, .13)),
    Fig(.04, .1, 180, h: (.07, .06), f: (.1, .94)),
  ], secs: 3.2),
  'hanging_knee_raise': Move([
    Fig(0, .98, 90, h: (0, 2.0), f: (-.02, .14)),
    Fig(0, .98, 97, h: (0, 2.0), f: (.34, .74)),
  ], props: [Prop.line(-.3, 2.04, .3, 2.04)]),
  'mountain_climbers': Move([
    Fig(-.13, .5, 6, h: (.37, .04), f: (.02, .22), f2: (-.92, .13)),
    Fig(-.13, .5, 6, h: (.37, .04), f: (-.92, .13), f2: (.02, .22)),
  ], secs: 1.2),
  'russian_twist': Move([
    Fig(0, .1, 122, h: (.2, .56), h2: (.2, .56), f: (.5, .2)),
    Fig(0, .1, 118, h: (-.02, .2), h2: (.0, .22), f: (.5, .2)),
  ], secs: 1.8),
  'plank': Move([
    Fig(-.15, .33, 6, h: (.6, .05), f: (-.97, .13)),
  ]),
  'side_plank': Move([
    Fig(-.1, .4, 22, h: (.37, 1.12), h2: (.38, .05), f: (-.91, .08)),
  ]),
  'bicycle_crunch': Move([
    Fig(0, .1, 153, h: (-.5, .45), f: (.2, .52), f2: (.8, .3), c: .04),
    Fig(0, .1, 153, h: (-.5, .45), f: (.8, .3), f2: (.2, .52), c: .04),
  ], secs: 1.8),
  'dead_bug': Move([
    Fig(0, .1, 180, h: (-.5, .63), f: (.42, .55)),
    Fig(0, .1, 180, h: (-1.0, .2), h2: (-.5, .63), f: (.42, .55), f2: (.84, .16)),
    Fig(0, .1, 180, h: (-.5, .63), f: (.42, .55)),
    Fig(0, .1, 180, h: (-.5, .63), h2: (-1.0, .2), f: (.84, .16), f2: (.42, .55)),
  ], secs: 6),
  'bird_dog': Move([
    _fours,
    Fig(-.3, .5, 2, h: (.73, .56), h2: (.21, .04), f: (-.72, .06), f2: (-1.15, .55)),
    _fours,
    Fig(-.3, .5, 2, h: (.21, .04), h2: (.73, .56), f: (-1.15, .55), f2: (-.72, .06)),
  ], secs: 7),
  'standing_oblique_crunch': Move([
    Fig(0, .91, 90, h: (.26, 1.62), f: (.14, .06)),
    Fig(0, .91, 76, h: (.4, 1.5), h2: (-.12, 1.68), f: (.4, .55), f2: (-.1, .06)),
    Fig(0, .91, 90, h: (.26, 1.62), f: (.14, .06)),
    Fig(0, .91, 104, h: (.12, 1.68), h2: (-.4, 1.5), f: (.1, .06), f2: (-.4, .55)),
  ], front: true, secs: 4),
  'standing_knee_raise': Move([
    _stand,
    Fig(0, .91, 90, h: (.35, 1.0), f: (.38, .52), f2: (0, .06)),
    _stand,
    Fig(0, .91, 90, h: (.35, 1.0), f: (0, .06), f2: (.38, .52)),
  ], secs: 4),
  'toe_touches': Move([
    Fig(0, .91, 90, h: (.04, 1.93), f: (0, .06)),
    _fold,
  ], secs: 3.4),

  // ----------------------------------------------------------- lower body
  'bodyweight_squat': Move([
    Fig(0, .91, 90, h: (.4, 1.3), f: (0, .06)),
    _squat,
  ]),
  'goblet_squat': Move([
    Fig(0, .91, 90, h: (.2, 1.2), f: (0, .06)),
    Fig(-.26, .46, 64, h: (.16, .74), f: (0, .06)),
  ], hold: Hold.dumbbell),
  'barbell_squat': Move([
    Fig(0, .91, 86, h: (.11, 1.3), f: (0, .06)),
    Fig(-.28, .48, 55, h: (.11, .8), f: (0, .06), hd: 15),
  ], hold: Hold.backBar),
  'front_squat': Move([
    Fig(0, .91, 90, h: (.13, 1.42), f: (0, .06)),
    Fig(-.26, .46, 70, h: (.04, .97), f: (0, .06)),
  ], hold: Hold.barbell),
  'leg_press': Move([
    Fig(-.2, .36, 132, h: (-.2, .42), f: (.14, .72)),
    Fig(-.2, .36, 132, h: (-.2, .42), f: (.4, .94)),
  ], props: [Prop.line(-.7, .85, -.12, .24), Prop.line(-.3, .26, .05, .26)]),
  'leg_extension': Move([
    Fig(-.1, .55, 95, h: (-.12, .5), f: (.32, .14)),
    Fig(-.1, .55, 95, h: (-.12, .5), f: (.75, .56)),
  ], props: _seat),
  'lying_leg_curl': Move([
    Fig(0, .55, 0, h: (.58, .3), f: (-.85, .56)),
    Fig(0, .55, 0, h: (.58, .3), f: (-.42, .96)),
  ], props: [Prop.box(-.5, .38, 1.15, .07), Prop.line(-.35, 0, -.35, .38), Prop.line(.5, 0, .5, .38)]),
  'romanian_deadlift': Move([
    Fig(0, .91, 90, h: (.1, .88), f: (0, .06)),
    Fig(-.24, .84, 14, h: (.12, .47), f: (0, .06), hd: 10),
  ], hold: Hold.barbell),
  'dumbbell_rdl': Move([
    Fig(0, .91, 90, h: (.1, .88), f: (0, .06)),
    Fig(-.24, .84, 14, h: (.12, .47), f: (0, .06), hd: 10),
  ], hold: Hold.dumbbell),
  'deadlift': Move([
    Fig(-.27, .55, 27, h: (.13, .25), f: (0, .06), hd: 15),
    Fig(0, .91, 90, h: (.1, .88), f: (0, .06)),
  ], hold: Hold.barbell),
  'walking_lunge': Move([_splitUp, _splitDown]),
  'dumbbell_lunge': Move([_splitUp, _splitDown], hold: Hold.dumbbell),
  'bulgarian_split_squat': Move([
    Fig(0, .82, 86, h: (.04, .8), f: (.2, .06), f2: (-.58, .5)),
    Fig(-.02, .52, 80, h: (.07, .5), f: (.2, .06), f2: (-.58, .5)),
  ], hold: Hold.dumbbell, props: [Prop.box(-.95, .36, .5, .08), Prop.line(-.7, 0, -.7, .36)]),
  'step_up': Move([
    Fig(-.02, .9, 82, h: (.1, .88), f: (.38, .36), f2: (-.05, .06)),
    Fig(.32, 1.2, 90, h: (.36, 1.18), f: (.36, .36), f2: (.28, .36)),
  ], props: [Prop.box(.18, 0, .5, .3)]),
  'glute_bridge': Move([_supine, _bridgeUp]),
  'hip_thrust': Move([
    Fig(0, .22, 140, h: (.02, .38), f: (.5, .06)),
    Fig(.1, .5, 180, h: (.08, .62), f: (.5, .06), hd: -15),
  ], hold: Hold.barbell, props: [Prop.box(-.85, .34, .45, .08), Prop.line(-.62, 0, -.62, .34)]),
  'side_leg_raise': Move([
    Fig(0, .12, 178, h: (.03, .07), f: (.85, .2), f2: (.85, .08)),
    Fig(0, .12, 178, h: (.03, .07), f: (.66, .66), f2: (.85, .08)),
  ]),
  'glute_kickback': Move([
    Fig(0, .91, 84, h: (.5, 1.12), f: (0, .1), f2: (0, .06)),
    Fig(0, .91, 78, h: (.5, 1.12), f: (-.56, .28), f2: (0, .06)),
  ], props: [Prop.line(.54, 0, .54, 1.12), Prop.line(.54, .5, .85, .5), Prop.line(.85, 0, .85, .5)]),
  'thigh_squeeze': Move([
    Fig(0, .56, 90, h: (.24, .55), f: (.17, .06)),
    Fig(0, .56, 90, h: (.24, .55), f: (.1, .06)),
  ], front: true, thigh: .14, hold: Hold.block, secs: 3, props: [Prop.box(-.28, .38, .56, .07)]),
  'hip_abduction_machine': Move([
    Fig(0, .56, 90, h: (.26, .55), f: (.12, .06)),
    Fig(0, .56, 90, h: (.26, .55), f: (.45, .12)),
  ], front: true, thigh: .2, props: [Prop.box(-.28, .38, .56, .07)]),
  'hip_adduction_machine': Move([
    Fig(0, .56, 90, h: (.26, .55), f: (.45, .12)),
    Fig(0, .56, 90, h: (.26, .55), f: (.12, .06)),
  ], front: true, thigh: .2, props: [Prop.box(-.28, .38, .56, .07)]),
  'calf_raise': Move([
    _stand,
    Fig(0, 1.0, 90, h: (.04, .97), f: (0, .15)),
  ], secs: 2),
  'seated_calf_raise': Move([
    Fig(-.2, .52, 92, h: (.15, .62), f: (.2, .06)),
    Fig(-.2, .52, 92, h: (.15, .68), f: (.2, .15)),
  ], secs: 2, props: [Prop.box(-.42, .36, .4, .07), Prop.line(-.22, 0, -.22, .36)]),
  'mini_squat_squeeze': Move([
    Fig(-.12, .74, 74, h: (.35, 1.1), f: (0, .06)),
    Fig(.03, .91, 92, h: (.1, .9), f: (0, .06)),
  ], secs: 2),
  'kettlebell_swing': Move([
    Fig(-.25, .78, 22, h: (-.02, .6), f: (0, .06), hd: 10),
    Fig(0, .91, 90, h: (.53, 1.38), f: (0, .06)),
  ], hold: Hold.kettlebell, secs: 1.8),

  // ----------------------------------------------------------- upper body
  'push_up': Move([
    _plankHigh,
    Fig(-.13, .24, 2, h: (.37, .04), f: (-.92, .13)),
  ]),
  'knee_push_up': Move([
    Fig(-.12, .38, 13, h: (.39, .04), f: (-.8, .3)),
    Fig(-.12, .22, 2, h: (.39, .04), f: (-.82, .3)),
  ]),
  'wall_push_up': Move([
    Fig(-.02, .9, 81, h: (.6, 1.36), f: (-.16, .06)),
    Fig(.1, .88, 70, h: (.6, 1.36), f: (-.16, .06)),
  ], props: [Prop.line(.66, 0, .66, 1.8)]),
  'bench_press': Move([
    Fig(.15, .54, 180, h: (-.33, 1.06), f: (.45, .06)),
    Fig(.15, .54, 180, h: (-.28, .7), f: (.45, .06)),
  ], hold: Hold.barbell, props: _bench),
  'dumbbell_bench_press': Move([
    Fig(.15, .54, 180, h: (-.33, 1.06), f: (.45, .06)),
    Fig(.15, .54, 180, h: (-.28, .68), f: (.45, .06)),
  ], hold: Hold.dumbbell, props: _bench),
  'incline_dumbbell_press': Move([
    Fig(.1, .5, 145, h: (-.25, 1.31), f: (.45, .06)),
    Fig(.1, .5, 145, h: (-.1, .92), f: (.45, .06)),
  ], hold: Hold.dumbbell, props: [Prop.line(-.62, .9, -.02, .42), Prop.line(0, .4, .25, .4), Prop.line(0, 0, 0, .4)]),
  'chest_press_machine': Move([
    Fig(-.1, .55, 92, h: (.14, .98), f: (.3, .06)),
    Fig(-.1, .55, 92, h: (.41, 1.0), f: (.3, .06)),
  ], props: [Prop.box(-.32, .38, .42, .07), Prop.line(-.28, .4, -.28, 1.15), Prop.line(-.1, 0, -.1, .38)]),
  'chest_fly': Move([
    Fig(0, .91, 90, h: (.68, 1.36), f: (.17, .055)),
    Fig(0, .91, 90, h: (.07, 1.32), f: (.17, .055)),
  ], front: true, top: true, hold: Hold.dumbbell),
  'cable_crossover': Move([
    Fig(0, .91, 90, h: (.62, 1.62), f: (.14, .06)),
    Fig(0, .91, 90, h: (.07, 1.02), f: (.14, .06)),
  ], front: true, props: [Prop.cable(.95, 1.95), Prop.line(.95, 0, .95, 1.95), Prop.line(-.95, 0, -.95, 1.95)]),
  'pull_up': Move([
    Fig(0, .98, 90, h: (.32, 1.98), f: (.09, .12)),
    Fig(0, 1.34, 90, h: (.32, 1.98), f: (.09, .48)),
  ], front: true, props: [Prop.line(-.6, 2.0, .6, 2.0)]),
  'lat_pulldown': Move([
    Fig(0, .56, 90, h: (.42, 1.5), f: (.16, .06)),
    Fig(0, .56, 90, h: (.34, 1.08), f: (.16, .06)),
  ], front: true, thigh: .14, props: [Prop.cable(.0, 2.0), Prop.box(-.28, .38, .56, .07)]),
  'seated_cable_row': Move([
    Fig(-.3, .24, 84, h: (.25, .68), f: (.5, .2)),
    Fig(-.3, .24, 96, h: (-.14, .52), f: (.5, .2)),
  ], props: [Prop.cable(.95, .55), Prop.box(-.5, .08, .4, .07), Prop.line(.95, 0, .95, 1.2)]),
  'band_row': Move([
    Fig(0, .89, 90, h: (.5, 1.2), f: (.06, .06), f2: (-.08, .06)),
    Fig(0, .89, 92, h: (.12, 1.1), f: (.06, .06), f2: (-.08, .06)),
  ], props: [Prop.cable(.95, 1.15), Prop.line(.95, 0, .95, 1.6)]),
  'dumbbell_row': Move([
    Fig(-.3, .84, 10, h: (.2, .4), h2: (.3, .5), f: (-.3, .06), f2: (-.05, .5)),
    Fig(-.3, .84, 10, h: (.02, .8), h2: (.3, .5), f: (-.3, .06), f2: (-.05, .5)),
  ], hold: Hold.dumbbell, props: [Prop.box(-.4, .38, .95, .07), Prop.line(-.25, 0, -.25, .38), Prop.line(.42, 0, .42, .38)]),
  'barbell_row': Move([
    Fig(-.2, .8, 25, h: (.27, .48), f: (0, .06), hd: 10),
    Fig(-.2, .8, 25, h: (.05, .8), f: (0, .06), hd: 10),
  ], hold: Hold.barbell),
  'face_pull': Move([
    Fig(0, .91, 90, h: (.53, 1.46), f: (.06, .06), f2: (-.08, .06)),
    Fig(0, .91, 94, h: (.16, 1.55), f: (.06, .06), f2: (-.08, .06)),
  ], props: [Prop.cable(.95, 1.55), Prop.line(.95, 0, .95, 1.8)]),
  'band_pull_apart': Move([
    Fig(0, .91, 90, h: (.2, 1.34), f: (.14, .06)),
    Fig(0, .91, 90, h: (.7, 1.38), f: (.14, .06)),
  ], front: true, hold: Hold.band),
  'back_extension': Move([
    Fig(0, .78, -42, h: (.3, .52), f: (-.6, .2)),
    Fig(0, .78, 42, h: (.28, 1.0), f: (-.6, .2)),
  ], secs: 3.2, props: [Prop.line(-.1, .56, .06, .72), Prop.line(0, 0, 0, .62), Prop.line(-.62, .08, 0, .08)]),
  'shoulder_press_db': Move([
    Fig(0, .91, 90, h: (.38, 1.5), f: (.14, .06)),
    Fig(0, .91, 90, h: (.2, 1.9), f: (.14, .06)),
  ], front: true, hold: Hold.dumbbell),
  'overhead_press': Move([
    Fig(0, .91, 90, h: (.28, 1.42), f: (.14, .06)),
    Fig(0, .91, 90, h: (.28, 1.89), f: (.14, .06)),
  ], front: true, hold: Hold.barbell),
  'shoulder_press_machine': Move([
    Fig(0, .56, 90, h: (.38, 1.12), f: (.16, .06)),
    Fig(0, .56, 90, h: (.28, 1.53), f: (.16, .06)),
  ], front: true, thigh: .14, props: [Prop.box(-.28, .38, .56, .07), Prop.line(.38, .4, .38, 1.12), Prop.line(-.38, .4, -.38, 1.12)]),
  'lateral_raise': Move([
    Fig(0, .91, 90, h: (.24, .85), f: (.12, .06)),
    Fig(0, .91, 90, h: (.69, 1.38), f: (.12, .06)),
  ], front: true, hold: Hold.dumbbell),
  'front_raise': Move([
    Fig(0, .91, 90, h: (.08, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.53, 1.4), f: (0, .06)),
  ], hold: Hold.dumbbell),
  'rear_delt_fly': Move([
    Fig(-.22, .83, 16, h: (.27, .46), f: (0, .06)),
    Fig(-.22, .83, 16, h: (.02, .92), f: (0, .06)),
  ], hold: Hold.dumbbell),
  'arm_raises': Move([
    _standF,
    Fig(0, .91, 90, h: (.7, 1.38), f: (.12, .06)),
    Fig(0, .91, 90, h: (.18, 1.9), f: (.12, .06)),
    Fig(0, .91, 90, h: (.7, 1.38), f: (.12, .06)),
  ], front: true, secs: 4),
  'shrug': Move([
    Fig(0, .91, 90, h: (.24, .85), f: (.12, .06)),
    Fig(0, .91, 90, h: (.24, .93), f: (.12, .06), sh: .08),
  ], front: true, hold: Hold.dumbbell, secs: 2),
  'bicep_curl': Move([
    Fig(0, .91, 90, h: (.05, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.2, 1.31), f: (0, .06)),
  ], hold: Hold.dumbbell),
  'hammer_curl': Move([
    Fig(0, .91, 90, h: (.05, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.2, 1.31), h2: (.05, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.05, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.05, .88), h2: (.2, 1.31), f: (0, .06)),
  ], hold: Hold.dumbbell, secs: 4.5),
  'barbell_curl': Move([
    Fig(0, .91, 90, h: (.1, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.22, 1.3), f: (0, .06)),
  ], hold: Hold.barbell),
  'band_curl': Move([
    Fig(0, .91, 90, h: (.08, .88), f: (0, .06)),
    Fig(0, .91, 90, h: (.2, 1.31), f: (0, .06)),
  ], props: [Prop.cable(.06, .04)]),
  'tricep_dip': Move([
    Fig(.08, .48, 92, h: (-.1, .46), f: (.68, .06)),
    Fig(.08, .24, 92, h: (-.1, .46), f: (.68, .06)),
  ], props: [Prop.box(-.5, .36, .42, .06), Prop.line(-.46, 0, -.46, .9), Prop.line(-.12, 0, -.12, .36)]),
  'tricep_pushdown': Move([
    Fig(0, .91, 86, h: (.28, 1.24), f: (0, .06)),
    Fig(0, .91, 86, h: (.14, .88), f: (0, .06)),
  ], props: [Prop.cable(.4, 2.0), Prop.line(.6, 0, .6, 2.0), Prop.line(.4, 2.0, .6, 2.0)]),
  'overhead_tricep_extension': Move([
    Fig(0, .91, 90, h: (-.22, 1.58), f: (0, .06)),
    Fig(0, .91, 90, h: (.04, 1.93), f: (0, .06)),
  ], hold: Hold.dumbbell),
  'wrist_curl': Move([
    Fig(-.12, .52, 72, h: (.4, .62), f: (.28, .06)),
    Fig(-.12, .52, 72, h: (.36, .76), f: (.28, .06)),
  ], hold: Hold.dumbbell, secs: 1.8, props: _seat),
  'shoulder_circles': Move([
    Fig(0, .91, 90, h: (.24, .85), f: (.12, .06)),
    Fig(0, .91, 90, h: (.3, .92), f: (.12, .06), sh: .05),
    Fig(0, .91, 90, h: (.27, .95), f: (.12, .06), sh: .09),
    Fig(0, .91, 90, h: (.24, .9), f: (.12, .06), sh: .04),
  ], front: true, secs: 2.4),

  // --------------------------------------------------------------- cardio
  'elliptical': Move([
    Fig(0, 1.0, 86, h: (.38, 1.25), h2: (.2, 1.2), f: (.28, .3), f2: (-.26, .26)),
    Fig(0, 1.02, 86, h: (.3, 1.22), h2: (.3, 1.22), f: (.02, .18), f2: (.02, .4)),
    Fig(0, 1.0, 86, h: (.2, 1.2), h2: (.38, 1.25), f: (-.26, .26), f2: (.28, .3)),
    Fig(0, 1.02, 86, h: (.3, 1.22), h2: (.3, 1.22), f: (.02, .4), f2: (.02, .18)),
  ], secs: 2, props: [Prop.line(.45, .1, .45, 1.45), Prop.line(-.55, .06, .65, .06), Prop.circle(.65, .3, .22)]),
  'treadmill': Move(_run, secs: 1.1, props: [Prop.box(-.75, 0, 1.5, .03), Prop.line(.7, 0, .62, 1.1), Prop.line(.62, 1.1, .45, 1.1)]),
  'brisk_walk': Move(_walk, secs: 1.5),
  'stationary_bike': Move([
    Fig(-.2, .96, 62, h: (.5, 1.12), f: (.12, .52), f2: (.12, .18)),
    Fig(-.2, .96, 62, h: (.5, 1.12), f: (.29, .35), f2: (-.05, .35)),
    Fig(-.2, .96, 62, h: (.5, 1.12), f: (.12, .18), f2: (.12, .52)),
    Fig(-.2, .96, 62, h: (.5, 1.12), f: (-.05, .35), f2: (.29, .35)),
  ], secs: 1.4, props: [Prop.circle(.6, .3, .26), Prop.line(-.2, .86, .12, .35), Prop.line(.12, .35, .6, .3), Prop.line(.6, .3, .5, 1.1), Prop.line(-.32, .87, -.08, .87), Prop.line(-.3, .03, .8, .03)]),
  'skipping': Move([
    Fig(0, .905, 90, h: (.42, 1.02), f: (.09, .05)),
    Fig(0, 1.04, 90, h: (.42, 1.14), f: (.09, .185)),
    Fig(0, .905, 90, h: (.42, 1.02), f: (.09, .05)),
    Fig(0, 1.04, 90, h: (.42, 1.14), f: (.09, .185)),
  ], front: true, hold: Hold.rope, secs: 1.4),
  'high_knees': Move([_kneeUpA, _kneeUpB], secs: .9),
  'burpee': Move([
    _stand,
    Fig(-.16, .34, 25, h: (.32, .04), f: (0, .1)),
    _plankHigh,
    Fig(-.16, .34, 25, h: (.32, .04), f: (0, .1)),
    Fig(0, 1.1, 90, h: (.05, 2.1), f: (0, .26)),
  ], secs: 5),

  // ========================================================== yoga poses
  'easy_seat': Move([_lotus], front: true),
  'box_breathing': Move([_lotus], front: true, secs: 8),
  'prayer_pose': Move([
    Fig(0, .91, 90, h: (.03, 1.24), f: (.09, .06)),
  ], front: true),
  'mountain': Move([_standF], front: true),
  'raised_arms': Move([_armsBack]),
  'standing_forward_bend': Move([_fold]),
  'equestrian': Move([_lunge]),
  'downward_dog': Move([_dog]),
  'puppy': Move([
    Fig(-.28, .5, -36, h: (.64, .05), f: (-.7, .06)),
  ]),
  'low_lunge': Move([
    Fig(.06, .44, 92, h: (.1, 1.47), f: (.44, .06), f2: (-.7, .06)),
  ]),
  'thread_needle': Move([
    Fig(-.3, .5, -42, h: (-.3, .06), h2: (.58, .05), f: (-.72, .06)),
  ]),
  'chair': Move([
    Fig(-.24, .56, 64, h: (.2, 1.52), f: (0, .06)),
  ]),
  'warrior_1': Move([
    Fig(0, .6, 90, h: (.03, 1.63), f: (.42, .06), f2: (-.62, .07)),
  ]),
  'warrior_2': Move([
    Fig(0, .6, 90, h: (.54, 1.1), h2: (-.54, 1.1), f: (.42, .06), f2: (-.62, .07)),
  ]),
  'extended_side_angle': Move([
    Fig(0, .58, 38, h: (.42, .56), h2: (.8, 1.2), f: (.44, .06), f2: (-.66, .07)),
  ]),
  'triangle': Move([
    Fig(-.06, .8, 12, h: (.45, .38), h2: (.43, 1.44), f: (.4, .06), f2: (-.46, .06)),
  ]),
  'crescent_lunge': Move([
    Fig(0, .58, 90, h: (.05, 1.6), f: (.42, .06), f2: (-.58, .16)),
  ]),
  'tree': Move([
    Fig(0, .91, 90, h: (.03, 1.9), f: (.05, .06), f2: (-.03, .56), k: (.08, .48), k2: (-.42, .68)),
  ], front: true),
  'warrior_3': Move([
    Fig(0, .91, 2, h: (1.03, .94), f: (-.85, .93), f2: (0, .06)),
  ]),
  'garland': Move([
    Fig(0, .26, 90, h: (.03, .6), f: (.24, .06), k: (.42, .46)),
  ], front: true),
  'low_plank': Move([
    Fig(-.13, .26, 1, h: (.26, .04), f: (-.94, .13)),
  ]),
  'eight_limbed': Move([_eight]),
  'standing_side_stretch': Move([
    Fig(0, .91, 76, h: (.5, 1.83), h2: (.42, 1.86), f: (.1, .06)),
  ], front: true),
  'cobra': Move([_cobra]),
  'sphinx': Move([
    Fig(0, .09, 28, h: (.66, .05), f: (-.86, .06), c: -.04),
  ]),
  'bow': Move([
    Fig(0, .13, 38, h: (-.1, .64), f: (-.1, .64), c: -.07, hd: 10),
  ]),
  'dolphin': Move([
    Fig(-.1, .84, -55, h: (.43, .05), f: (-.42, .06)),
  ]),
  'camel': Move([
    Fig(.06, .5, 148, h: (-.4, .14), f: (-.36, .06), c: -.07, hd: 20),
  ]),
  'boat': Move([
    Fig(0, .12, 124, h: (.2, .5), f: (.68, .64)),
  ]),
  'seated_forward_bend': Move([
    Fig(-.3, .12, 22, h: (.56, .2), f: (.55, .1), c: .04),
  ]),
  'butterfly': Move([
    Fig(0, .13, 90, h: (.06, .14), f: (.04, .08), k: (.45, .12)),
  ], front: true),
  'pigeon': Move([
    Fig(-.1, .17, 32, h: (.62, .05), f: (.04, .06), f2: (-.95, .06), k: (.34, .07), k2: (-.52, .08)),
  ]),
  'seated_side_bend': Move([
    Fig(0, .13, 74, h: (.48, .05), h2: (.36, 1.06), f: (-.12, .07), k: (.42, .1)),
  ], front: true),
  'bridge': Move([_bridgeUp]),
  'wind_relieving': Move([
    Fig(0, .1, 178, h: (-.04, .46), f: (.24, .5), f2: (.85, .08)),
  ]),
  'supine_twist': Move([
    Fig(0, .91, 90, h: (.7, 1.38), f: (-.45, .5), f2: (-.1, .1), k: (-.36, .86), k2: (-.1, .48)),
  ], front: true, top: true),
  'happy_baby': Move([
    Fig(0, .12, 180, h: (-.1, .56), f: (-.08, .58)),
  ]),
  'reclined_butterfly': Move([
    Fig(0, .91, 90, h: (.12, 1.05), f: (.04, .56), k: (.44, .72)),
  ], front: true, top: true),
  'legs_up_wall': Move([
    Fig(.1, .1, 180, h: (.12, .06), f: (.13, .95)),
  ], props: [Prop.line(.24, 0, .24, 1.3)]),
  'corpse': Move([
    Fig(0, .91, 90, h: (.36, .9), f: (.17, .055)),
  ], front: true, top: true, secs: 5),
  'sun_salutation': Move([
    Fig(0, .91, 90, h: (.14, 1.24), f: (0, .06)),
    _armsBack,
    _fold,
    _lunge,
    _plankHigh,
    _eight,
    _cobra,
    _dog,
    _lunge,
    _fold,
    _armsBack,
  ], secs: 20),
};

const _lotus = Fig(0, .13, 90, h: (.38, .2), f: (-.12, .07), k: (.42, .1));
const _armsBack = Fig(.03, .9, 98, h: (-.12, 1.93), f: (0, .06), c: -.03);
const _lunge =
    Fig(.06, .42, 62, h: (.36, .33), f: (.42, .06), f2: (-.72, .06), hd: 20);
const _dog = Fig(-.1, .84, -46, h: (.61, .06), f: (-.45, .06));
const _cobra = Fig(0, .09, 42, h: (.38, .05), f: (-.86, .06), c: -.06, hd: 12);
const _eight = Fig(-.14, .32, -22, h: (.28, .05), f: (-.74, .1), hd: 25);

const _run = [
  Fig(0, .93, 82, h: (-.2, 1.1), h2: (.28, 1.22), f: (.36, .28), f2: (-.46, .4)),
  Fig(0, .89, 82, h: (.06, 1.05), h2: (.06, 1.05), f: (.02, .08), f2: (.0, .5)),
  Fig(0, .93, 82, h: (.28, 1.22), h2: (-.2, 1.1), f: (-.46, .4), f2: (.36, .28)),
  Fig(0, .89, 82, h: (.06, 1.05), h2: (.06, 1.05), f: (.0, .5), f2: (.02, .08)),
];
const _walk = [
  Fig(0, .88, 88, h: (-.22, .95), h2: (.26, 1.0), f: (.3, .07), f2: (-.3, .13)),
  Fig(0, .91, 88, h: (.03, .88), h2: (.03, .88), f: (0, .06), f2: (.04, .22)),
  Fig(0, .88, 88, h: (.26, 1.0), h2: (-.22, .95), f: (-.3, .13), f2: (.3, .07)),
  Fig(0, .91, 88, h: (.03, .88), h2: (.03, .88), f: (.04, .22), f2: (0, .06)),
];

/// Routine steps written as plain text that match a known movement.
const _stepAliases = <String, String>{
  'sun salutation': 'sun_salutation',
  'yoga flow': 'sun_salutation',
  'guided yoga': 'sun_salutation',
  'bedtime yoga': 'childs_pose',
  'face yoga': 'cheek_puff',
  'skipping': 'skipping',
  'workout': 'bodyweight_squat',
  'warm-up and stretches': 'jumping_jacks',
  'toe touches': 'toe_touches',
  'standing knee raises': 'standing_knee_raise',
  'standing oblique crunch': 'standing_oblique_crunch',
  'wall push-ups': 'wall_push_up',
  'arm raises / shoulder circles': 'arm_raises',
  'glute squeeze + mini squat': 'mini_squat_squeeze',
  'standing glute kickbacks': 'glute_kickback',
  'standing cat–cow': 'cat_cow',
  'forward fold': 'standing_forward_fold',
  "child's pose": 'childs_pose',
  'seated forward fold': 'seated_forward_bend',
  'legs up the wall': 'legs_up_wall',
  'box breathing': 'box_breathing',
};

String? moveKeyForStep(String title) => _stepAliases[title.trim().toLowerCase()];
