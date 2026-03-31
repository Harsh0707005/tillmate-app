import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:tillmate/api/help_center.dart';
import 'package:tillmate/l10n/app_localizations.dart';

const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class HelpCenterArticleScreen extends StatefulWidget {
  const HelpCenterArticleScreen({super.key, required this.articleId});

  final int articleId;

  @override
  State<HelpCenterArticleScreen> createState() => _HelpCenterArticleScreenState();
}

class _HelpCenterArticleScreenState extends State<HelpCenterArticleScreen> {
  Map<String, dynamic>? _article;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final a = await HelpCenterAPI.getArticle(widget.articleId);
    if (mounted) setState(() {
      _article = a;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.helpCenterArticle),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _article == null
              ? const Center(child: Text('Article not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _article!['title']?.toString() ?? '',
                        style: const TextStyle(
                          color: _kTextPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_article!['body'] != null)
                        Html(
                          data: _article!['body'].toString(),
                          style: {
                            'body': Style(
                              margin: Margins.zero,
                              padding: HtmlPaddings.zero,
                              fontSize: FontSize(16),
                              color: _kTextPrimary,
                            ),
                          },
                        ),
                      if (_article!['updated_at'] != null) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Last updated: ${_article!['updated_at']}',
                          style: TextStyle(color: _kTextMuted, fontSize: 14),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}
