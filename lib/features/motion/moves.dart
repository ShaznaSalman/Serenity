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
