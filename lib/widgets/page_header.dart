/// page_header.dart
///
/// 역할: 앱 내 각 탭 페이지 상단에 공통으로 사용되는 헤더 위젯.
///       좌측에 큰 제목과 부제목, 우측에 아이콘 컨테이너를 배치한다.
/// 주요 클래스: PageHeader (StatelessWidget)
/// 연관 파일: lib/themes/ui_colors.dart
import 'package:flutter/material.dart';
import '../themes/ui_colors.dart';

/// PageHeader
///
/// 역할: 페이지 상단 헤더를 렌더링한다.
class PageHeader extends StatelessWidget {
  /// 페이지 제목 텍스트
  final String title;

  /// 페이지 부제목 텍스트
  final String subtitle;

  /// 우측 아이콘
  final IconData icon;

  /// null이면 Theme의 primaryColor 사용
  final Color? titleColor;

  /// 헤더 하단 여백 (기본값 28px)
  final double bottomPadding;

  const PageHeader({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.titleColor,
    this.bottomPadding = 28,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;

    return Padding(
      padding: EdgeInsets.only(top: 12, bottom: bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
                      color: titleColor ?? uiColors.pageTitle,
                      letterSpacing: -0.5,
                    ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: uiColors.iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: uiColors.pageHeaderIconColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: uiColors.pageSubtitle,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
