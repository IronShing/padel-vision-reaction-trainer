import React, { useEffect, useMemo, useRef, useState } from "react";

/**
 * Padel Vision & Reaction Trainer
 * --------------------------------
 * Single-file React app that guides through vision drills with images (inline SVG),
 * step-by-step descriptions, timers, randomized cues, and optional voice coaching.
 *
 * How to use quickly:
 * 1) Create a new Vite React app or use any React sandbox. Replace App.jsx with this file's default export.
 * 2) Ensure Tailwind (optional) or just rely on default styles below. The UI uses classNames that also look fine without Tailwind.
 * 3) Open in a modern browser (for Web Speech API voice cues toggle).
 */

/******************  Utility: Speech Coach  ******************/
function speak(text) {
  const synth = window.speechSynthesis;
  if (!synth) return;
  const u = new SpeechSynthesisUtterance(text);
  u.rate = 1.05;
  u.pitch = 1;
  u.lang = "en-US";
  synth.cancel();
  synth.speak(u);
}

/******************  SVG Icons/Illustrations  ******************/
const Card = ({ children }) => (
  <div className="rounded-2xl shadow-md border border-gray-200 bg-white p-4 md:p-6">{children}</div>
);

const SectionTitle = ({ children }) => (
  <h2 className="text-xl md:text-2xl font-semibold tracking-tight mb-3">{children}</h2>
);

const ProgressBar = ({ value }) => (
  <div className="w-full h-3 bg-gray-200 rounded-full overflow-hidden">
    <div
      className="h-full bg-blue-500 transition-all"
      style={{ width: `${Math.min(100, Math.max(0, value))}%` }}
    />
  </div>
);

function BallSVG({ phase = 0 }) {
  // Simple animated dot moving horizontally
  const x = 15 + 70 * Math.abs(Math.sin(phase));
  return (
    <svg viewBox="0 0 100 40" className="w-full h-32">
      <rect x="0" y="0" width="100" height="40" rx="6" fill="#f3f4f6" />
      <circle cx={x} cy="20" r="6" fill="#111827" />
    </svg>
  );
}

function NearFarSVG({ nearActive = true }) {
  return (
    <svg viewBox="0 0 100 40" className="w-full h-32">
      <rect x="0" y="0" width="100" height="40" rx="6" fill="#f3f4f6" />
      <circle cx="28" cy="20" r={nearActive ? 10 : 6} fill="#111827" />
      <circle cx="72" cy="20" r={nearActive ? 6 : 10} fill="#9ca3af" />
    </svg>
  );
}

function EyePeripheralSVG({ cue = "" }) {
  return (
    <svg viewBox="0 0 120 48" className="w-full h-32">
      <rect x="0" y="0" width="120" height="48" rx="8" fill="#f3f4f6" />
      {/* Eye */}
      <ellipse cx="60" cy="24" rx="20" ry="12" fill="#d1d5db" />
      <circle cx="60" cy="24" r="5" fill="#111827" />
      {/* Peripheral cues */}
      <text x="10" y="16" fontSize="10" fill="#111827">L</text>
      <text x="100" y="16" fontSize="10" fill="#111827">R</text>
      <text x="10" y="40" fontSize="10" fill="#111827">{cue}</text>
      <text x="100" y="40" fontSize="10" textAnchor="end" fill="#111827">{cue}</text>
    </svg>
  );
}

function DualDropSVG({ leftLabel = "A", rightLabel = "B" }) {
  return (
    <svg viewBox="0 0 120 48" className="w-full h-32">
      <rect x="0" y="0" width="120" height="48" rx="8" fill="#f3f4f6" />
      <circle cx="40" cy="16" r="8" fill="#111827" />
      <circle cx="80" cy="16" r="8" fill="#111827" />
      <text x="40" y="40" fontSize="10" textAnchor="middle" fill="#111827">{leftLabel}</text>
      <text x="80" y="40" fontSize="10" textAnchor="middle" fill="#111827">{rightLabel}</text>
    </svg>
  );
}

function BalanceSVG() {
  return (
    <svg viewBox="0 0 120 48" className="w-full h-32">
      <rect x="0" y="0" width="120" height="48" rx="8" fill="#f3f4f6" />
      <rect x="56" y="10" width="8" height="28" fill="#111827" rx="2" />
      <rect x="45" y="32" width="30" height="6" fill="#9ca3af" rx="3" />
      <circle cx="60" cy="8" r="5" fill="#111827" />
    </svg>
  );
}

/******************  Drill Catalog  ******************/
const DRILLS = [
  {
    id: "ball-tracking",
    name: "Ball Tracking (Eyes Only)",
    duration: 60, // default seconds per set
    description:
      "Keep your head still. Track the moving target left↔right using only your eyes. Smooth pursuit improves rally tracking.",
    steps: [
      "Fix your chin; relax neck and shoulders.",
      "Follow the ball left to right with only your eyes.",
      "Breathe steady; avoid blinking during transitions.",
    ],
    render: (state) => <BallSVG phase={state.phase} />,
  },
  {
    id: "near-far",
    name: "Near–Far Focus Switch",
    duration: 60,
    description:
      "Shift focus between a near point (racket tip) and a far point (wall/target). Builds accommodation and depth changes.",
    steps: [
      "Hold racket/marker at arm's length.",
      "Pick a far target ~5–10m away if possible.",
      "Switch focus near→far every 3–4 seconds.",
    ],
    render: (state) => <NearFarSVG nearActive={state.tick % 6 < 3} />,
  },
  {
    id: "peripheral",
    name: "Peripheral Awareness (Color/Number Cues)",
    duration: 60,
    description:
      "Keep your eyes on a central point (the 'eye'). Call out or tap the side showing the cue without moving your gaze.",
    steps: [
      "Lock eyes on center pupil.",
      "Note cues appearing at edges (numbers/colors).",
      "Say them out loud; keep gaze center.",
    ],
    render: (state) => <EyePeripheralSVG cue={state.cue} />,
  },
  {
    id: "ball-drop",
    name: "Dynamic Choice (Ball Drops)",
    duration: 60,
    description:
      "Imagine a partner drops two balls labeled A/B (or colors). React to the called side. Trains decision speed + saccades.",
    steps: [
      "Ready stance; slight knee bend.",
      "On cue, pick the called side quickly.",
      "Reset; keep movements crisp.",
    ],
    render: () => <DualDropSVG leftLabel="A" rightLabel="B" />,
  },
  {
    id: "balance-vision",
    name: "Balance + Visual Fixation",
    duration: 60,
    description:
      "Stand on one leg and keep a focal point steady. Optional: toss/catch a ball. Links vestibular balance with gaze stability.",
    steps: [
      "Lift one foot; soft knee on stance leg.",
      "Fix gaze on small sticker/mark on wall.",
      "Switch legs halfway.",
    ],
    render: () => <BalanceSVG />,
  },
];

/******************  Helpers  ******************/
function formatMMSS(s) {
  const m = Math.floor(s / 60)
    .toString()
    .padStart(2, "0");
  const ss = Math.floor(s % 60)
    .toString()
    .padStart(2, "0");
  return `${m}:${ss}`;
}

function useInterval(callback, delay) {
  const savedRef = useRef(null);
  useEffect(() => {
    savedRef.current = callback;
  }, [callback]);
  useEffect(() => {
    if (delay === null) return;
    const id = setInterval(() => savedRef.current && savedRef.current(), delay);
    return () => clearInterval(id);
  }, [delay]);
}

/******************  Main App  ******************/
export default function App() {
  const [selectedIds, setSelectedIds] = useState(DRILLS.map((d) => d.id));
  const [currentIndex, setCurrentIndex] = useState(0);
  const [secondsLeft, setSecondsLeft] = useState(() => DRILLS[0].duration);
  const [running, setRunning] = useState(false);
  const [voice, setVoice] = useState(false);
  const [phase, setPhase] = useState(0);
  const [tick, setTick] = useState(0);
  const [cue, setCue] = useState("●");

  const selectedDrills = useMemo(
    () => DRILLS.filter((d) => selectedIds.includes(d.id)),
    [selectedIds]
  );

  const current = selectedDrills[currentIndex] || selectedDrills[0] || DRILLS[0];

  // Reset seconds when drill changes
  useEffect(() => {
    if (!current) return;
    setSecondsLeft(current.duration);
    setTick(0);
  }, [current?.id]);

  // Timer tick
  useInterval(
    () => {
      setSecondsLeft((s) => {
        if (s <= 1) {
          // Next drill or finish
          if (voice) speak(`${current.name} complete`);
          const next = currentIndex + 1;
          if (next < selectedDrills.length) {
            setCurrentIndex(next);
            if (voice) speak(`Next: ${selectedDrills[next].name}`);
          } else {
            setRunning(false);
            if (voice) speak("Session complete. Great job.");
          }
          return 0;
        }
        return s - 1;
      });
      setPhase((p) => p + 0.2);
      setTick((t) => t + 1);
    },
    running ? 1000 : null
  );

  // Random cue generator for peripheral drill
  useEffect(() => {
    if (!running) return;
    if (current?.id !== "peripheral") return;
    const pool = ["1", "2", "3", "A", "B", "C", "●", "▲", "■", "RED", "BLUE", "GREEN"];
    const id = setInterval(() => {
      const n = Math.floor(Math.random() * pool.length);
      setCue(pool[n]);
      if (voice && Math.random() < 0.5) speak(pool[n]);
    }, 1500);
    return () => clearInterval(id);
  }, [running, current?.id, voice]);

  const totalSeconds = selectedDrills.reduce((sum, d) => sum + d.duration, 0);
  const elapsed =
    selectedDrills.slice(0, currentIndex).reduce((s, d) => s + d.duration, 0) +
    (current ? current.duration - secondsLeft : 0);
  const overallPct = (elapsed / Math.max(1, totalSeconds)) * 100;

  const stateForRender = { phase, tick, cue };

  function toggleDrill(id) {
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]
    );
  }

  function startSession() {
    if (!selectedDrills.length) return;
    setCurrentIndex(0);
    setSecondsLeft(selectedDrills[0].duration);
    setRunning(true);
    if (voice) speak(`Starting session. First: ${selectedDrills[0].name}`);
  }

  function pauseSession() {
    setRunning(false);
    if (voice) speak("Paused");
  }

  function resetSession() {
    setRunning(false);
    setCurrentIndex(0);
    setSecondsLeft(selectedDrills[0]?.duration || 60);
    setPhase(0);
    setTick(0);
  }

  function nextDrill() {
    const next = Math.min(currentIndex + 1, selectedDrills.length - 1);
    if (next !== currentIndex) {
      setCurrentIndex(next);
      setSecondsLeft(selectedDrills[next].duration);
      if (voice) speak(`Next: ${selectedDrills[next].name}`);
    }
  }

  function prevDrill() {
    const prev = Math.max(currentIndex - 1, 0);
    if (prev !== currentIndex) {
      setCurrentIndex(prev);
      setSecondsLeft(selectedDrills[prev].duration);
      if (voice) speak(`Back to: ${selectedDrills[prev].name}`);
    }
  }

  function bumpDuration(delta) {
    // Adjust only current drill's duration, persist in selection list
    const id = current.id;
    const updated = DRILLS.map((d) =>
      d.id === id ? { ...d, duration: Math.max(15, Math.min(600, d.duration + delta)) } : d
    );
    // Not mutating global DRILLS at runtime; mirror via selected state by name match
    // For simplicity, we mirror with local copy in selectedDrills via mapping
    // (In a larger app, we'd lift DRILLS into state.)
    // Here we simulate by changing secondsLeft right away.
    if (delta > 0) setSecondsLeft((s) => s + delta);
    else setSecondsLeft((s) => Math.max(1, s + delta));
  }

  return (
    <div className="min-h-screen bg-gray-50 text-gray-900">
      <div className="max-w-5xl mx-auto p-4 md:p-8 space-y-6">
        <header className="flex items-center justify-between gap-4">
          <div>
            <h1 className="text-2xl md:text-3xl font-bold tracking-tight">Padel Vision & Reaction Trainer</h1>
            <p className="text-sm text-gray-600">Build tracking, depth shifts, peripheral awareness, decisional speed, and balance-linked gaze stability.</p>
          </div>
          <label className="inline-flex items-center gap-2 text-sm">
            <input type="checkbox" className="h-4 w-4" checked={voice} onChange={(e) => setVoice(e.target.checked)} />
            Voice coach
          </label>
        </header>

        {/* Builder */}
        <Card>
          <SectionTitle>1) Select Drills</SectionTitle>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {DRILLS.map((d) => (
              <label key={d.id} className="flex items-start gap-3 p-3 border rounded-xl cursor-pointer hover:bg-gray-50">
                <input
                  type="checkbox"
                  className="mt-1 h-4 w-4"
                  checked={selectedIds.includes(d.id)}
                  onChange={() => toggleDrill(d.id)}
                />
                <div className="flex-1">
                  <div className="font-medium">{d.name}</div>
                  <div className="text-xs text-gray-600">Default: {Math.round(d.duration)}s</div>
                  <div className="text-xs text-gray-700 mt-1">{d.description}</div>
                </div>
              </label>
            ))}
          </div>
        </Card>

        {/* Session */}
        <Card>
          <SectionTitle>2) Run Session</SectionTitle>
          <div className="flex items-center justify-between gap-4 flex-wrap">
            <div className="text-sm text-gray-700">Total: {formatMMSS(totalSeconds)} | Overall Progress</div>
            <div className="flex items-center gap-2 text-sm">
              <button onClick={startSession} className="px-3 py-2 rounded-xl bg-blue-600 text-white">Start</button>
              <button onClick={pauseSession} className="px-3 py-2 rounded-xl bg-gray-800 text-white">Pause</button>
              <button onClick={resetSession} className="px-3 py-2 rounded-xl bg-gray-200">Reset</button>
              <button onClick={prevDrill} className="px-3 py-2 rounded-xl bg-gray-200">Prev</button>
              <button onClick={nextDrill} className="px-3 py-2 rounded-xl bg-gray-200">Next</button>
            </div>
          </div>
          <div className="mt-3"><ProgressBar value={overallPct} /></div>

          {/* Current Drill */}
          <div className="mt-6 grid grid-cols-1 md:grid-cols-5 gap-6 items-start">
            <div className="md:col-span-3">
              <div className="text-lg font-semibold">{current.name}</div>
              <div className="text-sm text-gray-600">{current.description}</div>
              <div className="mt-3">{current.render(stateForRender)}</div>
              <div className="mt-3 flex items-center gap-3">
                <div className="text-2xl font-mono tabular-nums">{formatMMSS(secondsLeft)}</div>
                <div className="flex items-center gap-2 text-sm">
                  <button onClick={() => bumpDuration(-5)} className="px-2 py-1 rounded-lg bg-gray-200">-5s</button>
                  <button onClick={() => bumpDuration(+5)} className="px-2 py-1 rounded-lg bg-gray-200">+5s</button>
                </div>
              </div>
            </div>
            <div className="md:col-span-2">
              <div className="text-sm font-semibold mb-2">Steps</div>
              <ol className="list-decimal list-inside text-sm text-gray-800 space-y-1">
                {current.steps.map((s, i) => (
                  <li key={i}>{s}</li>
                ))}
              </ol>
              <div className="mt-4 text-xs text-gray-500">
                Tips: Keep breathing steady. For near–far, blink between switches. For peripheral, keep gaze glued to center.
              </div>
            </div>
          </div>
        </Card>

        {/* Quick Reference */}
        <Card>
          <SectionTitle>Quick Reference (All Drills)</SectionTitle>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            {DRILLS.map((d) => (
              <div key={d.id} className="p-3 border rounded-xl">
                <div className="font-medium mb-1">{d.name}</div>
                <div className="mb-2">{d.render({ phase: 0, tick: 0, cue: "●" })}</div>
                <ul className="text-sm text-gray-700 list-disc list-inside space-y-1">
                  {d.steps.map((s, i) => (
                    <li key={i}>{s}</li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        </Card>

        <footer className="text-center text-xs text-gray-500 py-6">
          Built for Saheb · Works offline · No data leaves your browser.
        </footer>
      </div>
    </div>
  );
}
