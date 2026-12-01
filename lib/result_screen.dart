import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';
import 'api_service.dart';

class ResultScreen extends StatelessWidget {
  final Team home, away;
  final Prediction prediction;
  const ResultScreen({
    super.key,
    required this.home,
    required this.away,
    required this.prediction,
  });

  /// بيحوّل الاحتمالات (0.64) لنسب صحيحة مجموعها 100 بالظبط
  static List<int> _percentages(Prediction p) {
    final raw = [p.homeWin, p.draw, p.awayWin].map((e) => e * 100).toList();
    final r = raw.map((e) => e.round()).toList();
    final diff = 100 - r.reduce((a, b) => a + b);
    if (diff != 0) {
      var maxIdx = 0;
      for (var i = 1; i < raw.length; i++) {
        if (raw[i] > raw[maxIdx]) maxIdx = i;
      }
      r[maxIdx] += diff;
    }
    return r;
  }

  @override
  Widget build(BuildContext context) {
    final pcts = _percentages(prediction);
    final homePct = pcts[0], drawPct = pcts[1], awayPct = pcts[2];

    final result = prediction.prediction.toLowerCase();
    final isDraw = result.contains('draw');
    final winner = result.contains('away') ? away : home;

    final titleText = isDraw ? 'Draw' : winner.name;
    final subText = isDraw
        ? 'A draw is the most likely result!'
        : '${winner.name} is more likely to win!';
    final insightText = isDraw
        ? 'This match is most likely to end in a draw.'
        : '${winner.name} has a higher chance of winning this match.';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            height: 276,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF33145C), AppColors.bg],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      CircleIconButton(
                          icon: Icons.arrow_back,
                          onTap: () => Navigator.pop(context)),
                      const CircleIconButton(icon: Icons.ios_share),
                    ]),
                  ),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    _BigTeam(home),
                    Text('VS', style: AppText.inter(34, FontWeight.w700, italic: true)),
                    _BigTeam(away),
                  ]),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(children: [
              // كارت النتيجة الرئيسي + الكاس نصه جوه ونصه برا
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    height: 156,
                    width: double.infinity,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(top: 60),
                    clipBehavior: Clip.hardEdge, // الجمل تطلع من حدود الكارت
                    decoration: BoxDecoration(
                      color: const Color(0xFF14111C),
                      borderRadius: BorderRadius.circular(AppRadius.sheet),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      // من فوق
                      _Enter(
                        from: const Offset(0, -100),
                        child: Text('Prediction Result',
                            style: AppText.inter(12, FontWeight.w600, color: AppColors.textSecondary)),
                      ),
                      const SizedBox(height: 8),
                      // من الشمال
                      _Enter(
                        from: const Offset(-320, 0),
                        child: Text(titleText,
                            textAlign: TextAlign.center,
                            style: AppText.inter(22, FontWeight.w800, italic: true)),
                      ),
                      const SizedBox(height: 4),
                      // من اليمين
                      _Enter(
                        from: const Offset(320, 0),
                        child: Text(subText, style: AppText.inter(13, FontWeight.w400)),
                      ),
                    ]),
                  ),
                  // الكاس من تحت
                  Positioned(
                    top: -60,
                    child: _Enter(
                      from: const Offset(0, 200),
                      child: const _AnimatedTrophy(size: 120),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ResultRow(
                  icon: TeamBadge(home), name: home.name, pct: homePct, fill: AppColors.primary),
              const SizedBox(height: 10),
              _ResultRow(
                  icon: Text('=', style: AppText.inter(19, FontWeight.w700)),
                  name: 'Draw',
                  pct: drawPct,
                  fill: AppColors.muted),
              const SizedBox(height: 10),
              _ResultRow(
                  icon: TeamBadge(away), name: away.name, pct: awayPct, fill: AppColors.primary),
              const SizedBox(height: 12),
              _InsightCard(text: insightText),
              const SizedBox(height: 24),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _AnimatedTrophy extends StatefulWidget {
  final double size;
  const _AnimatedTrophy({this.size = 120});

  @override
  State<_AnimatedTrophy> createState() => _AnimatedTrophyState();
}

class _AnimatedTrophyState extends State<_AnimatedTrophy>
    with SingleTickerProviderStateMixin {
  static const _turns = 2; // عدد اللفّات في كل دورة
  static const _spinPart = 0.4; // نسبة وقت اللف من الدورة (الباقي وقوف)

  // الدورة كاملة: لف سريع ثم وقوف ثم يلف تاني
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat();

  late final Animation<double> _spin = CurvedAnimation(
    parent: _c,
    curve: const Interval(0.0, _spinPart, curve: Curves.easeInOutCubic),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _spin,
    builder: (_, child) {
      final v = _spin.value; // 0 → 1 وقت اللف، وبعدين يثبت على 1 وقت الوقوف
      return Transform.translate(
        offset: Offset(0, -10 * math.sin(math.pi * v)), // نطّة خفيفة أثناء اللف
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002) // عمق بسيط
            ..rotateY(v * 2 * math.pi * _turns),
          child: child,
        ),
      );
    },
    child: Image.asset(
      'assets/images/trophy.png',
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
    ),
  );
}

// بيشغّل حركة دخول مرة واحدة من الاتجاه المحدد لمكانه الأصلي
// كل العناصر بنفس المدة فبتطلع كلها مع بعض في نفس اللحظة
class _Enter extends StatelessWidget {
  final Offset from;
  final Widget child;
  const _Enter({required this.from, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.0, end: 1.0),
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOutCubic,
    child: child,
    builder: (_, v, c) => Opacity(
      opacity: v.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(from.dx * (1 - v), from.dy * (1 - v)),
        child: c,
      ),
    ),
  );
}

class _BigTeam extends StatelessWidget {
  final Team team;
  const _BigTeam(this.team);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    child: Column(children: [
      Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: TeamBadge(team, size: 84 * 34 / 54), // الدرع 44x55 في التصميم
      ),
      const SizedBox(height: 10),
      Text(team.name,
          textAlign: TextAlign.center, style: AppText.inter(17, FontWeight.w600)),
    ]),
  );
}

class _ResultRow extends StatelessWidget {
  final Widget icon;
  final String name;
  final int pct;
  final Color fill;
  const _ResultRow(
      {required this.icon, required this.name, required this.pct, required this.fill});

  @override
  Widget build(BuildContext context) => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(children: [
      Container(
        width: 41,
        height: 41,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.outcomeBg,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary),
        ),
        child: icon,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: AppText.inter(14, FontWeight.w400)),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: pct / 100,
                minHeight: 7,
                backgroundColor: AppColors.track,
                valueColor: AlwaysStoppedAnimation(fill),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Text('$pct%', style: AppText.inter(28, FontWeight.w700)),
    ]),
  );
}

class _InsightCard extends StatelessWidget {
  final String text;
  const _InsightCard({required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
    decoration: BoxDecoration(
      color: AppColors.insightBg,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(children: [
      const Text('💡', style: TextStyle(fontSize: 23)),
      const SizedBox(width: 13),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Match Insight',
                style: AppText.inter(17, FontWeight.w600, color: AppColors.primaryLight)),
            const Icon(Icons.trending_up, size: 16, color: AppColors.primaryLight),
          ]),
          const SizedBox(height: 3),
          Text(text, style: AppText.inter(14, FontWeight.w400)),
        ]),
      ),
    ]),
  );
}