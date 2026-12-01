import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';
import 'selection_sheet.dart';
import 'result_screen.dart';
import 'api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> _leagues = [];
  List<String> _teams = [];
  bool _loadingLeagues = false;
  bool _loadingTeams = false;
  bool _predicting = false;

  String? league, home, away;

  bool get canPredict =>
      league != null && home != null && away != null && home != away;

  @override
  void initState() {
    super.initState();
    _loadLeagues();
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _loadLeagues() async {
    setState(() => _loadingLeagues = true);
    try {
      final l = await ApiService.getLeagues();
      if (!mounted) return;
      setState(() => _leagues = l);
    } catch (e) {
      _showError('تعذر تحميل الدوريات، تأكدي من الاتصال بالإنترنت');
    } finally {
      if (mounted) setState(() => _loadingLeagues = false);
    }
  }

  Future<void> _loadTeams(String l) async {
    setState(() {
      _loadingTeams = true;
      _teams = [];
    });
    try {
      final t = await ApiService.getTeams(l);
      if (!mounted || league != l) return;
      setState(() => _teams = t);
    } catch (e) {
      _showError('تعذر تحميل الفرق');
    } finally {
      if (mounted && league == l) setState(() => _loadingTeams = false);
    }
  }

  Future<void> _pickLeague() async {
    if (_leagues.isEmpty) {
      if (!_loadingLeagues) _loadLeagues();
      _showError('جاري تحميل الدوريات...');
      return;
    }
    final r = await showSelectionSheet(
      context,
      title: 'Select league',
      options: _leagues,
      leadingBuilder: (_) => const TrophyIcon(),
    );
    if (r != null && r != league) {
      setState(() {
        league = r;
        home = null;
        away = null;
      });
      _loadTeams(r);
    }
  }

  Future<void> _pickTeam(bool isHome) async {
    if (league == null) {
      _showError('اختاري الدوري الأول');
      return;
    }
    if (_loadingTeams || _teams.isEmpty) {
      _showError('جاري تحميل الفرق...');
      return;
    }
    final other = isHome ? away : home; // الفريق المختار في الخانة التانية
    final r = await showSelectionSheet(
      context,
      title: isHome ? 'Select home team' : 'Select away team',
      options: _teams.where((n) => n != other).toList(),
      leadingBuilder: (n) => TeamBadge(teamByName(n)),
    );
    if (r != null) setState(() => isHome ? home = r : away = r);
  }

  Future<void> _selectMatch(String l, String h, String a) async {
    setState(() {
      league = l;
      home = null;
      away = null;
    });
    await _loadTeams(l);
    if (!mounted || league != l) return;
    if (_teams.contains(h) && _teams.contains(a)) {
      setState(() {
        home = h;
        away = a;
      });
    }
  }

  Future<void> _predict() async {
    if (!canPredict || _predicting) return;
    setState(() => _predicting = true);
    try {
      final p = await ApiService.predict(
        league: league!,
        home: home!,
        away: away!,
      );
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ResultScreen(
          home: teamByName(home!),
          away: teamByName(away!),
          prediction: p,
        ),
      ));
    } catch (e) {
      _showError('حصلت مشكلة في التوقع، حاولي تاني');
    } finally {
      if (mounted) setState(() => _predicting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(children: [
        const _Hero(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SelectorField(
                leading: const TrophyIcon(),
                label: 'League',
                value: league ?? (_loadingLeagues ? 'Loading...' : 'Select league'),
                selected: league != null,
                onTap: _pickLeague,
              ),
              const SizedBox(height: 10),
              SelectorField(
                leading: home != null
                    ? TeamBadge(teamByName(home!))
                    : const Icon(Icons.shield_outlined, size: 20, color: AppColors.muted),
                label: 'Home Team',
                value: home ?? (_loadingTeams ? 'Loading teams...' : 'Select home team'),
                selected: home != null,
                onTap: () => _pickTeam(true),
              ),
              const SizedBox(height: 10),
              SelectorField(
                leading: away != null
                    ? TeamBadge(teamByName(away!))
                    : const Icon(Icons.shield_outlined, size: 20, color: AppColors.muted),
                label: 'Away Team',
                value: away ?? (_loadingTeams ? 'Loading teams...' : 'Select away team'),
                selected: away != null,
                onTap: () => _pickTeam(false),
              ),
              const SizedBox(height: 12),
              _PredictButton(
                enabled: canPredict && !_predicting,
                loading: _predicting,
                onTap: _predict,
              ),
              const SizedBox(height: 12),
              Text('Popular Matches', style: AppText.inter(17, FontWeight.w600, h: 1.0)),
              const SizedBox(height: 10),
              SizedBox(
                height: 92,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _selectMatch('Premier League', 'Liverpool', 'Chelsea'),
                    child: MatchCard(home: teamByName('Liverpool'), away: teamByName('Chelsea')),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _selectMatch('La Liga', 'Barcelona', 'Real Madrid'),
                    child: MatchCard(home: teamByName('Barcelona'), away: teamByName('Real Madrid')),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _selectMatch('Bundesliga', 'Bayern Munich', 'Dortmund'),
                    child: MatchCard(home: teamByName('Bayern Munich'), away: teamByName('Dortmund')),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        const AppBottomNav(),
      ]),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 334,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/hero.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.0),
                  Colors.black.withOpacity(0.15),
                  AppColors.bg,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(
                  width: 39,
                  height: 39,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    gradient: const LinearGradient(
                        colors: [Color(0xFF5C14CC), Color(0xFFA68ADE)]),
                  ),
                  child: Text('P', style: AppText.inter(22, FontWeight.w600)),
                ),
                Container(
                  width: 39,
                  height: 39,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.35),
                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                  ),
                  child: const Icon(
                    Icons.settings,
                    size: 20,
                    color: Colors.white,
                  ),
                ),              ]),
              const SizedBox(height: 51),
              Text('Football', style: AppText.inter(34, FontWeight.w700, italic: true)),
              Text('Predictor',
                  style: AppText.inter(34, FontWeight.w700,
                      italic: true, color: AppColors.primaryLight)),
              const SizedBox(height: 18),
              Text('Get smart predictions\nfor your favorite matches',
                  style: AppText.inter(14, FontWeight.w400, color: AppColors.muted)),
            ]),
          ),
        ),
      ],
    ),
  );
}

class _PredictButton extends StatelessWidget {
  final bool enabled;
  final bool loading;
  final VoidCallback onTap;
  const _PredictButton({
    required this.enabled,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = (enabled || loading) ? Colors.white : AppColors.muted;
    final active = enabled || loading;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          color: active ? null : AppColors.border,
          gradient: active
              ? const LinearGradient(colors: [Color(0xFF6401C3), Color(0xFF9F95C7)])
              : null,
        ),
        child: loading
            ? const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
          ),
        )
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.auto_awesome, size: 17, color: c),
          const SizedBox(width: 6),
          Text('Predict', style: AppText.inter(17, FontWeight.w600, color: c)),
          const SizedBox(width: 6),
          Icon(Icons.arrow_forward, size: 19, color: c),
        ]),
      ),
    );
  }
}