import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shared UI helpers
// ─────────────────────────────────────────────────────────────────────────────

Widget _statusPill(String text, Color accent, Color onBg, Color surface,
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
              style: TextStyle(
                color: onBg,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onReset != null)
            IconButton(
              onPressed: onReset,
              icon: Icon(Icons.refresh_rounded, color: accent, size: 20),
              tooltip: 'Сначала',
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
// 1. ШАХМАТЫ (Chess 8x8 — legal moves, captures, promotion, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class ChessGame extends StatefulWidget {
  const ChessGame({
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
  State<ChessGame> createState() => _ChessGameState();
}

class _ChessGameState extends State<ChessGame> {
  // Uppercase = White (player 1, bottom), Lowercase = Black (player 2 / AI, top)
  late List<List<String>> _b;
  bool _whiteTurn = true;
  (int, int)? _sel;
  List<(int, int)> _targets = [];
  String? _winner;
  bool _aiThinking = false;
  final _rng = math.Random();

  static const _glyphs = {
    'K': '♔', 'Q': '♕', 'R': '♖', 'B': '♗', 'N': '♘', 'P': '♙',
    'k': '♚', 'q': '♛', 'r': '♜', 'b': '♝', 'n': '♞', 'p': '♟',
  };

  static const _vals = {
    'P': 10, 'N': 32, 'B': 33, 'R': 50, 'Q': 90, 'K': 900,
    'p': 10, 'n': 32, 'b': 33, 'r': 50, 'q': 90, 'k': 900,
  };

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _b = [
      ['r', 'n', 'b', 'q', 'k', 'b', 'n', 'r'],
      List.filled(8, 'p'),
      List.filled(8, ''),
      List.filled(8, ''),
      List.filled(8, ''),
      List.filled(8, ''),
      List.filled(8, 'P'),
      ['R', 'N', 'B', 'Q', 'K', 'B', 'N', 'R'],
    ];
    _whiteTurn = true;
    _sel = null;
    _targets = [];
    _winner = null;
    _aiThinking = false;
    setState(() {});
  }

  bool _isWhite(String p) => p.isNotEmpty && p == p.toUpperCase();
  bool _inBounds(int r, int c) => r >= 0 && r < 8 && c >= 0 && c < 8;

  List<(int, int)> _movesFor(int r, int c) {
    final p = _b[r][c];
    if (p.isEmpty) return [];
    final w = _isWhite(p);
    final kind = p.toUpperCase();
    final res = <(int, int)>[];

    void addSlide(List<(int, int)> dirs) {
      for (final (dr, dc) in dirs) {
        var nr = r + dr;
        var nc = c + dc;
        while (_inBounds(nr, nc)) {
          final t = _b[nr][nc];
          if (t.isEmpty) {
            res.add((nr, nc));
          } else {
            if (_isWhite(t) != w) res.add((nr, nc));
            break;
          }
          nr += dr;
          nc += dc;
        }
      }
    }

    if (kind == 'P') {
      final dir = w ? -1 : 1;
      final startRow = w ? 6 : 1;
      if (_inBounds(r + dir, c) && _b[r + dir][c].isEmpty) {
        res.add((r + dir, c));
        if (r == startRow && _b[r + 2 * dir][c].isEmpty) {
          res.add((r + 2 * dir, c));
        }
      }
      for (final dc in [-1, 1]) {
        final nr = r + dir;
        final nc = c + dc;
        if (_inBounds(nr, nc) &&
            _b[nr][nc].isNotEmpty &&
            _isWhite(_b[nr][nc]) != w) {
          res.add((nr, nc));
        }
      }
    } else if (kind == 'N') {
      for (final (dr, dc) in [
        (-2, -1), (-2, 1), (-1, -2), (-1, 2),
        (1, -2), (1, 2), (2, -1), (2, 1),
      ]) {
        final nr = r + dr;
        final nc = c + dc;
        if (_inBounds(nr, nc) && (_b[nr][nc].isEmpty || _isWhite(_b[nr][nc]) != w)) {
          res.add((nr, nc));
        }
      }
    } else if (kind == 'B') {
      addSlide([(-1, -1), (-1, 1), (1, -1), (1, 1)]);
    } else if (kind == 'R') {
      addSlide([(-1, 0), (1, 0), (0, -1), (0, 1)]);
    } else if (kind == 'Q') {
      addSlide([
        (-1, -1), (-1, 1), (1, -1), (1, 1),
        (-1, 0), (1, 0), (0, -1), (0, 1),
      ]);
    } else if (kind == 'K') {
      for (var dr = -1; dr <= 1; dr++) {
        for (var dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          final nr = r + dr;
          final nc = c + dc;
          if (_inBounds(nr, nc) && (_b[nr][nc].isEmpty || _isWhite(_b[nr][nc]) != w)) {
            res.add((nr, nc));
          }
        }
      }
    }
    return res;
  }

  void _applyMove(int sr, int sc, int dr, int dc) {
    final moving = _b[sr][sc];
    final captured = _b[dr][dc];
    _b[dr][dc] = moving;
    _b[sr][sc] = '';

    // Pawn promotion
    if (moving == 'P' && dr == 0) _b[dr][dc] = 'Q';
    if (moving == 'p' && dr == 7) _b[dr][dc] = 'q';

    if (captured == 'k') {
      _winner = 'Победили белые!';
    } else if (captured == 'K') {
      _winner = 'Победили чёрные!';
    } else {
      _whiteTurn = !_whiteTurn;
    }

    _sel = null;
    _targets = [];
    setState(() {});

    if (_winner == null && widget.vsAi && !_whiteTurn) {
      _aiMove();
    }
  }

  void _aiMove() {
    _aiThinking = true;
    setState(() {});
    Timer(const Duration(milliseconds: 350), () {
      if (!mounted || _winner != null) return;
      final candidates = <(int, int, int, int, int)>[];
      for (var r = 0; r < 8; r++) {
        for (var c = 0; c < 8; c++) {
          final p = _b[r][c];
          if (p.isEmpty || _isWhite(p)) continue;
          for (final (nr, nc) in _movesFor(r, c)) {
            final cap = _b[nr][nc];
            var score = _rng.nextInt(4);
            if (cap.isNotEmpty) score += (_vals[cap] ?? 5) * 10;
            // Center preference
            if (nr >= 2 && nr <= 5 && nc >= 2 && nc <= 5) score += 6;
            if (p == 'p') score += nr;
            candidates.add((r, c, nr, nc, score));
          }
        }
      }
      _aiThinking = false;
      if (candidates.isEmpty) {
        _winner = 'Победили белые!';
        setState(() {});
        return;
      }
      candidates.sort((a, b) => b.$5.compareTo(a.$5));
      final top = candidates.first;
      _applyMove(top.$1, top.$2, top.$3, top.$4);
    });
  }

  void _onTap(int r, int c) {
    if (_winner != null || _aiThinking) return;
    if (widget.vsAi && !_whiteTurn) return;

    if (_sel != null && _targets.contains((r, c))) {
      _applyMove(_sel!.$1, _sel!.$2, r, c);
      return;
    }

    final p = _b[r][c];
    if (p.isNotEmpty && _isWhite(p) == _whiteTurn) {
      setState(() {
        _sel = (r, c);
        _targets = _movesFor(r, c);
      });
    } else {
      setState(() {
        _sel = null;
        _targets = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _winner ??
        (_aiThinking
            ? 'Ход ИИ…'
            : _whiteTurn
                ? 'Ход белых'
                : 'Ход чёрных');

    return Column(
      children: [
        _statusPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Column(
                    children: List.generate(8, (r) {
                      return Expanded(
                        child: Row(
                          children: List.generate(8, (c) {
                            final isLight = (r + c).isEven;
                            final isSel = _sel == (r, c);
                            final isTarget = _targets.contains((r, c));
                            final p = _b[r][c];
                            Color bg = isLight
                                ? const Color(0xFF2B3140)
                                : const Color(0xFF171A22);
                            if (isSel) {
                              bg = widget.accent.withValues(alpha: 0.55);
                            }
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _onTap(r, c),
                                child: Container(
                                  color: bg,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (isTarget && p.isEmpty)
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(
                                            color: widget.accent
                                                .withValues(alpha: 0.8),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      if (isTarget && p.isNotEmpty)
                                        Container(
                                          margin: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: const Color(0xFFFF5E73),
                                              width: 2.5,
                                            ),
                                          ),
                                        ),
                                      if (p.isNotEmpty)
                                        Text(
                                          _glyphs[p] ?? '',
                                          style: TextStyle(
                                            fontSize: 30,
                                            color: _isWhite(p)
                                                ? Colors.white
                                                : const Color(0xFF7CA9FF),
                                            shadows: const [
                                              Shadow(
                                                blurRadius: 4,
                                                color: Colors.black87,
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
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
// 2. ШАШКИ (Russian Checkers 8x8 — captures, kings, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class CheckersGame extends StatefulWidget {
  const CheckersGame({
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
  State<CheckersGame> createState() => _CheckersGameState();
}

class _CheckersGameState extends State<CheckersGame> {
  // 0=empty, 1=white, 2=white king, -1=black, -2=black king
  late List<List<int>> _b;
  bool _whiteTurn = true;
  (int, int)? _sel;
  List<(int, int, int, int)> _legal = [];
  String? _winner;
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _b = List.generate(8, (r) {
      return List.generate(8, (c) {
        if ((r + c).isOdd) {
          if (r < 3) return -1;
          if (r > 4) return 1;
        }
        return 0;
      });
    });
    _whiteTurn = true;
    _sel = null;
    _winner = null;
    _recomputeLegal();
    setState(() {});
  }

  bool _isSide(int v, bool white) => white ? v > 0 : v < 0;
  bool _in(int r, int c) => r >= 0 && r < 8 && c >= 0 && c < 8;

  List<(int, int, int, int)> _capturesFrom(int r, int c) {
    final v = _b[r][c];
    if (v == 0) return [];
    final w = v > 0;
    final res = <(int, int, int, int)>[];
    for (final (dr, dc) in [(-1, -1), (-1, 1), (1, -1), (1, 1)]) {
      final mr = r + dr;
      final mc = c + dc;
      final lr = r + 2 * dr;
      final lc = c + 2 * dc;
      if (_in(lr, lc) && _b[mr][mc] != 0 && _isSide(_b[mr][mc], !w) && _b[lr][lc] == 0) {
        res.add((r, c, lr, lc));
      }
    }
    return res;
  }

  List<(int, int, int, int)> _stepsFrom(int r, int c) {
    final v = _b[r][c];
    if (v == 0) return [];
    final w = v > 0;
    final isKing = v.abs() == 2;
    final dirs = isKing
        ? [(-1, -1), (-1, 1), (1, -1), (1, 1)]
        : (w ? [(-1, -1), (-1, 1)] : [(1, -1), (1, 1)]);
    final res = <(int, int, int, int)>[];
    for (final (dr, dc) in dirs) {
      final nr = r + dr;
      final nc = c + dc;
      if (_in(nr, nc) && _b[nr][nc] == 0) {
        res.add((r, c, nr, nc));
      }
    }
    return res;
  }

  void _recomputeLegal() {
    final caps = <(int, int, int, int)>[];
    final steps = <(int, int, int, int)>[];
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (_isSide(_b[r][c], _whiteTurn)) {
          caps.addAll(_capturesFrom(r, c));
          steps.addAll(_stepsFrom(r, c));
        }
      }
    }
    _legal = caps.isNotEmpty ? caps : steps;
    if (_legal.isEmpty) {
      _winner = _whiteTurn ? 'Победили чёрные!' : 'Победили белые!';
    }
  }

  void _doMove(int sr, int sc, int dr, int dc) {
    final v = _b[sr][sc];
    final isCap = (dr - sr).abs() == 2;
    _b[sr][sc] = 0;
    if (isCap) {
      _b[(sr + dr) ~/ 2][(sc + dc) ~/ 2] = 0;
    }
    var nv = v;
    if (v == 1 && dr == 0) nv = 2;
    if (v == -1 && dr == 7) nv = -2;
    _b[dr][dc] = nv;

    if (isCap) {
      final more = _capturesFrom(dr, dc);
      if (more.isNotEmpty) {
        _sel = (dr, dc);
        _legal = more;
        setState(() {});
        if (widget.vsAi && !_whiteTurn) _runAi();
        return;
      }
    }

    _whiteTurn = !_whiteTurn;
    _sel = null;
    _recomputeLegal();
    setState(() {});

    if (_winner == null && widget.vsAi && !_whiteTurn) {
      _runAi();
    }
  }

  void _runAi() {
    Timer(const Duration(milliseconds: 350), () {
      if (!mounted || _winner != null || _legal.isEmpty) return;
      final m = _legal[_rng.nextInt(_legal.length)];
      _doMove(m.$1, m.$2, m.$3, m.$4);
    });
  }

  void _onTap(int r, int c) {
    if (_winner != null) return;
    if (widget.vsAi && !_whiteTurn) return;

    if (_sel != null) {
      final match = _legal.where((m) => m.$1 == _sel!.$1 && m.$2 == _sel!.$2 && m.$3 == r && m.$4 == c);
      if (match.isNotEmpty) {
        final m = match.first;
        _doMove(m.$1, m.$2, m.$3, m.$4);
        return;
      }
    }

    if (_legal.any((m) => m.$1 == r && m.$2 == c)) {
      setState(() => _sel = (r, c));
    } else {
      setState(() => _sel = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    var wCnt = 0;
    var bCnt = 0;
    for (final row in _b) {
      for (final v in row) {
        if (v > 0) wCnt++;
        if (v < 0) bCnt++;
      }
    }
    final status = _winner ??
        '${_whiteTurn ? "Ход белых" : "Ход чёрных"}  ·  $wCnt : $bCnt';

    final targets = _sel == null
        ? <(int, int)>{}
        : _legal
            .where((m) => m.$1 == _sel!.$1 && m.$2 == _sel!.$2)
            .map((m) => (m.$3, m.$4))
            .toSet();

    return Column(
      children: [
        _statusPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Column(
                    children: List.generate(8, (r) {
                      return Expanded(
                        child: Row(
                          children: List.generate(8, (c) {
                            final isLight = (r + c).isEven;
                            final isSel = _sel == (r, c);
                            final isTgt = targets.contains((r, c));
                            final v = _b[r][c];
                            Color bg = isLight
                                ? const Color(0xFF2B3140)
                                : const Color(0xFF171A22);
                            if (isSel) bg = widget.accent.withValues(alpha: 0.45);
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _onTap(r, c),
                                child: Container(
                                  color: bg,
                                  alignment: Alignment.center,
                                  child: isTgt
                                      ? Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                            color: widget.accent,
                                            shape: BoxShape.circle,
                                          ),
                                        )
                                      : v == 0
                                          ? null
                                          : Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: v > 0
                                                    ? Colors.white
                                                    : const Color(0xFF3B82F6),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: v > 0
                                                      ? Colors.white70
                                                      : const Color(0xFF93C5FD),
                                                  width: 2.5,
                                                ),
                                              ),
                                              child: v.abs() == 2
                                                  ? const Icon(
                                                      Icons.workspace_premium_rounded,
                                                      size: 16,
                                                      color: Colors.amber,
                                                    )
                                                  : null,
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
// 3. ОТЕЛЛО (Othello / Reversi 8x8 — AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class OthelloGame extends StatefulWidget {
  const OthelloGame({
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
  State<OthelloGame> createState() => _OthelloGameState();
}

class _OthelloGameState extends State<OthelloGame> {
  // 0=empty, 1=player1 (blue/light), 2=player2/AI (dark/white)
  late List<List<int>> _b;
  int _turn = 1;
  String? _winner;
  final _dirs = const [
    (-1, -1), (-1, 0), (-1, 1),
    (0, -1), (0, 1),
    (1, -1), (1, 0), (1, 1),
  ];

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _b = List.generate(8, (_) => List.filled(8, 0));
    _b[3][3] = 2;
    _b[3][4] = 1;
    _b[4][3] = 1;
    _b[4][4] = 2;
    _turn = 1;
    _winner = null;
    setState(() {});
  }

  List<(int, int)> _flips(int r, int c, int player) {
    if (_b[r][c] != 0) return [];
    final opp = player == 1 ? 2 : 1;
    final all = <(int, int)>[];
    for (final (dr, dc) in _dirs) {
      final line = <(int, int)>[];
      var nr = r + dr;
      var nc = c + dc;
      while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8 && _b[nr][nc] == opp) {
        line.add((nr, nc));
        nr += dr;
        nc += dc;
      }
      if (line.isNotEmpty &&
          nr >= 0 && nr < 8 && nc >= 0 && nc < 8 &&
          _b[nr][nc] == player) {
        all.addAll(line);
      }
    }
    return all;
  }

  List<(int, int)> _validMoves(int player) {
    final res = <(int, int)>[];
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (_flips(r, c, player).isNotEmpty) res.add((r, c));
      }
    }
    return res;
  }

  void _place(int r, int c) {
    final fl = _flips(r, c, _turn);
    if (fl.isEmpty) return;
    _b[r][c] = _turn;
    for (final (fr, fc) in fl) {
      _b[fr][fc] = _turn;
    }

    final next = _turn == 1 ? 2 : 1;
    if (_validMoves(next).isNotEmpty) {
      _turn = next;
    } else if (_validMoves(_turn).isEmpty) {
      final (s1, s2) = _scores();
      _winner = s1 > s2
          ? 'Победа Игрока 1 ($s1 : $s2)'
          : s2 > s1
              ? 'Победа Игрока 2 ($s2 : $s1)'
              : 'Ничья ($s1 : $s2)';
    }
    setState(() {});

    if (_winner == null && widget.vsAi && _turn == 2) {
      Timer(const Duration(milliseconds: 350), () {
        if (!mounted || _winner != null || _turn != 2) return;
        final moves = _validMoves(2);
        if (moves.isEmpty) return;
        // Prefer corners & max flips
        moves.sort((a, b) {
          final ca = (a.$1 == 0 || a.$1 == 7) && (a.$2 == 0 || a.$2 == 7) ? 50 : 0;
          final cb = (b.$1 == 0 || b.$1 == 7) && (b.$2 == 0 || b.$2 == 7) ? 50 : 0;
          final sa = ca + _flips(a.$1, a.$2, 2).length;
          final sb = cb + _flips(b.$1, b.$2, 2).length;
          return sb.compareTo(sa);
        });
        _place(moves.first.$1, moves.first.$2);
      });
    }
  }

  (int, int) _scores() {
    var s1 = 0;
    var s2 = 0;
    for (final row in _b) {
      for (final v in row) {
        if (v == 1) s1++;
        if (v == 2) s2++;
      }
    }
    return (s1, s2);
  }

  @override
  Widget build(BuildContext context) {
    final (s1, s2) = _scores();
    final valid = _validMoves(_turn).toSet();
    final status = _winner ??
        '${_turn == 1 ? "Синие" : "Белые"}  ·  $s1 : $s2';

    return Column(
      children: [
        _statusPill(status, widget.accent, widget.onBg, widget.surface,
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
                    color: const Color(0xFF141720),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Column(
                    children: List.generate(8, (r) {
                      return Expanded(
                        child: Row(
                          children: List.generate(8, (c) {
                            final v = _b[r][c];
                            final canPlay =
                                valid.contains((r, c)) && !(widget.vsAi && _turn == 2);
                            return Expanded(
                              child: GestureDetector(
                                onTap: canPlay ? () => _place(r, c) : null,
                                child: Container(
                                  margin: const EdgeInsets.all(1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1F2430),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  alignment: Alignment.center,
                                  child: v != 0
                                      ? Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: v == 1
                                                ? const Color(0xFF3B82F6)
                                                : Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        )
                                      : canPlay
                                          ? Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: widget.accent
                                                    .withValues(alpha: 0.55),
                                                shape: BoxShape.circle,
                                              ),
                                            )
                                          : null,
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
// 4. МОРСКОЙ БОЙ (Battleship 10x10 — fleet, AI hunt, blind 2P curtain)
// ─────────────────────────────────────────────────────────────────────────────

class BattleshipGame extends StatefulWidget {
  const BattleshipGame({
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
  State<BattleshipGame> createState() => _BattleshipGameState();
}

class _BattleshipGameState extends State<BattleshipGame> {
  static const _fleet = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
  // 0=empty, 1=ship, 2=miss, 3=hit
  late List<List<int>> _p1;
  late List<List<int>> _p2;
  bool _p1Turn = true;
  bool _started = false;
  bool _passScreen = false;
  String? _winner;
  final _rng = math.Random();
  final _aiTargets = <(int, int)>[];

  @override
  void initState() {
    super.initState();
    _reset();
  }

  List<List<int>> _genBoard() {
    final b = List.generate(10, (_) => List.filled(10, 0));
    for (final len in _fleet) {
      var placed = false;
      for (var tries = 0; tries < 200 && !placed; tries++) {
        final horiz = _rng.nextBool();
        final r = _rng.nextInt(horiz ? 10 : 11 - len);
        final c = _rng.nextInt(horiz ? 11 - len : 10);
        var ok = true;
        for (var i = 0; i < len; i++) {
          final cr = r + (horiz ? 0 : i);
          final cc = c + (horiz ? i : 0);
          for (var dr = -1; dr <= 1; dr++) {
            for (var dc = -1; dc <= 1; dc++) {
              final nr = cr + dr;
              final nc = cc + dc;
              if (nr >= 0 && nr < 10 && nc >= 0 && nc < 10 && b[nr][nc] != 0) {
                ok = false;
              }
            }
          }
        }
        if (ok) {
          for (var i = 0; i < len; i++) {
            b[r + (horiz ? 0 : i)][c + (horiz ? i : 0)] = 1;
          }
          placed = true;
        }
      }
    }
    return b;
  }

  void _reset() {
    _p1 = _genBoard();
    _p2 = _genBoard();
    _p1Turn = true;
    _started = false;
    _passScreen = false;
    _winner = null;
    _aiTargets.clear();
    setState(() {});
  }

  int _shipsLeft(List<List<int>> b) {
    var cnt = 0;
    for (final row in b) {
      for (final v in row) {
        if (v == 1) cnt++;
      }
    }
    return cnt;
  }

  void _shoot(int r, int c) {
    if (_winner != null || _passScreen) return;
    if (!_started) _started = true;
    final target = _p1Turn ? _p2 : _p1;
    if (target[r][c] == 2 || target[r][c] == 3) return;

    final hit = target[r][c] == 1;
    target[r][c] = hit ? 3 : 2;

    if (_shipsLeft(target) == 0) {
      _winner = _p1Turn ? 'Победа Игрока 1!' : (widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!');
      setState(() {});
      return;
    }

    if (hit) {
      setState(() {});
      return;
    }

    if (widget.vsAi && _p1Turn) {
      _p1Turn = false;
      setState(() {});
      _aiShoot();
    } else if (!widget.vsAi) {
      _p1Turn = !_p1Turn;
      _passScreen = true;
      setState(() {});
    }
  }

  void _aiShoot() {
    Timer(const Duration(milliseconds: 350), () {
      if (!mounted || _winner != null) return;
      int r;
      int c;
      if (_aiTargets.isNotEmpty) {
        final t = _aiTargets.removeAt(0);
        r = t.$1;
        c = t.$2;
        if (_p1[r][c] == 2 || _p1[r][c] == 3) {
          _aiShoot();
          return;
        }
      } else {
        final open = <(int, int)>[];
        for (var i = 0; i < 10; i++) {
          for (var j = 0; j < 10; j++) {
            if (_p1[i][j] == 0 || _p1[i][j] == 1) open.add((i, j));
          }
        }
        if (open.isEmpty) return;
        final pick = open[_rng.nextInt(open.length)];
        r = pick.$1;
        c = pick.$2;
      }

      final hit = _p1[r][c] == 1;
      _p1[r][c] = hit ? 3 : 2;
      if (hit) {
        for (final (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
          final nr = r + dr;
          final nc = c + dc;
          if (nr >= 0 && nr < 10 && nc >= 0 && nc < 10 && (_p1[nr][nc] == 0 || _p1[nr][nc] == 1)) {
            _aiTargets.add((nr, nc));
          }
        }
        if (_shipsLeft(_p1) == 0) {
          _winner = 'Победил ИИ!';
          setState(() {});
          return;
        }
        setState(() {});
        _aiShoot();
      } else {
        _p1Turn = true;
        setState(() {});
      }
    });
  }

  Widget _grid(List<List<int>> b, {required bool hideShips, required bool interactive}) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFF141720),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          children: List.generate(10, (r) {
            return Expanded(
              child: Row(
                children: List.generate(10, (c) {
                  final v = b[r][c];
                  Color bg = const Color(0xFF1E2330);
                  Widget? child;
                  if (v == 1 && !hideShips) {
                    bg = const Color(0xFF3B82F6).withValues(alpha: 0.75);
                  } else if (v == 2) {
                    child = const Icon(Icons.circle, size: 7, color: Colors.white54);
                  } else if (v == 3) {
                    bg = const Color(0xFFE11D48).withValues(alpha: 0.85);
                    child = const Icon(Icons.close_rounded, size: 16, color: Colors.white);
                  }
                  return Expanded(
                    child: GestureDetector(
                      onTap: interactive ? () => _shoot(r, c) : null,
                      child: Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        alignment: Alignment.center,
                        child: child,
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_passScreen) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                child: const Text('Готов стрелять'),
              ),
            ],
          ),
        ),
      );
    }

    final status = _winner ??
        '${_p1Turn ? "Ход Игрока 1" : (widget.vsAi ? "Ход ИИ" : "Ход Игрока 2")}  ·  Осталось: ${_shipsLeft(_p1Turn ? _p2 : _p1)}';

    return Column(
      children: [
        _statusPill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _reset),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                Text(
                  'Поле противника',
                  style: TextStyle(color: widget.onBg.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                _grid(
                  _p1Turn ? _p2 : _p1,
                  hideShips: _winner == null,
                  interactive: _winner == null && (_p1Turn || !widget.vsAi),
                ),
                if (!_started) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.shuffle_rounded, size: 18),
                    label: const Text('Переставить корабли'),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Твой флот',
                  style: TextStyle(color: widget.onBg.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: 180,
                  child: _grid(
                    _p1Turn ? _p1 : _p2,
                    hideShips: false,
                    interactive: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
