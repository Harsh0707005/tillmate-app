/*
  Help Center - Main screen (articles, search, My Tickets, Create Ticket)
  https://freshvalu.usetillmate.com/help-center
*/

import 'package:flutter/material.dart';
import 'package:tillmate/api/help_center.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/screens/help_center/help_center_article_screen.dart';
import 'package:tillmate/screens/help_center/help_center_create_ticket_screen.dart';
import 'package:tillmate/screens/help_center/help_center_search_screen.dart';
import 'package:tillmate/screens/help_center/help_center_tickets_screen.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';

const Color _kPrimaryBlue = Color(0xFF2563EB);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  HelpCenterIndexResponse? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await HelpCenterAPI.getIndex();
    if (mounted) setState(() {
      _data = res;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.helpCenter),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const HelpCenterSearchScreen(),
              ),
            ),
          ),
          ...kAppBarTrailingWithProfile,
        ],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Buttons row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HelpCenterTicketsScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.list_alt, size: 18),
                            label: Text(loc.helpCenterMyTickets),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _kTextPrimary,
                              side: const BorderSide(color: _kBorderLight),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HelpCenterCreateTicketScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(loc.helpCenterCreateTicket),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _kPrimaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Search bar (navigates to search screen)
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HelpCenterSearchScreen(),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: _kBorderLight),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, color: _kTextMuted, size: 22),
                            const SizedBox(width: 12),
                            Text(
                              loc.helpCenterSearchArticles,
                              style: TextStyle(color: _kTextMuted, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_data == null || _data!.sectionsByCategory.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          loc.helpCenterNoArticlesAvailable,
                          style: TextStyle(color: _kTextMuted, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      ..._data!.sectionsByCategory.map((catSec) {
                        final category = catSec.category;
                        final categoryName =
                            category['name']?.toString() ?? loc.helpCenterCategory;
                        final sections = catSec.sections;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              categoryName,
                              style: const TextStyle(
                                color: _kTextPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...sections.expand((section) {
                              final articles = section['articles'] as List<dynamic>? ?? [];
                              if (articles.isEmpty) return <Widget>[];
                              final sectionName =
                                  section['name']?.toString() ?? loc.helpCenterSection;
                              return [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: _kBorderLight),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Text(
                                            sectionName,
                                            style: const TextStyle(
                                              color: _kTextPrimary,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const Divider(height: 1),
                                        ...articles.map((a) {
                                          final article = Map<String, dynamic>.from(a as Map);
                                          final id = article['id'];
                                          final title =
                                              article['title']?.toString() ?? loc.helpCenterArticle;
                                          return InkWell(
                                            onTap: () {
                                              if (id != null) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => HelpCenterArticleScreen(
                                                      articleId: id is int ? id : int.tryParse(id.toString()) ?? 0,
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      title,
                                                      style: const TextStyle(
                                                        color: _kPrimaryBlue,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                  const Icon(Icons.chevron_right, color: _kPrimaryBlue, size: 20),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ),
                              ];
                            }),
                            const SizedBox(height: 8),
                          ],
                        );
                      }),
                  ],
                ),
              ),
      ),
    );
  }
}
