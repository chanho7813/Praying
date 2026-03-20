/// settings_page.dart
///
/// 역할: 앱 전체 설정(언어·테마)을 변경하는 설정 페이지.
/// 주요 클래스: SettingsPage, _SettingsPageState, _ThemeSelectorDialog, _LanguageSelectorDialog
/// 연관 파일: main.dart (dataService, themeNotifier, languageNotifier),
///            themes/color_themes.dart (AppColorThemes),
///            l10n/app_strings.dart (S — 다국어 문자열)
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../themes/color_themes.dart';
import '../themes/ui_colors.dart';
import '../main.dart';
import '../l10n/app_strings.dart';
import '../widgets/page_header.dart';

/// SettingsPage
///
/// 역할: 앱 설정 화면의 StatefulWidget.
///       언어·테마 설정 항목과 버전 정보를 표시한다.
class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // 현재 적용 중인 테마 이름
  String _currentTheme = 'white';
  // 현재 적용 중인 언어 코드
  String _currentLanguage = 'ko';
  // 앱 버전 표시 문자열
  String _versionDisplay = '';

  @override
  void initState() {
    super.initState();
    _currentTheme = dataService.getCurrentTheme();
    _currentLanguage = dataService.getLanguage();
    _loadVersionInfo();
  }

  /// _loadVersionInfo
  ///
  /// 역할: package_info_plus에서 앱 버전과 빌드 번호를 읽어 표시 문자열을 생성한다.
  Future<void> _loadVersionInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _versionDisplay = '${info.version} (${info.buildNumber})');
  }

  /// _showLanguageSelector
  ///
  /// 역할: 언어 선택 다이얼로그를 열고 결과를 저장한다.
  Future<void> _showLanguageSelector() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => _LanguageSelectorDialog(currentLanguage: _currentLanguage),
    );

    if (selected != null && selected != _currentLanguage) {
      await dataService.setLanguage(selected);
      languageNotifier.value = selected;
      setState(() => _currentLanguage = selected);
    }
  }

  /// _showThemeSelector
  ///
  /// 역할: 테마 선택 다이얼로그를 열고 결과를 저장한다.
  Future<void> _showThemeSelector() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => _ThemeSelectorDialog(currentTheme: _currentTheme),
    );

    if (selected != null && selected != _currentTheme) {
      await dataService.setTheme(selected);
      final newTheme = AppColorThemes.getByName(selected) ?? AppColorThemes.white;
      themeNotifier.value = newTheme;
      setState(() => _currentTheme = selected);
    }
  }

  /// _getThemeDisplayName
  ///
  /// 역할: 테마 이름을 현재 언어에 맞는 표시 이름으로 변환한다.
  String _getThemeDisplayName(String themeName) {
    final theme = AppColorThemes.getByName(themeName);
    if (theme == null) return S.selectTheme;
    return languageNotifier.value == 'en' ? theme.descriptionEn : theme.description;
  }

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // [페이지 헤더]
          PageHeader(
            title: S.settingsTitle,
            subtitle: S.settingsSubtitle,
            icon: Icons.tune_rounded,
          ),

          // [설정 섹션]
          Text(
            S.appSettings,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
          ),
          const SizedBox(height: 12),

          // [언어 설정]
          _buildSettingsTile(
            uiColors: uiColors,
            primaryColor: primaryColor,
            icon: Icons.language,
            title: S.language,
            subtitle: S.languageCurrent,
            onTap: _showLanguageSelector,
          ),
          const SizedBox(height: 12),

          // [테마 설정]
          _buildSettingsTile(
            uiColors: uiColors,
            primaryColor: primaryColor,
            icon: Icons.palette,
            title: S.theme,
            subtitle: _getThemeDisplayName(_currentTheme),
            onTap: _showThemeSelector,
          ),
          const SizedBox(height: 36),

          // [정보 섹션]
          Text(
            S.info,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
          ),
          const SizedBox(height: 12),

          // [버전 정보]
          Container(
            decoration: BoxDecoration(
              color: uiColors.cardBackground,
              borderRadius: BorderRadius.circular(20),
              boxShadow: uiColors.cardShadows,
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: uiColors.iconBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info_outline, color: primaryColor),
              ),
              title: Text(S.version),
              subtitle: Text(_versionDisplay),
            ),
          ),
        ],
      ),
    );
  }

  /// _buildSettingsTile
  ///
  /// 역할: 설정 항목 ListTile을 공통 스타일로 생성한다.
  Widget _buildSettingsTile({
    required UIColors uiColors,
    required Color primaryColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: uiColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: uiColors.cardShadows,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: uiColors.iconBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: primaryColor),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.chevron_right, color: uiColors.listTileTrailingIcon),
        onTap: onTap,
      ),
    );
  }
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// 테마 선택 다이얼로그
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class _ThemeSelectorDialog extends StatelessWidget {
  final String currentTheme;

  const _ThemeSelectorDialog({required this.currentTheme});

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: uiColors.iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.palette, size: 24, color: uiColors.pageHeaderIconColor),
                ),
                const SizedBox(width: 12),
                Text(
                  S.selectTheme,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              S.selectThemeHint,
              style: TextStyle(fontSize: 14, color: uiColors.chipText),
            ),
            const SizedBox(height: 24),
            ...AppColorThemes.all.map((theme) => _buildThemeOption(context, theme, theme.name == currentTheme)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(S.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(BuildContext context, AppColorTheme theme, bool isSelected) {
    final uiColors = context.uiColors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.pop(context, theme.name),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? theme.primary.withValues(alpha: 0.08) : UIColors.grey100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? uiColors.selectedThemeBorder : uiColors.unselectedThemeBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // [색상 미리보기]
              Row(
                children: [
                  _colorCircle(context, theme.primary),
                  const SizedBox(width: 6),
                  _colorCircle(context, theme.accent),
                  const SizedBox(width: 6),
                  _colorCircle(context, theme.secondary),
                ],
              ),
              const SizedBox(width: 16),
              // [테마 이름]
              Expanded(
                child: Text(
                  languageNotifier.value == 'en' ? theme.descriptionEn : theme.description,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? theme.primary : Colors.black87,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: theme.primary, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorCircle(BuildContext context, Color color) {
    final borderColor = color.computeLuminance() > 0.8 ? UIColors.grey300 : UIColors.white;
    final uiColors = context.uiColors;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: uiColors.circleShadows,
      ),
    );
  }
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// 언어 선택 다이얼로그
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class _LanguageSelectorDialog extends StatelessWidget {
  final String currentLanguage;

  const _LanguageSelectorDialog({required this.currentLanguage});

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final languages = [
      {'id': 'ko', 'label': '한국어', 'sub': 'Korean'},
      {'id': 'en', 'label': 'English', 'sub': '영어'},
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: uiColors.iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.language, size: 24, color: uiColors.pageHeaderIconColor),
                ),
                const SizedBox(width: 12),
                Text(
                  S.language,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ...languages.map((lang) {
              final isSelected = currentLanguage == lang['id'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => Navigator.pop(context, lang['id']),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primaryColor.withValues(alpha: 0.08)
                          : UIColors.grey100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? uiColors.selectedThemeBorder : uiColors.unselectedThemeBorder,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang['label']!,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? primaryColor : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lang['sub']!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: uiColors.sectionCount,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle, color: primaryColor, size: 24),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(S.cancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
