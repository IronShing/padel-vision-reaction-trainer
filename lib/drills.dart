import 'package:flutter/widgets.dart';

import 'drill_visuals.dart';

class Drill {
  final String id;
  final String name;
  final int defaultDuration;
  final String description;
  final List<String> steps;
  final Widget Function(DrillRenderState state) render;

  const Drill({
    required this.id,
    required this.name,
    required this.defaultDuration,
    required this.description,
    required this.steps,
    required this.render,
  });
}

class DrillRenderState {
  final double phase;
  final int tick;
  final String cue;

  const DrillRenderState({
    required this.phase,
    required this.tick,
    required this.cue,
  });
}

const List<Drill> kDrills = [
  Drill(
    id: 'ball-tracking',
    name: 'Ball Tracking (Eyes Only)',
    defaultDuration: 60,
    description:
        'Keep your head still. Track the moving target left↔right using only your eyes. Smooth pursuit improves rally tracking.',
    steps: [
      'Fix your chin; relax neck and shoulders.',
      'Follow the ball left to right with only your eyes.',
      'Breathe steady; avoid blinking during transitions.',
    ],
    render: ballTrackingVisual,
  ),
  Drill(
    id: 'near-far',
    name: 'Near–Far Focus Switch',
    defaultDuration: 60,
    description:
        'Shift focus between a near point (racket tip) and a far point (wall/target). Builds accommodation and depth changes.',
    steps: [
      "Hold racket/marker at arm's length.",
      'Pick a far target ~5–10m away if possible.',
      'Switch focus near→far every 3–4 seconds.',
    ],
    render: nearFarVisual,
  ),
  Drill(
    id: 'peripheral',
    name: 'Peripheral Awareness (Color/Number Cues)',
    defaultDuration: 60,
    description:
        "Keep your eyes on a central point (the 'eye'). Call out or tap the side showing the cue without moving your gaze.",
    steps: [
      'Lock eyes on center pupil.',
      'Note cues appearing at edges (numbers/colors).',
      'Say them out loud; keep gaze center.',
    ],
    render: peripheralVisual,
  ),
  Drill(
    id: 'ball-drop',
    name: 'Dynamic Choice (Ball Drops)',
    defaultDuration: 60,
    description:
        'Imagine a partner drops two balls labeled A/B (or colors). React to the called side. Trains decision speed + saccades.',
    steps: [
      'Ready stance; slight knee bend.',
      'On cue, pick the called side quickly.',
      'Reset; keep movements crisp.',
    ],
    render: ballDropVisual,
  ),
  Drill(
    id: 'balance-vision',
    name: 'Balance + Visual Fixation',
    defaultDuration: 60,
    description:
        'Stand on one leg and keep a focal point steady. Optional: toss/catch a ball. Links vestibular balance with gaze stability.',
    steps: [
      'Lift one foot; soft knee on stance leg.',
      'Fix gaze on small sticker/mark on wall.',
      'Switch legs halfway.',
    ],
    render: balanceVisual,
  ),
];
