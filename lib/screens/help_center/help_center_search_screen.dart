import 'package:flutter/material.dart';
import 'package:tillmate/api/help_center.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/screens/help_center/help_center_article_screen.dart';

const Color _kPrimaryBlue = Color(0xFF2563EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class HelpCenterSearchScreen extends StatefulWidget {
  const HelpCenterSearchScreen({super.key});

  @override
  State<HelpCenterSearchScreen> createState() => _HelpCenterSearchScreenState();
}

class _HelpCenterSearchScreenState extends State<HelpCenterSearchScreen> {
  final _queryController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _searched = false;
  bool _loading = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _queryController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
    });
    final res = await HelpCenterAPI.searchQuery(q);
    if (mounted) setState(() {
      _results = res?.searchResults ?? [];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.search),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _queryController,
                    decoration: const InputDecoration(
                      hintText: 'Search articles...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _loading ? null : _search,
                  style: FilledButton.styleFrom(backgroundColor: _kPrimaryBlue),
                  child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Search'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : !_searched
                    ? Center(
                        child: Text(
                          'Enter a search term and tap Search',
                          style: TextStyle(color: _kTextMuted),
                        ),
                      )
                    : _results.isEmpty
                        ? Center(
                            child: Text(
                              'No articles found',
                              style: TextStyle(color: _kTextMuted),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _results.length,
                            itemBuilder: (context, i) {
                              final r = _results[i];
                              final id = r['id'];
                              final title = r['title']?.toString() ?? 'Article';
                              return ListTile(
                                title: Text(title, style: const TextStyle(color: _kPrimaryBlue, fontWeight: FontWeight.w500)),
                                trailing: const Icon(Icons.chevron_right, color: _kPrimaryBlue),
                                onTap: () {
                                  final aid = id is int ? id : int.tryParse(id.toString());
                                  if (aid != null) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HelpCenterArticleScreen(articleId: aid),
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
