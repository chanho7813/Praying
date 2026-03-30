import 'package:flutter/material.dart';
import '../main.dart';
import '../l10n/app_strings.dart';
import '../themes/ui_colors.dart';
import '../widgets/page_header.dart';
import 'intercess_detail_page.dart';

class IntercessGroupListPage extends StatefulWidget {
  const IntercessGroupListPage({super.key});

  @override
  State<IntercessGroupListPage> createState() => _IntercessGroupListPageState();
}

class _IntercessGroupListPageState extends State<IntercessGroupListPage> {
  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final groups = dataService.getGroups('intercession');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: S.categoryTitle('intercession'),
              subtitle: S.categorySubtitle('intercession'),
              icon: Icons.people_rounded,
            ),

            if (groups.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(
                    children: [
                      Icon(Icons.group_add_rounded, size: 48, color: uiColors.emptyStateText),
                      const SizedBox(height: 12),
                      Text(
                        '아직 중보기도 그룹이 없습니다',
                        style: TextStyle(fontSize: 14, color: uiColors.emptyStateText),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...groups.map((group) {
                final count = dataService.getPrayersByGroup('intercession', group).length;
                final persons = dataService.getSubTags('intercession', group);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => IntercessDetailPage(group: group),
                        ),
                      );
                      setState(() {});
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: uiColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: uiColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: uiColors.cardTitle,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '기도 $count개 · ${persons.length}명',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: uiColors.cardSubtitle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: uiColors.cardSubtitle,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
