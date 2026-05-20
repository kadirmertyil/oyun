import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/tutorial_service.dart';
import '../widgets/animated_button.dart';
import 'home_screen.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});
  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _step = 0;

  static final _steps = [
    _Step(
      icon: Icons.grid_view_rounded,
      title: 'Hoş Geldin!',
      body: 'BlockBlast Mania\'ya hoş geldin. Burada bloklar yerleştirip sıraları temizleyeceksin.',
    ),
    _Step(
      icon: Icons.touch_app_rounded,
      title: 'Sürükle & Bırak',
      body: 'Aşağıdaki tepsiden parçaları tahta üzerine sürükle. Üst üste binmemeli ve tahtadan taşmamalı.',
    ),
    _Step(
      icon: Icons.flash_on_rounded,
      title: 'Sıra & Sütun Temizle',
      body: 'Bir sıra veya sütun tamamen dolduğunda otomatik temizlenir, skor kazanırsın.',
    ),
    _Step(
      icon: Icons.bolt_rounded,
      title: 'Combo Yap',
      body: 'Üst üste yapılan temizlikler combo verir. Combo arttıkça skor çarpanı artar!',
    ),
    _Step(
      icon: Icons.shopping_bag_rounded,
      title: 'Coin & Mağaza',
      body: 'Coin biriktir, güç eklentileri ve skinler satın al. Günlük ödülleri kaçırma!',
    ),
    _Step(
      icon: Icons.terrain_rounded,
      title: 'Macera, Boss, Battle Pass',
      body: '200 macera bölümü, devasa boss savaşları ve sezonluk Battle Pass seni bekliyor!',
    ),
  ];

  void _next() async {
    if (_step < _steps.length - 1) {
      setState(() => _step += 1);
    } else {
      await context.read<TutorialService>().markCompleted();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _steps[_step];
    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundGradient,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_steps.length, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _step ? 28 : 10, height: 8,
                    decoration: BoxDecoration(
                      color: i == _step ? AppColors.accent : AppColors.panelLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Column(
                        key: ValueKey(_step),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 140, height: 140,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.accent, AppColors.accent2]),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.5), blurRadius: 40)],
                            ),
                            child: Icon(s.icon, size: 72, color: Colors.white),
                          ),
                          const SizedBox(height: 30),
                          Text(s.title, style: const TextStyle(
                            color: AppColors.textHi, fontSize: 28, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 14),
                          Text(s.body, textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.textMed, fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    if (_step > 0)
                      Expanded(
                        child: AnimatedButton(
                          color: AppColors.panel,
                          shadow: false,
                          onTap: () => setState(() => _step -= 1),
                          child: const Text('Geri', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    if (_step > 0) const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AnimatedButton(
                        height: 56,
                        onTap: _next,
                        child: Text(
                          _step == _steps.length - 1 ? 'BAŞLA' : 'İLERİ',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final String title, body;
  _Step({required this.icon, required this.title, required this.body});
}
