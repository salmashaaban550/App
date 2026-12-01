import 'package:flutter/material.dart';
import 'theme.dart';

class Team {
  final String name, short;
  final Color c1, c2; // لونين الدرع (نصف يسار / نصف يمين)
  final bool darkText;
  const Team(this.name, this.short, this.c1, [Color? c2, this.darkText = false])
      : c2 = c2 ?? c1;
}

const teams = <Team>[
  Team('Liverpool', 'L', Color(0xFFC8102E)),
  Team('Chelsea', 'C', Color(0xFF034694)),
  Team('Arsenal', 'A', Color(0xFFEF0107)),
  Team('Man City', 'MC', Color(0xFF6CABDD), null, true),
  Team('Man United', 'MU', Color(0xFFDA291C)),
  Team('Tottenham', 'T', Color(0xFFFFFFFF), Color(0xFFC9C6E3), true),
  Team('Bayern Munich', 'BM', Color(0xFFDC052D), Color(0xFF0066B2)),
  Team('Dortmund', 'D', Color(0xFFFDE100), Color(0xFF1A1A1A)),
  Team('Barcelona', 'FCB', Color(0xFFA50044), Color(0xFF004D98)),
  Team('Real Madrid', 'RM', Color(0xFFFFFFFF), Color(0xFFFEBE10), true),
];

/// ألوان احتياطية للفرق اللي مش في القايمة الثابتة
const _fallbackColors = <Color>[
  Color(0xFF7C3AED),
  Color(0xFF0EA5E9),
  Color(0xFF10B981),
  Color(0xFFF59E0B),
  Color(0xFFEF4444),
  Color(0xFFEC4899),
  Color(0xFF6366F1),
  Color(0xFF14B8A6),
];

/// بيرجّع الفريق من القايمة، ولو مش موجود بيعمل فريق احتياطي
/// (أول حرفين من الاسم + لون ثابت مشتق من الاسم)
Team teamByName(String n) {
  for (final t in teams) {
    if (t.name == n) return t;
  }
  final clean = n.trim();
  if (clean.isEmpty) return Team(n, '?', _fallbackColors[0]);

  final words = clean.split(RegExp(r'\s+'));
  final short = words.length > 1
      ? (words[0][0] + words[1][0]).toUpperCase()
      : clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase();
  final hash = clean.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) & 0x7fffffff);
  return Team(n, short, _fallbackColors[hash % _fallbackColors.length]);
}

class _ShieldPainter extends CustomPainter {
  final Team team;
  _ShieldPainter(this.team);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo(0, h * 0.08)
      ..quadraticBezierTo(w * 0.5, -h * 0.04, w, h * 0.08)
      ..lineTo(w, h * 0.55)
      ..quadraticBezierTo(w, h * 0.85, w * 0.5, h)
      ..quadraticBezierTo(0, h * 0.85, 0, h * 0.55)
      ..close();
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(Rect.fromLTWH(0, 0, w / 2, h), Paint()..color = team.c1);
    canvas.drawRect(Rect.fromLTWH(w / 2, 0, w / 2, h), Paint()..color = team.c2);
    canvas.restore();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.07
        ..color = Colors.white.withOpacity(0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter old) => old.team != team;
}

/// شارة الفريق: درع مرسوم بالكود + حروف الفريق
class TeamBadge extends StatelessWidget {
  final Team team;
  final double size;
  const TeamBadge(this.team, {super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final k = size / 34;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(size: Size(24 * k, 30 * k), painter: _ShieldPainter(team)),
        Text(
          team.short,
          style: AppText.inter(10 * k, FontWeight.w700,
              color: team.darkText ? const Color(0xFF111111) : Colors.white),
        ),
      ]),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const CircleIconButton({super.key, required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.35), width: 1),
      ),
      child: Icon(icon, size: 22, color: Colors.white),
    ),
  );
}

class TrophyIcon extends StatelessWidget {
  const TrophyIcon({super.key});
  @override
  Widget build(BuildContext context) =>
      const Icon(Icons.emoji_events, size: 22, color: Color(0xFFF5B73B));
}

/// الـ Dropdown (League / Home / Away)
class SelectorField extends StatelessWidget {
  final Widget leading;
  final String label, value;
  final bool selected;
  final VoidCallback onTap;
  const SelectorField({
    super.key,
    required this.leading,
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: AppColors.border,
            shape: BoxShape.circle,
          ),
          child: Center(child: leading),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppText.inter(12, FontWeight.w400, color: AppColors.muted)),
              const SizedBox(height: 2),
              Text(value,
                  style: AppText.inter(15, FontWeight.w600,
                      color: selected ? Colors.white : AppColors.muted, h: 1.0)),
            ],
          ),
        ),
        const Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.muted),
      ]),
    ),
  );
}

class MatchCard extends StatelessWidget {
  final Team home, away;
  const MatchCard({super.key, required this.home, required this.away});

  @override
  Widget build(BuildContext context) => Container(
    width: 156,
    height: 92,
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TeamBadge(home),
        const SizedBox(width: 10),
        Text('vs', style: AppText.inter(12, FontWeight.w400, color: AppColors.muted)),
        const SizedBox(width: 10),
        TeamBadge(away),
      ]),
      const SizedBox(height: 6),
      SizedBox(
        width: 146,
        child: Text('${home.name} – ${away.name}',
            textAlign: TextAlign.center, style: AppText.inter(12, FontWeight.w400)),
      ),
    ]),
  );
}

class AppBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int>? onChanged;
  const AppBottomNav({super.key, this.index = 0, this.onChanged});

  static const _items = [
    ('Home', Icons.home_outlined),
    ('Stats', Icons.bar_chart),
    ('Favorites', Icons.star_border),
    ('Profile', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 11),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      border: Border.all(color: AppColors.navBorder, width: 0.86),
    ),
    child: SafeArea(
      top: false,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_items.length, (i) {
          final active = i == index;
          final c = active ? AppColors.primaryLight : AppColors.textSecondary;
          return GestureDetector(
            onTap: () => onChanged?.call(i),
            child: SizedBox(
              width: 80,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.6, bottom: 6.9),
                child: Column(children: [
                  Icon(_items[i].$2, size: 21, color: c),
                  const SizedBox(height: 3.4),
                  Text(_items[i].$1, style: AppText.inter(10.3, FontWeight.w500, color: c)),
                  const SizedBox(height: 3.4),
                  Container(
                    width: 34.5,
                    height: 2.6,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(1.7),
                    ),
                  ),
                ]),
              ),
            ),
          );
        }),
      ),
    ),
  );
}

/// خلفية بنفسجية بدل صور الـ Hero (تدرج + كورة باهتة)
class PurpleBackdrop extends StatelessWidget {
  final Widget child;
  const PurpleBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFF3B1A78), Color(0xFF1A0F3A), AppColors.bg],
      ),
    ),
    child: Stack(fit: StackFit.expand, children: [
      Positioned(
        right: -40,
        top: 40,
        child: Icon(Icons.sports_soccer,
            size: 220, color: Colors.white.withOpacity(0.06)),
      ),
      child,
    ]),
  );
}