import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';
import 'home_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // صورة الخلفية
          Image.asset(
            'assets/images/splash_bg.png',
            fit: BoxFit.cover,
          ),

          // طبقة تغميق عشان النص يبان (اختياري)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.35),
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.6),
                ],
              ),
            ),
          ),

          // المحتوى
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(30, 25, 30, 48),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Football', style: AppText.inter(47, FontWeight.w700, italic: true)),
                Text('Predictor',
                    style: AppText.inter(47, FontWeight.w700,
                        italic: true, color: AppColors.primaryLight)),
                const Spacer(),
                Center(
                  child: Text('Get smart predictions\nfor your favorite matches',
                      textAlign: TextAlign.center,
                      style: AppText.inter(19.4, FontWeight.w400, color: AppColors.muted)),
                ),
                const SizedBox(height: 40),
                GestureDetector(
                  onTap: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const HomeScreen())),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 19.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                          colors: [Color(0xFF6401C3), Color(0xFF9F95C7)]),
                    ),
                    child: Row(children: [
                      const Icon(Icons.auto_awesome, size: 19, color: Colors.white),
                      Expanded(
                        child: Text('Start',
                            textAlign: TextAlign.center,
                            style: AppText.inter(14.6, FontWeight.w600)),
                      ),
                      const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}