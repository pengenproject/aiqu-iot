import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../dashboard/dashboard_screen.dart';

// ── Data tiap slide ───────────────────────────────────────────
class _SlideData {
  final String title;
  final String titleBold;
  final String imagePath;   // assets/images/...
  final String desc;
  final String descBold;
  final bool fullBlue;      // true = full biru (slide 3)

  const _SlideData({
    required this.title,
    this.titleBold = '',
    required this.imagePath,
    required this.desc,
    this.descBold = '',
    this.fullBlue = false,
  });
}

const _slides = [
  _SlideData(
    title: 'Welcome To AIQU',
    imagePath: 'assets/images/tutor1.png',
    desc: 'Helping you to monitoring\nclean air for ',
    descBold: 'healthy living',
  ),
  _SlideData(
    title: 'Have You Ever Considered\nThe Air Quality Of Your Room?',
    imagePath: 'assets/images/tutor2.png',
    desc: 'Clean air improves sleep, focus,\nand protects against respiratory diseases.',
  ),
  _SlideData(
    title: 'Lets Monitor and Improve The Air\nQuality Of Room In One Hand With ',
    titleBold: 'AIQU',
    imagePath: 'assets/images/tutor3.png',
    desc: 'Pay attention to the air you breathe every day. ',
    descBold: 'AIQU always ready to help.',
    fullBlue: true,
  ),
];

// ── IntroScreen ───────────────────────────────────────────────
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _ctrl = PageController();
  int _current = 0;

  void _goToDashboard() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const DashboardScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  void _next() {
    if (_current < _slides.length - 1) {
      _ctrl.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut);
    } else {
      _goToDashboard();
    }
  }

  void _prev() {
    if (_current > 0) {
      _ctrl.previousPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFirst = _current == 0;
    final bool isLast  = _current == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // PageView
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: _slides.length,
            itemBuilder: (_, i) => _SlidePage(data: _slides[i]),
          ),

          // Skip button
          if (!isLast)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 20,
              child: TextButton(
                onPressed: _goToDashboard,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          // Navigator bawah
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.of(context).padding.bottom + 36,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tombol Start (slide terakhir)
                if (isLast) ...[
                  GestureDetector(
                    onTap: _goToDashboard,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 44, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Start',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // < dot dot dot >
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ArrowBtn(
                      icon: Icons.chevron_left_rounded,
                      onTap: isFirst ? null : _prev,
                      isLast: isLast,
                    ),
                    const SizedBox(width: 20),
                    _DotRow(count: _slides.length, current: _current, isLast: isLast),
                    const SizedBox(width: 20),
                    _ArrowBtn(
                      icon: Icons.chevron_right_rounded,
                      onTap: isLast ? null : _next,  // ← null = disabled di slide terakhir
                      isLast: isLast,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Satu slide ────────────────────────────────────────────────
class _SlidePage extends StatelessWidget {
  final _SlideData data;
  const _SlidePage({required this.data});

  @override
  Widget build(BuildContext context) {
    return data.fullBlue ? _buildFullBlue(context) : _buildHalfHalf(context);
  }

  // Slide 1 & 2: putih atas + biru bawah
  Widget _buildHalfHalf(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 67,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 52),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Image.asset(
                      data.imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.image_not_supported,
                            size: 80, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 33,
          child: Container(
            width: double.infinity,
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(36, 32, 36, 100),
            child: Center(
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, height: 1.6),
                  children: [
                    TextSpan(text: data.desc),
                    if (data.descBold.isNotEmpty)
                      TextSpan(
                        text: data.descBold,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Slide 3: full biru
  Widget _buildFullBlue(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 48),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(text: data.title),
                    if (data.titleBold.isNotEmpty)
                      TextSpan(
                        text: data.titleBold,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
              Image.asset(
                data.imagePath,
                width: 240,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'AIQU',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 52,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 6,
                    ),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.6),
                  children: [
                    TextSpan(text: data.desc),
                    if (data.descBold.isNotEmpty)
                      TextSpan(
                        text: data.descBold,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 180),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Dot indicator ─────────────────────────────────────────────
class _DotRow extends StatelessWidget {
  final int count;
  final int current;
  final bool isLast;
  const _DotRow(
      {required this.count, required this.current, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final bool active = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 10,
          height: 4,
          decoration: BoxDecoration(
            color: active
                ? Colors.white
                : Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

// ── Tombol panah ──────────────────────────────────────────────
class _ArrowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isLast;
  const _ArrowBtn(
      {required this.icon, required this.onTap, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: onTap == null ? 0.25 : 1.0,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.2),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
