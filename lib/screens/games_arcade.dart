import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

Widget _arcadePill(String text, Color accent, Color onBg, Color surface,
    {VoidCallback? onReset}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
// 5. АЭРОХОККЕЙ (Air Hockey — mallets, puck, goals, friction, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class AirHockeyGame extends StatefulWidget {
  const AirHockeyGame({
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
  State<AirHockeyGame> createState() => _AirHockeyGameState();
}

class _AirHockeyGameState extends State<AirHockeyGame> {
  Timer? _timer;
  // Normalized arena [0..1] x [0..1]
  double _px = 0.5, _py = 0.5;
  double _vx = 0.008, _vy = 0.011;
  double _m1x = 0.5, _m1y = 0.82; // Bottom player
  double _m2x = 0.5, _m2y = 0.18; // Top player / AI
  int _s1 = 0, _s2 = 0;
  String? _winner;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetAll() {
    _s1 = 0;
    _s2 = 0;
    _winner = null;
    _resetPuck(1);
    setState(() {});
  }

  void _resetPuck(int dir) {
    _px = 0.5;
    _py = 0.5;
    _vx = (math.Random().nextDouble() - 0.5) * 0.012;
    _vy = dir * 0.009;
    _m1x = 0.5;
    _m1y = 0.82;
    _m2x = 0.5;
    _m2y = 0.18;
  }

  void _collide(double mx, double my) {
    final dx = _px - mx;
    final dy = _py - my;
    final dist = math.sqrt(dx * dx + dy * dy);
    const minDist = 0.095;
    if (dist < minDist && dist > 0.0001) {
      final nx = dx / dist;
      final ny = dy / dist;
      _px = mx + nx * minDist;
      _py = my + ny * minDist;
      final speed = math.max(0.019, math.sqrt(_vx * _vx + _vy * _vy) * 1.12).clamp(0.0, 0.032);
      _vx = nx * speed;
      _vy = ny * speed;
    }
  }

  void _tick() {
    if (!mounted || _winner != null) return;
    _px += _vx;
    _py += _vy;
    _vx *= 0.996;
    _vy *= 0.996;

    if (_px < 0.04) {
      _px = 0.04;
      _vx = _vx.abs();
    } else if (_px > 0.96) {
      _px = 0.96;
      _vx = -_vx.abs();
    }

    // Goals in center [0.3..0.7]
    final inGoal = _px > 0.3 && _px < 0.7;
    if (_py < 0.025) {
      if (inGoal) {
        _s1++;
        if (_s1 >= 7) {
          _winner = 'Победа Игрока 1!';
        } else {
          _resetPuck(-1);
        }
      } else {
        _py = 0.025;
        _vy = _vy.abs();
      }
    } else if (_py > 0.975) {
      if (inGoal) {
        _s2++;
        if (_s2 >= 7) {
          _winner = widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!';
        } else {
          _resetPuck(1);
        }
      } else {
        _py = 0.975;
        _vy = -_vy.abs();
      }
    }

    if (widget.vsAi) {
      final targetX = _py < 0.55 ? _px : 0.5;
      _m2x += (targetX - _m2x).clamp(-0.018, 0.018);
      final targetY = _py < 0.45 ? (_py - 0.06).clamp(0.08, 0.42) : 0.16;
      _m2y += (targetY - _m2y).clamp(-0.015, 0.015);
    }

    _collide(_m1x, _m1y);
    _collide(_m2x, _m2y);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final status = _winner ?? 'Счёт: $_s2 (Верх)  :  $_s1 (Низ) · до 7';
    return Column(
      children: [
        _arcadePill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _resetAll),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: LayoutBuilder(builder: (context, cons) {
              final w = cons.maxWidth;
              final h = cons.maxHeight;
              return GestureDetector(
                onPanUpdate: (d) {
                  final nx = (d.localPosition.dx / w).clamp(0.08, 0.92);
                  final ny = (d.localPosition.dy / h).clamp(0.06, 0.94);
                  setState(() {
                    if (ny >= 0.5) {
                      _m1x = nx;
                      _m1y = ny.clamp(0.55, 0.94);
                    } else if (!widget.vsAi) {
                      _m2x = nx;
                      _m2y = ny.clamp(0.06, 0.45);
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF141821),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: widget.accent.withValues(alpha: 0.45), width: 2),
                  ),
                  child: CustomPaint(
                    size: Size(w, h),
                    painter: _AirHockeyPainter(
                      px: _px, py: _py,
                      m1x: _m1x, m1y: _m1y,
                      m2x: _m2x, m2y: _m2y,
                      accent: widget.accent,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _AirHockeyPainter extends CustomPainter {
  _AirHockeyPainter({
    required this.px, required this.py,
    required this.m1x, required this.m1y,
    required this.m2x, required this.m2y,
    required this.accent,
  });

  final double px, py, m1x, m1y, m2x, m2y;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, h / 2), Offset(w, h / 2), linePaint);
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.16, linePaint);

    // Goals
    final goalPaint = Paint()
      ..color = accent.withValues(alpha: 0.7)
      ..strokeWidth = 6;
    canvas.drawLine(Offset(w * 0.3, 3), Offset(w * 0.7, 3), goalPaint);
    canvas.drawLine(Offset(w * 0.3, h - 3), Offset(w * 0.7, h - 3), goalPaint);

    // Mallets
    canvas.drawCircle(Offset(m2x * w, m2y * h), w * 0.068,
        Paint()..color = const Color(0xFFFF5E73));
    canvas.drawCircle(Offset(m1x * w, m1y * h), w * 0.068,
        Paint()..color = accent);

    // Puck
    canvas.drawCircle(Offset(px * w, py * h), w * 0.042,
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _AirHockeyPainter old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// 6. ПИНГ-ПОНГ (Pong — acceleration, spin, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class PongGame extends StatefulWidget {
  const PongGame({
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
  State<PongGame> createState() => _PongGameState();
}

class _PongGameState extends State<PongGame> {
  Timer? _timer;
  double _bx = 0.5, _by = 0.5;
  double _vx = 0.011, _vy = 0.012;
  double _p1 = 0.5, _p2 = 0.5;
  int _s1 = 0, _s2 = 0;
  String? _winner;
  static const _pw = 0.24;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetAll() {
    _s1 = 0;
    _s2 = 0;
    _winner = null;
    _resetBall(1);
    setState(() {});
  }

  void _resetBall(int dir) {
    _bx = 0.5;
    _by = 0.5;
    _vx = (math.Random().nextBool() ? 1 : -1) * 0.009;
    _vy = dir * 0.011;
  }

  void _tick() {
    if (!mounted || _winner != null) return;
    _bx += _vx;
    _by += _vy;

    if (_bx < 0.03 || _bx > 0.97) {
      _vx = -_vx;
      _bx = _bx.clamp(0.03, 0.97);
    }

    if (widget.vsAi) {
      _p2 += (_bx - _p2).clamp(-0.016, 0.016);
      _p2 = _p2.clamp(_pw / 2, 1 - _pw / 2);
    }

    if (_by >= 0.89 && _by <= 0.94 && (_bx - _p1).abs() <= _pw / 2 + 0.03) {
      final offset = (_bx - _p1) / (_pw / 2);
      _vy = -(_vy.abs() * 1.05).clamp(0.011, 0.024);
      _vx = offset * 0.016;
      _by = 0.885;
    } else if (_by <= 0.11 && _by >= 0.06 && (_bx - _p2).abs() <= _pw / 2 + 0.03) {
      final offset = (_bx - _p2) / (_pw / 2);
      _vy = (_vy.abs() * 1.05).clamp(0.011, 0.024);
      _vx = offset * 0.016;
      _by = 0.115;
    }

    if (_by > 1.0) {
      _s2++;
      if (_s2 >= 7) {
        _winner = widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!';
      } else {
        _resetBall(-1);
      }
    } else if (_by < 0.0) {
      _s1++;
      if (_s1 >= 7) {
        _winner = 'Победа Игрока 1!';
      } else {
        _resetBall(1);
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final status = _winner ?? 'Счёт: $_s2  :  $_s1 · до 7';
    return Column(
      children: [
        _arcadePill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _resetAll),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: LayoutBuilder(builder: (context, cons) {
              final w = cons.maxWidth;
              final h = cons.maxHeight;
              return GestureDetector(
                onPanUpdate: (d) {
                  final nx = (d.localPosition.dx / w).clamp(_pw / 2, 1 - _pw / 2);
                  setState(() {
                    if (d.localPosition.dy > h / 2) {
                      _p1 = nx;
                    } else if (!widget.vsAi) {
                      _p2 = nx;
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF141821),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: CustomPaint(
                    size: Size(w, h),
                    painter: _PongPainter(
                      bx: _bx, by: _by, p1: _p1, p2: _p2, pw: _pw, accent: widget.accent,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _PongPainter extends CustomPainter {
  _PongPainter({
    required this.bx, required this.by,
    required this.p1, required this.p2,
    required this.pw, required this.accent,
  });

  final double bx, by, p1, p2, pw;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawLine(
      Offset(0, h / 2), Offset(w, h / 2),
      Paint()..color = Colors.white.withValues(alpha: 0.14)..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(p2 * w, h * 0.08), width: pw * w, height: 14),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFFFF5E73),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(p1 * w, h * 0.92), width: pw * w, height: 14),
        const Radius.circular(7),
      ),
      Paint()..color = accent,
    );
    canvas.drawCircle(Offset(bx * w, by * h), 10, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _PongPainter old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// 7. ТАНКИ-ДУЭЛЬ (Tank Duel — arena, cover, ricochets, HP, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class _Bullet {
  _Bullet(this.x, this.y, this.vx, this.vy, this.owner, this.bounces);
  double x, y, vx, vy;
  int owner;
  int bounces;
}

class TanksDuelGame extends StatefulWidget {
  const TanksDuelGame({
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
  State<TanksDuelGame> createState() => _TanksDuelGameState();
}

class _TanksDuelGameState extends State<TanksDuelGame> {
  Timer? _timer;
  double _t1x = 0.5, _t1y = 0.84, _t1a = -math.pi / 2;
  double _t2x = 0.5, _t2y = 0.16, _t2a = math.pi / 2;
  int _hp1 = 3, _hp2 = 3;
  int _s1 = 0, _s2 = 0;
  int _cd1 = 0, _cd2 = 0;
  int _aiMoveDir = 1;
  int _aiTimer = 0;
  final _bullets = <_Bullet>[];
  String? _banner;

  // Normalized cover blocks [x, y, w, h]
  static const _walls = [
    Rect.fromLTWH(0.18, 0.44, 0.22, 0.12),
    Rect.fromLTWH(0.60, 0.44, 0.22, 0.12),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 20), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetMatch() {
    _s1 = 0;
    _s2 = 0;
    _resetRound();
  }

  void _resetRound() {
    _t1x = 0.5;
    _t1y = 0.84;
    _t1a = -math.pi / 2;
    _t2x = 0.5;
    _t2y = 0.16;
    _t2a = math.pi / 2;
    _hp1 = 3;
    _hp2 = 3;
    _cd1 = 0;
    _cd2 = 0;
    _bullets.clear();
    _banner = null;
    setState(() {});
  }

  void _fire(int owner) {
    if (_banner != null) return;
    if (owner == 1 && _cd1 == 0) {
      _bullets.add(_Bullet(
        _t1x + math.cos(_t1a) * 0.06,
        _t1y + math.sin(_t1a) * 0.06,
        math.cos(_t1a) * 0.022,
        math.sin(_t1a) * 0.022,
        1, 2,
      ));
      _cd1 = 18;
    } else if (owner == 2 && _cd2 == 0) {
      _bullets.add(_Bullet(
        _t2x + math.cos(_t2a) * 0.06,
        _t2y + math.sin(_t2a) * 0.06,
        math.cos(_t2a) * 0.022,
        math.sin(_t2a) * 0.022,
        2, 2,
      ));
      _cd2 = 20;
    }
  }

  void _moveTank(int owner, double dx, double dy) {
    if (_banner != null) return;
    if (owner == 1) {
      _t1x = (_t1x + dx).clamp(0.08, 0.92);
      _t1y = (_t1y + dy).clamp(0.58, 0.92);
      _t1a = math.atan2(_t2y - _t1y, _t2x - _t1x);
    } else {
      _t2x = (_t2x + dx).clamp(0.08, 0.92);
      _t2y = (_t2y + dy).clamp(0.08, 0.42);
      _t2a = math.atan2(_t1y - _t2y, _t1x - _t2x);
    }
  }

  void _tick() {
    if (!mounted || _banner != null) return;
    if (_cd1 > 0) _cd1--;
    if (_cd2 > 0) _cd2--;

    _t1a = math.atan2(_t2y - _t1y, _t2x - _t1x);
    _t2a = math.atan2(_t1y - _t2y, _t1x - _t2x);

    if (widget.vsAi) {
      _aiTimer++;
      if (_aiTimer % 45 == 0) _aiMoveDir = -_aiMoveDir;
      _moveTank(2, _aiMoveDir * 0.008, 0);
      if (_aiTimer % 40 == 0) _fire(2);
    }

    for (var i = _bullets.length - 1; i >= 0; i--) {
      final b = _bullets[i];
      b.x += b.vx;
      b.y += b.vy;

      var remove = false;
      if (b.x < 0.02 || b.x > 0.98) {
        if (b.bounces > 0) {
          b.vx = -b.vx;
          b.bounces--;
          b.x = b.x.clamp(0.02, 0.98);
        } else {
          remove = true;
        }
      }
      if (b.y < 0.02 || b.y > 0.98) {
        if (b.bounces > 0) {
          b.vy = -b.vy;
          b.bounces--;
          b.y = b.y.clamp(0.02, 0.98);
        } else {
          remove = true;
        }
      }

      for (final w in _walls) {
        if (w.contains(Offset(b.x, b.y))) {
          if (b.bounces > 0) {
            b.vy = -b.vy;
            b.bounces--;
          } else {
            remove = true;
          }
          break;
        }
      }

      if (b.owner == 1 && math.sqrt(math.pow(b.x - _t2x, 2) + math.pow(b.y - _t2y, 2)) < 0.065) {
        _hp2--;
        remove = true;
        if (_hp2 <= 0) {
          _s1++;
          _banner = _s1 >= 3 ? 'Победа Игрока 1!' : 'Раунд за Игроком 1!';
        }
      } else if (b.owner == 2 && math.sqrt(math.pow(b.x - _t1x, 2) + math.pow(b.y - _t1y, 2)) < 0.065) {
        _hp1--;
        remove = true;
        if (_hp1 <= 0) {
          _s2++;
          _banner = _s2 >= 3
              ? (widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!')
              : (widget.vsAi ? 'Раунд за ИИ!' : 'Раунд за Игроком 2!');
        }
      }

      if (remove) _bullets.removeAt(i);
    }

    setState(() {});
  }

  Widget _tankControls(int owner, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _padBtn(Icons.arrow_back_rounded, () => _moveTank(owner, -0.055, 0), color),
              const SizedBox(width: 8),
              _padBtn(Icons.arrow_forward_rounded, () => _moveTank(owner, 0.055, 0), color),
            ],
          ),
          FilledButton.icon(
            onPressed: () => _fire(owner),
            style: FilledButton.styleFrom(backgroundColor: color),
            icon: const Icon(Icons.my_location_rounded, size: 18),
            label: const Text('Огонь'),
          ),
        ],
      ),
    );
  }

  Widget _padBtn(IconData icon, VoidCallback onTap, Color color) {
    return Material(
      color: color.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 48,
          height: 44,
          child: Icon(icon, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = 'Раунды $_s2:$_s1  ·  HP Верх:$_hp2 Низ:$_hp1';
    return Column(
      children: [
        _arcadePill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _resetMatch),
        if (!widget.vsAi) _tankControls(2, const Color(0xFFFF5E73)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF141821),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _TanksPainter(
                      t1x: _t1x, t1y: _t1y, t1a: _t1a,
                      t2x: _t2x, t2y: _t2y, t2a: _t2a,
                      bullets: _bullets,
                      walls: _walls,
                      accent: widget.accent,
                    ),
                  ),
                ),
                if (_banner != null)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF202126),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: widget.accent),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _banner!,
                            style: TextStyle(color: widget.onBg, fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: (_s1 >= 3 || _s2 >= 3) ? _resetMatch : _resetRound,
                            style: FilledButton.styleFrom(backgroundColor: widget.accent),
                            child: Text((_s1 >= 3 || _s2 >= 3) ? 'Новая игра' : 'Следующий раунд'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        _tankControls(1, widget.accent),
      ],
    );
  }
}

class _TanksPainter extends CustomPainter {
  _TanksPainter({
    required this.t1x, required this.t1y, required this.t1a,
    required this.t2x, required this.t2y, required this.t2a,
    required this.bullets,
    required this.walls,
    required this.accent,
  });

  final double t1x, t1y, t1a, t2x, t2y, t2a;
  final List<_Bullet> bullets;
  final List<Rect> walls;
  final Color accent;

  void _drawTank(Canvas c, Offset pos, double angle, Color col) {
    c.save();
    c.translate(pos.dx, pos.dy);
    c.rotate(angle);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 30, height: 26), const Radius.circular(6)),
      Paint()..color = col,
    );
    c.drawRect(const Rect.fromLTWH(0, -4, 22, 8), Paint()..color = Colors.white);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wallPaint = Paint()..color = const Color(0xFF2B3140);
    for (final r in walls) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(r.left * w, r.top * h, r.width * w, r.height * h),
          const Radius.circular(8),
        ),
        wallPaint,
      );
    }
    _drawTank(canvas, Offset(t2x * w, t2y * h), t2a, const Color(0xFFFF5E73));
    _drawTank(canvas, Offset(t1x * w, t1y * h), t1a, accent);

    for (final b in bullets) {
      canvas.drawCircle(
        Offset(b.x * w, b.y * h),
        5,
        Paint()..color = b.owner == 1 ? const Color(0xFF93C5FD) : const Color(0xFFFFA3B0),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TanksPainter old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// 8. СУМО-АРЕНА (Sumo Arena — ring push physics + dash, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class SumoArenaGame extends StatefulWidget {
  const SumoArenaGame({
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
  State<SumoArenaGame> createState() => _SumoArenaGameState();
}

class _SumoArenaGameState extends State<SumoArenaGame> {
  Timer? _timer;
  double _x1 = 0.0, _y1 = 0.35, _vx1 = 0, _vy1 = 0;
  double _x2 = 0.0, _y2 = -0.35, _vx2 = 0, _vy2 = 0;
  int _s1 = 0, _s2 = 0;
  String? _winner;
  int _cd1 = 0, _cd2 = 0;
  int _aiTick = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetAll() {
    _s1 = 0;
    _s2 = 0;
    _winner = null;
    _resetRound();
  }

  void _resetRound() {
    _x1 = 0.0;
    _y1 = 0.35;
    _vx1 = 0;
    _vy1 = 0;
    _x2 = 0.0;
    _y2 = -0.35;
    _vx2 = 0;
    _vy2 = 0;
    _cd1 = 0;
    _cd2 = 0;
    setState(() {});
  }

  void _dash(int player) {
    if (_winner != null) return;
    if (player == 1 && _cd1 == 0) {
      final dx = _x2 - _x1;
      final dy = _y2 - _y1;
      final d = math.max(0.001, math.sqrt(dx * dx + dy * dy));
      _vx1 += (dx / d) * 0.065;
      _vy1 += (dy / d) * 0.065;
      _cd1 = 28;
    } else if (player == 2 && _cd2 == 0) {
      final dx = _x1 - _x2;
      final dy = _y1 - _y2;
      final d = math.max(0.001, math.sqrt(dx * dx + dy * dy));
      _vx2 += (dx / d) * 0.065;
      _vy2 += (dy / d) * 0.065;
      _cd2 = 30;
    }
  }

  void _tick() {
    if (!mounted || _winner != null) return;
    if (_cd1 > 0) _cd1--;
    if (_cd2 > 0) _cd2--;

    if (widget.vsAi) {
      _aiTick++;
      if (_aiTick % 36 == 0) _dash(2);
    }

    _x1 += _vx1;
    _y1 += _vy1;
    _x2 += _vx2;
    _y2 += _vy2;
    _vx1 *= 0.93;
    _vy1 *= 0.93;
    _vx2 *= 0.93;
    _vy2 *= 0.93;

    // Collision
    final dx = _x2 - _x1;
    final dy = _y2 - _y1;
    final dist = math.sqrt(dx * dx + dy * dy);
    const minDist = 0.28;
    if (dist < minDist && dist > 0.0001) {
      final nx = dx / dist;
      final ny = dy / dist;
      final push = (minDist - dist) * 0.5;
      _x1 -= nx * push;
      _y1 -= ny * push;
      _x2 += nx * push;
      _y2 += ny * push;

      final v1n = _vx1 * nx + _vy1 * ny;
      final v2n = _vx2 * nx + _vy2 * ny;
      _vx1 += (v2n - v1n) * nx * 1.25;
      _vy1 += (v2n - v1n) * ny * 1.25;
      _vx2 += (v1n - v2n) * nx * 1.25;
      _vy2 += (v1n - v2n) * ny * 1.25;
    }

    if (math.sqrt(_x1 * _x1 + _y1 * _y1) > 0.88) {
      _s2++;
      if (_s2 >= 5) {
        _winner = widget.vsAi ? 'Победил ИИ!' : 'Победа Игрока 2!';
      } else {
        _resetRound();
      }
    } else if (math.sqrt(_x2 * _x2 + _y2 * _y2) > 0.88) {
      _s1++;
      if (_s1 >= 5) {
        _winner = 'Победа Игрока 1!';
      } else {
        _resetRound();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final status = _winner ?? 'Счёт: $_s2 (Верх)  :  $_s1 (Низ) · до 5';
    return Column(
      children: [
        _arcadePill(status, widget.accent, widget.onBg, widget.surface,
            onReset: _resetAll),
        if (!widget.vsAi)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton(
              onPressed: () => _dash(2),
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF5E73)),
              child: const Text('РЫВОК ВЕРХ'),
            ),
          ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CustomPaint(
                  painter: _SumoPainter(
                    x1: _x1, y1: _y1, x2: _x2, y2: _y2, accent: widget.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: FilledButton(
            onPressed: () => _dash(1),
            style: FilledButton.styleFrom(
              backgroundColor: widget.accent,
              minimumSize: const Size(200, 52),
            ),
            child: const Text('РЫВОК!', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}

class _SumoPainter extends CustomPainter {
  _SumoPainter({
    required this.x1, required this.y1,
    required this.x2, required this.y2,
    required this.accent,
  });

  final double x1, y1, x2, y2;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.45;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF1A1E29));
    canvas.drawCircle(
      c, r,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      Offset(c.dx + x2 * r, c.dy + y2 * r),
      r * 0.16,
      Paint()..color = const Color(0xFFFF5E73),
    );
    canvas.drawCircle(
      Offset(c.dx + x1 * r, c.dy + y1 * r),
      r * 0.16,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _SumoPainter old) => true;
}

// ─────────────────────────────────────────────────────────────────────────────
// 9. ДУЭЛЬ НА РЕАКЦИЮ (Reaction Duel — split screen, false start, AI + 2P)
// ─────────────────────────────────────────────────────────────────────────────

class ReactionDuelGame extends StatefulWidget {
  const ReactionDuelGame({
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
  State<ReactionDuelGame> createState() => _ReactionDuelGameState();
}

class _ReactionDuelGameState extends State<ReactionDuelGame> {
  final _rng = math.Random();
  Timer? _waitTimer;
  Timer? _aiTimer;
  String _state = 'idle'; // idle | wait | go | result
  int _s1 = 0, _s2 = 0;
  DateTime? _goTime;
  String _msg = 'Нажми, чтобы начать раунд';

  @override
  void dispose() {
    _waitTimer?.cancel();
    _aiTimer?.cancel();
    super.dispose();
  }

  void _startRound() {
    _waitTimer?.cancel();
    _aiTimer?.cancel();
    setState(() {
      _state = 'wait';
      _msg = 'Жди зелёного…';
    });
    _waitTimer = Timer(Duration(milliseconds: 1200 + _rng.nextInt(2600)), () {
      if (!mounted) return;
      _goTime = DateTime.now();
      setState(() {
        _state = 'go';
        _msg = 'ЖМИ!';
      });
      if (widget.vsAi) {
        _aiTimer = Timer(Duration(milliseconds: 240 + _rng.nextInt(240)), () {
          if (!mounted || _state != 'go') return;
          _score(2, 'ИИ быстрее!');
        });
      }
    });
  }

  void _tap(int player) {
    if (_state == 'idle' || _state == 'result') {
      _startRound();
      return;
    }
    if (_state == 'wait') {
      _waitTimer?.cancel();
      _aiTimer?.cancel();
      _score(player == 1 ? 2 : 1, 'Фальстарт Игрока $player!');
      return;
    }
    if (_state == 'go') {
      _aiTimer?.cancel();
      final ms = DateTime.now().difference(_goTime!).inMilliseconds;
      _score(player, 'Игрок $player: $ms мс!');
    }
  }

  void _score(int winner, String text) {
    if (winner == 1) {
      _s1++;
    } else {
      _s2++;
    }
    setState(() {
      _state = 'result';
      _msg = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = _state == 'go'
        ? const Color(0xFF16A34A)
        : _state == 'wait'
            ? const Color(0xFF7F1D1D)
            : widget.surface;

    return Column(
      children: [
        _arcadePill('Счёт: $_s2 (Верх)  :  $_s1 (Низ)', widget.accent, widget.onBg, widget.surface,
            onReset: () {
              _waitTimer?.cancel();
              _aiTimer?.cancel();
              setState(() {
                _s1 = 0;
                _s2 = 0;
                _state = 'idle';
                _msg = 'Нажми, чтобы начать раунд';
              });
            }),
        if (!widget.vsAi)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: GestureDetector(
                onTap: () => _tap(2),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                  ),
                  alignment: Alignment.center,
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: Text(
                      _msg,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: GestureDetector(
              onTap: () => _tap(1),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                alignment: Alignment.center,
                child: Text(
                  _msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
