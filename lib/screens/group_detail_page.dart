import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_ui/category_chip_filter.dart';
import 'package:shared_ui/detail_app_bar.dart';
import '../main.dart';
import '../models/prayer_topic.dart';
import '../l10n/app_strings.dart';
import '../themes/ui_colors.dart';
import '../widgets/bible_verse_card.dart';
import '../services/bible_reference_parser.dart';
import 'add_prayer_page.dart';

class GroupDetailPage extends StatefulWidget {
  final String category;
  final String group;
  final VoidCallback? onBack;

  const GroupDetailPage({super.key, required this.category, required this.group, this.onBack});

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  List<String> _subTags = [];
  int _selectedTab = 0;

  // 멀티탭 감지용
  int _tapCount = 0;
  String? _lastTapId;
  Timer? _tapTimer;

  @override
  void initState() {
    super.initState();
    _loadSubTags();
  }

  void _loadSubTags() {
    _subTags = dataService.getSubTags(widget.category, widget.group);
  }

  @override
  void dispose() {
    _tapTimer?.cancel();
    super.dispose();
  }

  List<PrayerTopic> _getFilteredPrayers() {
    if (_selectedTab == 0) {
      return dataService.getPrayersByGroup(widget.category, widget.group);
    }
    return dataService.getPrayersByGroupAndSub(
      widget.category, widget.group, _subTags[_selectedTab - 1],
    );
  }

  Map<int, int> _buildCounts() {
    final counts = <int, int>{
      0: dataService.getPrayersByGroup(widget.category, widget.group).length,
    };
    for (var i = 0; i < _subTags.length; i++) {
      counts[i + 1] = dataService.getPrayersByGroupAndSub(
        widget.category, widget.group, _subTags[i],
      ).length;
    }
    return counts;
  }

  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddPrayerPage(category: widget.category),
      ),
    );
    if (result == true) setState(() => _loadSubTags());
  }

  Future<void> _navigateToEdit(PrayerTopic prayer) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddPrayerPage(category: widget.category, prayer: prayer),
      ),
    );
    if (result == true) setState(() => _loadSubTags());
  }

  Future<void> _deletePrayer(PrayerTopic prayer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(S.deleteConfirm),
        content: Text(S.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await dataService.deletePrayer(prayer.id);
      setState(() => _loadSubTags());
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final prayers = _getFilteredPrayers();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: detailAppBar(context: context, title: widget.group, onBack: widget.onBack),
      body: Column(
        children: [
          // tags[1] 기반 칩 필터
          if (_subTags.isNotEmpty)
            CategoryChipFilter(
              categories: _subTags,
              showOnlyAll: false,
              selectedIndex: _selectedTab,
              onSelect: (index) => setState(() => _selectedTab = index),
              counts: _buildCounts(),
            ),
          // 기도 목록 (스와이프로 탭 이동)
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: _subTags.isEmpty ? null : (details) {
                final tabCount = _subTags.length + 1; // 전체 + 서브태그들
                int nextTab;
                if (details.velocity.pixelsPerSecond.dx < -200) {
                  nextTab = (_selectedTab + 1) % tabCount;
                } else if (details.velocity.pixelsPerSecond.dx > 200) {
                  nextTab = (_selectedTab - 1 + tabCount) % tabCount;
                } else {
                  return;
                }
                setState(() => _selectedTab = nextTab);
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 카운트 + 추가 버튼
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Text(
                            S.prayerCount(prayers.length),
                            style: TextStyle(fontSize: 13, color: uiColors.sectionCount),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _navigateToAdd,
                            child: Icon(Icons.add, size: 20, color: uiColors.cardTitle),
                          ),
                        ],
                      ),
                    ),
                    if (prayers.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 60),
                          child: Text(
                            S.noPrayersYet,
                            style: TextStyle(fontSize: 14, color: uiColors.emptyStateText),
                          ),
                        ),
                      )
                    else
                      ...prayers.map((prayer) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildPrayerCard(prayer, uiColors, primaryColor),
                      )),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerCard(
    PrayerTopic prayer,
    UIColors uiColors,
    Color primaryColor,
  ) {
    // tags[1:] — 그룹(tags[0])을 제외한 나머지 → 회색 칩
    final extraTags = prayer.tags.length > 1 ? prayer.tags.sublist(1) : <String>[];

    return GestureDetector(
      onTap: () {
        if (_lastTapId == prayer.id) {
          _tapCount++;
        } else {
          _tapCount = 1;
          _lastTapId = prayer.id;
        }
        _tapTimer?.cancel();
        _tapTimer = Timer(const Duration(milliseconds: 300), () {
          if (_tapCount == 2) {
            dataService.incrementPrayed(prayer.id).then((_) => setState(() {}));
          } else if (_tapCount >= 3 && prayer.prayedCount > 0) {
            final updated = prayer.copyWith(prayedCount: prayer.prayedCount - 1);
            dataService.updatePrayer(updated).then((_) => setState(() {}));
          }
          _tapCount = 0;
          _lastTapId = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: uiColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          boxShadow: uiColors.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // [회색 칩 — tags[2:]] 제목 위
            if (extraTags.isNotEmpty) ...[
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: extraTags.map((tag) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 11,
                      color: uiColors.cardSubtitle,
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 6),
            ],
            // [제목 + 체크 + ⋮ 메뉴]
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    prayer.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: uiColors.cardTitle,
                    ),
                  ),
                ),
                if (prayer.prayedCount > 0) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '×${prayer.prayedCount}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                GestureDetector(
                  onTapDown: (details) {
                    final position = details.globalPosition;
                    showMenu<String>(
                      context: context,
                      position: RelativeRect.fromLTRB(
                        position.dx, position.dy, position.dx, position.dy,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      items: [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 20, color: primaryColor),
                              const SizedBox(width: 8),
                              Text(S.edit),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(S.delete, style: const TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ).then((value) {
                      if (value == 'edit') _navigateToEdit(prayer);
                      if (value == 'delete') _deletePrayer(prayer);
                    });
                  },
                  child: Icon(Icons.more_vert, color: uiColors.listTileTrailingIcon, size: 20),
                ),
              ],
            ),
            // [내용]
            if (prayer.content.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                prayer.content,
                style: TextStyle(
                  fontSize: 14,
                  color: uiColors.cardSubtitle,
                ),
              ),
            ],
            const SizedBox(height: 8),
            // [성경 말씀 카드]
            if (prayer.content.isNotEmpty)
              Builder(builder: (_) {
                final refs = BibleReferenceParser.findAll(prayer.content);
                if (refs.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: refs.map((ref) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: uiColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: uiColors.cardShadows,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: BibleVerseCard(
                        reference: ref,
                        bibleService: bibleService,
                        collapsed: true,
                      ),
                    ),
                  )).toList(),
                );
              }),
            // [날짜]
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _formatDate(prayer.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: uiColors.sectionCount,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
