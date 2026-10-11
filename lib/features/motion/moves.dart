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
