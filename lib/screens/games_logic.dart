import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

Widget _logicPill(String text, Color accent, Color onBg, Color surface,
    {VoidCallback? onReset}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: onBg, fontSize: 13.5, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onReset != null)
            IconButton(
              onPressed: onReset,
              icon: Icon(Icons.refresh_rounded, color: accent, size: 20),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// 10. ДУРАК (36 cards, trump, attack/defend/throw-in/take/bito, AI + blind 2P)
// ─────────────────────────────────────────────────────────────────────────────

class _Card {
  const _Card(this.suit, this.rank);
  final String suit; // ♠ ♥ ♦ ♣
  final int rank; // 6..14

  bool get isRed => suit == '♥' || suit == '♦';

  String get rankLabel => switch (rank) {
        11 => 'J',
        12 => 'Q',
        13 => 'K',
        14 => 'A',
        _ => '$rank',
      };

  @override
  String toString() => '$rankLabel$suit';
}

class DurakGame extends StatefulWidget {
  const DurakGame({
    super.key,
    required this.vsAi,
    required this.accent,
    required this.onBg,
    required this.surface,
  });

  final bool vsAi;
  final Color accent;
  final Color onBg;
  final Color surface;

  @override
  State<DurakGame> createState() => _DurakGameState();
}

class _DurakGameState extends State<DurakGame> {
  final _rng = math.Random();
  List<_Card> _deck = [];
  String _trump = '♠';
  List<_Card> _p1 = [];
  List<_Card> _p2 = [];
  List<(_Card, _Card?)> _table = [];
  bool _p1Attacks = true;
  bool _p1Turn = true;
  bool _passScreen = false;
  String? _winner;
  String _info = '';

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    const suits = ['♠', '♥', '♦', '♣'];
    _deck = [
      for (final s in suits)
        for (var r = 6; r <= 14; r++) _Card(s, r),
    ]..shuffle(_rng);
    _trump = _deck.last.suit;
    _p1 = [];
    _p2 = [];
    _table = [];
    _winner = null;
    _passScreen = false;
    _drawBoth();
    _p1Attacks = true;
    _p1Turn = true;
    _info = 'Твой ход — атакуй';
    setState(() {});
  }

  void _drawBoth() {
    while (_p1.length < 6 && _deck.isNotEmpty) {
      _p1.add(_deck.removeAt(0));
    }
    while (_p2.length < 6 && _deck.isNotEmpty) {
      _p2.add(_deck.removeAt(0));
    }
    _sortHand(_p1);
    _sortHand(_p2);
  }

  void _sortHand(List<_Card> h) {
    h.sort((a, b) {
      final at = a.suit == _trump ? 1 : 0;
      final bt = b.suit == _trump ? 1 : 0;
      if (at != bt) return at.compareTo(bt);
      return a.rank.compareTo(b.rank);
    });
  }

  bool _beats(_Card def, _Card atk) {
    if (def.suit == atk.suit) return def.rank > atk.rank;
    return def.suit == _trump && atk.suit != _trump;
  }

  bool _canThrowIn(_Card c) {
    if (_table.isEmpty) return true;
    for (final (a, d) in _table) {
      if (a.rank == c.rank || (d != null && d.rank == c.rank)) return true;
    }
    return false;
  }

  void _checkWin() {
    if (_deck.isEmpty) {
      if (_p1.isEmpty && _p2.isEmpty) {
        _winner = 'Ничья!';
      } else if (_p1.isEmpty) {
        _winner = 'Победа Игрока 1!';
      } else if (_p2.isEmpty) {
        _winner = widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!';
      }
    }
  }

  void _playCard(int idx) {
    if (_winner != null || _passScreen) return;
    final activeHand = _p1Turn ? _p1 : _p2;
    final isAttacker = _p1Turn == _p1Attacks;
    final c = activeHand[idx];

    if (isAttacker) {
      if (_table.length >= 6 || !_canThrowIn(c)) return;
      activeHand.removeAt(idx);
      _table.add((c, null));
      _switchTurn('Защита');
    } else {
      final openIdx = _table.indexWhere((pair) => pair.$2 == null);
      if (openIdx == -1) return;
      if (!_beats(c, _table[openIdx].$1)) return;
      activeHand.removeAt(idx);
      _table[openIdx] = (_table[openIdx].$1, c);
      _switchTurn('Подкинь или Бито');
    }
  }

  void _bito() {
    if (_table.isEmpty || _table.any((pair) => pair.$2 == null)) return;
    _table.clear();
    _drawBoth();
    _p1Attacks = !_p1Attacks;
    _p1Turn = _p1Attacks;
    _checkWin();
    if (!widget.vsAi && _winner == null) _passScreen = true;
    _info = _p1Turn ? 'Твой ход' : 'Ход соперника';
    setState(() {});
    if (widget.vsAi && !_p1Turn && _winner == null) _aiTurn();
  }

  void _take() {
    if (_table.isEmpty) return;
    final defHand = _p1Attacks ? _p2 : _p1;
    for (final (a, d) in _table) {
      defHand.add(a);
      if (d != null) defHand.add(d);
    }
    _sortHand(defHand);
    _table.clear();
    _drawBoth();
    _p1Turn = _p1Attacks;
    _checkWin();
    if (!widget.vsAi && _winner == null) _passScreen = true;
    _info = _p1Turn ? 'Соперник взял — атакуй' : 'Ты взял';
    setState(() {});
    if (widget.vsAi && !_p1Turn && _winner == null) _aiTurn();
  }

  void _switchTurn(String hint) {
    _p1Turn = !_p1Turn;
    _info = hint;
    _checkWin();
    if (!widget.vsAi && _winner == null) _passScreen = true;
    setState(() {});
    if (widget.vsAi && !_p1Turn && _winner == null) _aiTurn();
  }

  void _aiTurn() {
    Timer(const Duration(milliseconds: 500), () {
      if (!mounted || _winner != null || _p1Turn) return;
      final isAttacker = !_p1Attacks;
      if (isAttacker) {
        final idx = _p2.indexWhere(_canThrowIn);
        if (idx == -1 || (_table.isNotEmpty && _table.every((p) => p.$2 != null) && _p2.length <= 2)) {
          _bito();
        } else {
          _playCard(idx);
        }
      } else {
        final openIdx = _table.indexWhere((p) => p.$2 == null);
        if (openIdx == -1) {
          _switchTurn('Атакуй или Бито');
          return;
        }
        final atk = _table[openIdx].$1;
        final idx = _p2.indexWhere((c) => _beats(c, atk));
        if (idx == -1) {
          _take();
        } else {
          _playCard(idx);
        }
      }
    });
  }

  Widget _cardView(_Card c, {VoidCallback? onTap, bool highlight = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 76,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlight ? widget.accent : Colors.black26,
            width: highlight ? 2.5 : 1,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.rankLabel,
                style: TextStyle(
                  color: c.isRed ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                c.suit,
                style: TextStyle(
                  color: c.isRed ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_passScreen) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_horiz_rounded, color: widget.accent, size: 48),
            const SizedBox(height: 12),
            Text(
              'Передай телефон Игроку ${_p1Turn ? 1 : 2}',
              style: TextStyle(color: widget.onBg, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => setState(() => _passScreen = false),
              style: FilledButton.styleFrom(backgroundColor: widget.accent),
              child: const Text('Показать карты'),
            ),
          ],
        ),
      );
    }

    final hand = _p1Turn ? _p1 : _p2;
    final otherCount = _p1Turn ? _p2.length : _p1.length;
    final isAttacker = _p1Turn == _p1Attacks;
    final canBito = isAttacker && _table.isNotEmpty && _table.every((p) => p.$2 != null);
    final canTake = !isAttacker && _table.any((p) => p.$2 == null);

    final status = _winner ?? 'Козырь: $_trump · Колода: ${_deck.length} · $_info';

    return Column(
      children: [
        _logicPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'У соперника карт: $otherCount',
            style: TextStyle(color: widget.onBg.withValues(alpha: 0.7), fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 10,
              children: _table.map((pair) {
                return SizedBox(
                  width: 68,
                  height: 98,
                  child: Stack(
                    children: [
                      _cardView(pair.$1),
                      if (pair.$2 != null)
                        Positioned(left: 10, top: 18, child: _cardView(pair.$2!)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        if (_winner == null && (_p1Turn || !widget.vsAi))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (canBito)
                  FilledButton(
                    onPressed: _bito,
                    style: FilledButton.styleFrom(backgroundColor: widget.accent),
                    child: const Text('Бито'),
                  ),
                if (canTake)
                  FilledButton(
                    onPressed: _take,
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
                    child: const Text('Беру'),
                  ),
              ],
            ),
          ),
        Container(
          height: 96,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: hand.length,
            itemBuilder: (_, i) {
              final c = hand[i];
              final highlight = isAttacker
                  ? _canThrowIn(c)
                  : _table.any((p) => p.$2 == null && _beats(c, p.$1));
              return _cardView(
                c,
                highlight: highlight && (_p1Turn || !widget.vsAi),
                onTap: (_p1Turn || !widget.vsAi) ? () => _playCard(i) : null,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 11. ГОМОКУ (Gomoku 11x11 — 5 in a row, heuristic AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class GomokuGame extends StatefulWidget {
  const GomokuGame({
    super.key,
    required this.vsAi,
    required this.accent,
    required this.onBg,
    required this.surface,
  });

  final bool vsAi;
  final Color accent;
  final Color onBg;
  final Color surface;

  @override
  State<GomokuGame> createState() => _GomokuGameState();
}

class _GomokuGameState extends State<GomokuGame> {
  static const _n = 11;
  late List<List<int>> _b;
  int _turn = 1;
  String? _winner;
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _b = List.generate(_n, (_) => List.filled(_n, 0));
    _turn = 1;
    _winner = null;
    setState(() {});
  }

  bool _checkWin(int r, int c, int p) {
    for (final (dr, dc) in [(1, 0), (0, 1), (1, 1), (1, -1)]) {
      var cnt = 1;
      for (final sign in [-1, 1]) {
        var nr = r + dr * sign;
        var nc = c + dc * sign;
        while (nr >= 0 && nr < _n && nc >= 0 && nc < _n && _b[nr][nc] == p) {
          cnt++;
          nr += dr * sign;
          nc += dc * sign;
        }
      }
      if (cnt >= 5) return true;
    }
    return false;
  }

  int _scoreCell(int r, int c, int p) {
    var total = 0;
    for (final (dr, dc) in [(1, 0), (0, 1), (1, 1), (1, -1)]) {
      var cnt = 0;
      for (final sign in [-1, 1]) {
        var nr = r + dr * sign;
        var nc = c + dc * sign;
        while (nr >= 0 && nr < _n && nc >= 0 && nc < _n && _b[nr][nc] == p) {
          cnt++;
          nr += dr * sign;
          nc += dc * sign;
        }
      }
      total += cnt * cnt * 10;
    }
    return total;
  }

  void _place(int r, int c) {
    if (_winner != null || _b[r][c] != 0) return;
    _b[r][c] = _turn;
    if (_checkWin(r, c, _turn)) {
      _winner = _turn == 1 ? 'Победа Игрока 1!' : (widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!');
      setState(() {});
      return;
    }
    _turn = _turn == 1 ? 2 : 1;
    setState(() {});
    if (widget.vsAi && _turn == 2) {
      Timer(const Duration(milliseconds: 220), () {
        if (!mounted || _winner != null) return;
        var best = (-1, -1, -1);
        for (var i = 0; i < _n; i++) {
          for (var j = 0; j < _n; j++) {
            if (_b[i][j] != 0) continue;
            final s = _scoreCell(i, j, 2) * 2 + _scoreCell(i, j, 1) + _rng.nextInt(5);
            if (s > best.$3) best = (i, j, s);
          }
        }
        if (best.$1 >= 0) _place(best.$1, best.$2);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _winner ?? (_turn == 1 ? 'Ход Синих (X)' : (widget.vsAi ? 'Ход ИИ…' : 'Ход Розовых (O)'));
    return Column(
      children: [
        _logicPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141821),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Column(
                    children: List.generate(_n, (r) {
                      return Expanded(
                        child: Row(
                          children: List.generate(_n, (c) {
                            final v = _b[r][c];
                            return Expanded(
                              child: GestureDetector(
                                onTap: (widget.vsAi && _turn == 2) ? null : () => _place(r, c),
                                child: Container(
                                  margin: const EdgeInsets.all(1),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E2330),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  alignment: Alignment.center,
                                  child: v == 0
                                      ? null
                                      : Icon(
                                          v == 1 ? Icons.close_rounded : Icons.circle_outlined,
                                          size: 18,
                                          color: v == 1 ? widget.accent : const Color(0xFFFF5E73),
                                        ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 12. ЧЕТЫРЕ В РЯД (Connect 4 6x7 — gravity, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class Connect4Game extends StatefulWidget {
  const Connect4Game({
    super.key,
    required this.vsAi,
    required this.accent,
    required this.onBg,
    required this.surface,
  });

  final bool vsAi;
  final Color accent;
  final Color onBg;
  final Color surface;

  @override
  State<Connect4Game> createState() => _Connect4GameState();
}

class _Connect4GameState extends State<Connect4Game> {
  static const _rows = 6;
  static const _cols = 7;
  late List<List<int>> _b;
  int _turn = 1;
  String? _winner;
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _b = List.generate(_rows, (_) => List.filled(_cols, 0));
    _turn = 1;
    _winner = null;
    setState(() {});
  }

  int _findRow(int col) {
    for (var r = _rows - 1; r >= 0; r--) {
      if (_b[r][col] == 0) return r;
    }
    return -1;
  }

  bool _checkWin(int r, int c, int p) {
    for (final (dr, dc) in [(1, 0), (0, 1), (1, 1), (1, -1)]) {
      var cnt = 1;
      for (final sign in [-1, 1]) {
        var nr = r + dr * sign;
        var nc = c + dc * sign;
        while (nr >= 0 && nr < _rows && nc >= 0 && nc < _cols && _b[nr][nc] == p) {
          cnt++;
          nr += dr * sign;
          nc += dc * sign;
        }
      }
      if (cnt >= 4) return true;
    }
    return false;
  }

  void _drop(int col) {
    if (_winner != null) return;
    final r = _findRow(col);
    if (r == -1) return;
    _b[r][col] = _turn;
    if (_checkWin(r, col, _turn)) {
      _winner = _turn == 1 ? 'Победа Синих!' : (widget.vsAi ? 'Победил ИИ!' : 'Победа Розовых!');
      setState(() {});
      return;
    }
    if (List.generate(_cols, _findRow).every((x) => x == -1)) {
      _winner = 'Ничья!';
      setState(() {});
      return;
    }
    _turn = _turn == 1 ? 2 : 1;
    setState(() {});

    if (widget.vsAi && _turn == 2) {
      Timer(const Duration(milliseconds: 280), () {
        if (!mounted || _winner != null) return;
        // Win check
        for (var c = 0; c < _cols; c++) {
          final rr = _findRow(c);
          if (rr == -1) continue;
          _b[rr][c] = 2;
          final win = _checkWin(rr, c, 2);
          _b[rr][c] = 0;
          if (win) {
            _drop(c);
            return;
          }
        }
        // Block check
        for (var c = 0; c < _cols; c++) {
          final rr = _findRow(c);
          if (rr == -1) continue;
          _b[rr][c] = 1;
          final blk = _checkWin(rr, c, 1);
          _b[rr][c] = 0;
          if (blk) {
            _drop(c);
            return;
          }
        }
        final open = [for (var c = 0; c < _cols; c++) if (_findRow(c) != -1) c];
        if (open.isNotEmpty) _drop(open[_rng.nextInt(open.length)]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _winner ?? (_turn == 1 ? 'Ход Синих' : (widget.vsAi ? 'Ход ИИ…' : 'Ход Розовых'));
    return Column(
      children: [
        _logicPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF141821),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(_rows, (r) {
                    return Row(
                      children: List.generate(_cols, (c) {
                        final v = _b[r][c];
                        return Expanded(
                          child: GestureDetector(
                            onTap: (widget.vsAi && _turn == 2) ? null : () => _drop(c),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: v == 0
                                      ? const Color(0xFF1E2330)
                                      : v == 1
                                          ? widget.accent
                                          : const Color(0xFFFF5E73),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 13. ТОЧКИ И КВАДРАТЫ (Dots & Boxes 5x5 dots / 4x4 boxes — AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class DotsBoxesGame extends StatefulWidget {
  const DotsBoxesGame({
    super.key,
    required this.vsAi,
    required this.accent,
    required this.onBg,
    required this.surface,
  });

  final bool vsAi;
  final Color accent;
  final Color onBg;
  final Color surface;

  @override
  State<DotsBoxesGame> createState() => _DotsBoxesGameState();
}

class _DotsBoxesGameState extends State<DotsBoxesGame> {
  static const _n = 4; // 4x4 boxes
  late List<List<bool>> _h; // (_n+1) x _n
  late List<List<bool>> _v; // _n x (_n+1)
  late List<List<int>> _box; // _n x _n
  int _turn = 1;
  String? _winner;
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _h = List.generate(_n + 1, (_) => List.filled(_n, false));
    _v = List.generate(_n, (_) => List.filled(_n + 1, false));
    _box = List.generate(_n, (_) => List.filled(_n, 0));
    _turn = 1;
    _winner = null;
    setState(() {});
  }

  bool _claimBoxes() {
    var claimed = false;
    for (var r = 0; r < _n; r++) {
      for (var c = 0; c < _n; c++) {
        if (_box[r][c] == 0 && _h[r][c] && _h[r + 1][c] && _v[r][c] && _v[r][c + 1]) {
          _box[r][c] = _turn;
          claimed = true;
        }
      }
    }
    return claimed;
  }

  (int, int) _scores() {
    var s1 = 0;
    var s2 = 0;
    for (final row in _box) {
      for (final x in row) {
        if (x == 1) s1++;
        if (x == 2) s2++;
      }
    }
    return (s1, s2);
  }

  void _playEdge(bool horiz, int r, int c) {
    if (_winner != null) return;
    if (horiz ? _h[r][c] : _v[r][c]) return;
    if (horiz) {
      _h[r][c] = true;
    } else {
      _v[r][c] = true;
    }

    final extra = _claimBoxes();
    final (s1, s2) = _scores();
    if (s1 + s2 == _n * _n) {
      _winner = s1 > s2
          ? 'Победа Синих ($s1 : $s2)'
          : s2 > s1
              ? 'Победа Розовых ($s2 : $s1)'
              : 'Ничья ($s1 : $s2)';
      setState(() {});
      return;
    }
    if (!extra) _turn = _turn == 1 ? 2 : 1;
    setState(() {});

    if (widget.vsAi && _turn == 2) {
      Timer(const Duration(milliseconds: 280), _aiMove);
    }
  }

  void _aiMove() {
    if (!mounted || _winner != null || _turn != 2) return;
    final edges = <(bool, int, int)>[];
    for (var r = 0; r <= _n; r++) {
      for (var c = 0; c < _n; c++) {
        if (!_h[r][c]) edges.add((true, r, c));
      }
    }
    for (var r = 0; r < _n; r++) {
      for (var c = 0; c <= _n; c++) {
        if (!_v[r][c]) edges.add((false, r, c));
      }
    }
    if (edges.isEmpty) return;

    // 1. Grab any completing edge
    for (final (hz, r, c) in edges) {
      if (hz) {
        _h[r][c] = true;
      } else {
        _v[r][c] = true;
      }
      var closes = false;
      for (var br = 0; br < _n; br++) {
        for (var bc = 0; bc < _n; bc++) {
          if (_box[br][bc] == 0 && _h[br][bc] && _h[br + 1][bc] && _v[br][bc] && _v[br][bc + 1]) {
            closes = true;
          }
        }
      }
      if (hz) {
        _h[r][c] = false;
      } else {
        _v[r][c] = false;
      }
      if (closes) {
        _playEdge(hz, r, c);
        return;
      }
    }

    final pick = edges[_rng.nextInt(edges.length)];
    _playEdge(pick.$1, pick.$2, pick.$3);
  }

  @override
  Widget build(BuildContext context) {
    final (s1, s2) = _scores();
    final status = _winner ?? '${_turn == 1 ? "Синие" : "Розовые"}  ·  $s1 : $s2';

    return Column(
      children: [
        _logicPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: AspectRatio(
                aspectRatio: 1,
                child: Column(
                  children: List.generate(_n * 2 + 1, (rowIdx) {
                    final isDotRow = rowIdx.isEven;
                    final r = rowIdx ~/ 2;
                    return Expanded(
                      flex: isDotRow ? 1 : 3,
                      child: Row(
                        children: List.generate(_n * 2 + 1, (colIdx) {
                          final isDotCol = colIdx.isEven;
                          final c = colIdx ~/ 2;
                          if (isDotRow && isDotCol) {
                            return Expanded(
                              flex: 1,
                              child: Center(
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            );
                          }
                          if (isDotRow && !isDotCol) {
                            final taken = _h[r][c];
                            return Expanded(
                              flex: 3,
                              child: GestureDetector(
                                onTap: (widget.vsAi && _turn == 2) ? null : () => _playEdge(true, r, c),
                                child: Container(
                                  color: Colors.transparent,
                                  alignment: Alignment.center,
                                  child: Container(
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: taken ? widget.accent : Colors.white.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                          if (!isDotRow && isDotCol) {
                            final taken = _v[r][c];
                            return Expanded(
                              flex: 1,
                              child: GestureDetector(
                                onTap: (widget.vsAi && _turn == 2) ? null : () => _playEdge(false, r, c),
                                child: Container(
                                  color: Colors.transparent,
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 8,
                                    decoration: BoxDecoration(
                                      color: taken ? widget.accent : Colors.white.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                          final owner = _box[r][c];
                          return Expanded(
                            flex: 3,
                            child: Container(
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: owner == 0
                                    ? Colors.transparent
                                    : owner == 1
                                        ? widget.accent.withValues(alpha: 0.35)
                                        : const Color(0xFFFF5E73).withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
