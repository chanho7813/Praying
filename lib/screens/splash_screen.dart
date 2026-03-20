/// splash_screen.dart
///
/// 역할: 앱 시작 시 2초간 로고를 표시한 뒤 MainPage로 전환하는 스플래시 화면
/// 주요 클래스: SplashScreen (StatefulWidget)
/// 연관 파일: lib/main.dart (MainPage 정의 및 초기 라우트 설정)
import 'package:flutter/material.dart';
import '../main.dart';

/// [SplashScreen]
///
/// 역할: 앱 초기 로딩 화면. Praying 로고 텍스트를 중앙에 표시하고
///       2초 후 MainPage로 pushReplacement 전환한다.
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToMain();
  }

  /// [_navigateToMain]
  ///
  /// 역할: 2초 지연 후 MainPage로 화면을 교체한다.
  void _navigateToMain() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.volunteer_activism_rounded,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Praying',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.primary,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
