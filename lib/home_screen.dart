import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'drills.dart';
import 'voice_coach.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final VoiceCoach _voice = VoiceCoach();
  final math.Random _rng = math.Random();

  late Map<String, int> _durations;
  late Set<String> _selectedIds;

  int _currentIndex = 0;
  int _secondsLeft = 0;
  bool _running = false;
  double _phase = 0;
  int _tick = 0;
  String _cue = '●';

  Timer? _timer;
  Timer? _cueTimer;

  static const _cuePool = [
    '1', '2', '3', 'A', 'B', 'C', '●', '▲', '■', 'RED', 'BLUE', 'GREEN'
  ];

  @override
  void initState() {
    super.initState();
    _durations = {for (final d in kDrills) d.id: d.defaultDuration};
    _selectedIds = kDrills.map((d) => d.id).toSet();
    _secondsLeft = _selectedDrills.first.defaultDuration;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cueTimer?.cancel();
    _voice.dispose();
    super.dispose();
  }

  List<Drill> get _selectedDrills =>
      kDrills.where((d) => _selectedIds.contains(d.id)).toList();

  Drill get _current {
    final list = _selectedDrills;
    if (list.isEmpty) return kDrills.first;
    return list[_currentIndex.clamp(0, list.length - 1)];
  }

  int _durationFor(Drill d) => _durations[d.id] ?? d.defaultDuration;

  int get _totalSeconds =>
      _selectedDrills.fold(0, (s, d) => s + _durationFor(d));

  int get _elapsed {
    final list = _selectedDrills;
    if (list.isEmpty) return 0;
    final before = list
        .take(_currentIndex)
        .fold<int>(0, (s, d) => s + _durationFor(d));
    return before + (_durationFor(_current) - _secondsLeft);
  }

  double get _overallPct =>
      (_elapsed / math.max(1, _totalSeconds)).clamp(0.0, 1.0);

  void _toggleDrill(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      _currentIndex = 0;
      final list = _selectedDrills;
      _secondsLeft =
          list.isEmpty ? 0 : _durationFor(list.first);
    });
  }

  void _start() {
    final list = _selectedDrills;
    if (list.isEmpty) return;
    setState(() {
      _currentIndex = 0;
      _secondsLeft = _durationFor(list.first);
      _running = true;
    });
    _voice.say('Starting session. First: ${list.first.name}');
    _ensureTimers();
  }

  void _pause() {
    setState(() => _running = false);
    _voice.say('Paused');
    _ensureTimers();
  }

  void _reset() {
    setState(() {
      _running = false;
      _currentIndex = 0;
      final list = _selectedDrills;
      _secondsLeft = list.isEmpty ? 0 : _durationFor(list.first);
      _phase = 0;
      _tick = 0;
    });
    _ensureTimers();
  }

  void _next() {
    final list = _selectedDrills;
    if (_currentIndex >= list.length - 1) return;
    setState(() {
      _currentIndex++;
      _secondsLeft = _durationFor(list[_currentIndex]);
    });
    _voice.say('Next: ${list[_currentIndex].name}');
    _ensureTimers();
  }

  void _prev() {
    if (_currentIndex == 0) return;
    setState(() {
      _currentIndex--;
      _secondsLeft = _durationFor(_selectedDrills[_currentIndex]);
    });
    _voice.say('Back to: ${_selectedDrills[_currentIndex].name}');
    _ensureTimers();
  }

  void _bumpDuration(int delta) {
    setState(() {
      final id = _current.id;
      final newDur = (_durations[id]! + delta).clamp(15, 600);
      _durations[id] = newDur;
      _secondsLeft = math.max(1, _secondsLeft + delta);
    });
  }

  void _ensureTimers() {
    _timer?.cancel();
    _cueTimer?.cancel();
    if (!_running) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    if (_current.id == 'peripheral') {
      _cueTimer = Timer.periodic(
        const Duration(milliseconds: 1500),
        (_) => _onCue(),
      );
    }
  }

  void _onTick() {
    setState(() {
      _phase += 0.2;
      _tick++;
      if (_secondsLeft <= 1) {
        final list = _selectedDrills;
        _voice.say('${_current.name} complete');
        if (_currentIndex < list.length - 1) {
          _currentIndex++;
          _secondsLeft = _durationFor(list[_currentIndex]);
          _voice.say('Next: ${list[_currentIndex].name}');
          _ensureTimersDeferred();
        } else {
          _running = false;
          _secondsLeft = 0;
          _voice.say('Session complete. Great job.');
          _ensureTimersDeferred();
        }
      } else {
        _secondsLeft--;
      }
    });
  }

  void _ensureTimersDeferred() {
    scheduleMicrotask(_ensureTimers);
  }

  void _onCue() {
    final next = _cuePool[_rng.nextInt(_cuePool.length)];
    setState(() => _cue = next);
    if (_rng.nextDouble() < 0.5) _voice.say(next);
  }

  String _mmss(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$m:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final renderState = DrillRenderState(
      phase: _phase,
      tick: _tick,
      cue: _cue,
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildBuilder(),
              const SizedBox(height: 16),
              _buildSession(renderState),
              const SizedBox(height: 16),
              _buildQuickReference(),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'Built for Saheb · Works offline · No data leaves your device.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Padel Vision & Reaction Trainer',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Build tracking, depth shifts, peripheral awareness, decisional speed, and balance-linked gaze stability.',
                style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          children: [
            const Text('Voice', style: TextStyle(fontSize: 11)),
            Switch(
              value: _voice.enabled,
              onChanged: (v) async {
                await _voice.setEnabled(v);
                setState(() {});
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      );

  Widget _buildBuilder() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('1) Select Drills'),
          ...kDrills.map((d) => InkWell(
                onTap: () => _toggleDrill(d.id),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _selectedIds.contains(d.id),
                        onChanged: (_) => _toggleDrill(d.id),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Default: ${_durationFor(d)}s',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              d.description,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF374151),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildSession(DrillRenderState renderState) {
    final current = _current;
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('2) Run Session'),
          Text(
            'Total: ${_mmss(_totalSeconds)} · Overall Progress',
            style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: _overallPct,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              color: const Color(0xFF2563EB),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(onPressed: _start, child: const Text('Start')),
              FilledButton.tonal(
                onPressed: _pause,
                child: const Text('Pause'),
              ),
              OutlinedButton(onPressed: _reset, child: const Text('Reset')),
              OutlinedButton(onPressed: _prev, child: const Text('Prev')),
              OutlinedButton(onPressed: _next, child: const Text('Next')),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            current.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            current.description,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 12),
          current.render(renderState),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                _mmss(_secondsLeft),
                style: const TextStyle(
                  fontSize: 28,
                  fontFeatures: [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton(
                onPressed: () => _bumpDuration(-5),
                child: const Text('-5s'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _bumpDuration(5),
                child: const Text('+5s'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Steps',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 6),
          ...current.steps.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    '${e.key + 1}. ${e.value}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
          const SizedBox(height: 8),
          const Text(
            'Tips: Keep breathing steady. For near–far, blink between switches. For peripheral, keep gaze glued to center.',
            style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReference() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Quick Reference (All Drills)'),
          ...kDrills.map(
            (d) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  d.render(const DrillRenderState(
                    phase: 0,
                    tick: 0,
                    cue: '●',
                  )),
                  const SizedBox(height: 6),
                  ...d.steps.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(left: 8, top: 2),
                      child: Text(
                        '• $s',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
