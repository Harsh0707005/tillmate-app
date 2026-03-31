import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:tillmate/api/help_center.dart';
import 'package:tillmate/l10n/app_localizations.dart';

const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class HelpCenterTicketDetailScreen extends StatefulWidget {
  const HelpCenterTicketDetailScreen({super.key, required this.ticketId});

  final int ticketId;

  @override
  State<HelpCenterTicketDetailScreen> createState() => _HelpCenterTicketDetailScreenState();
}

class _HelpCenterTicketDetailScreenState extends State<HelpCenterTicketDetailScreen> {
  Map<String, dynamic>? _ticket;
  List<dynamic> _comments = [];
  bool _loading = true;
  final _replyController = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await HelpCenterAPI.getTicketWithComments(widget.ticketId);
    if (mounted) setState(() {
      _ticket = data?['ticket'];
      _comments = data?['comments'] ?? [];
      _loading = false;
    });
  }

  Future<void> _sendReply() async {
    final comment = _replyController.text.trim();
    if (comment.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least 10 characters')),
      );
      return;
    }
    setState(() => _sending = true);
    final result = await HelpCenterAPI.replyToTicket(widget.ticketId, comment);
    if (mounted) {
      setState(() => _sending = false);
      if (result['success'] == true) {
        _replyController.clear();
        _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'Reply sent')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'Failed to send reply')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.ticketNumber(widget.ticketId.toString())),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _ticket == null
              ? const Center(child: Text('Ticket not found'))
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _ticket!['subject']?.toString() ?? '',
                              style: const TextStyle(
                                color: _kTextPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _statusChip(_ticket!['status']?.toString() ?? 'open'),
                                const SizedBox(width: 8),
                                Text(
                                  _ticket!['updated_at']?.toString() ?? '',
                                  style: TextStyle(color: _kTextMuted, fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text('Conversation', style: TextStyle(color: _kTextMuted, fontSize: 12)),
                            const SizedBox(height: 8),
                            ..._comments.map((c) {
                              final cm = Map<String, dynamic>.from(c as Map);
                              final body = cm['body']?.toString() ?? '';
                              final authorId = cm['author_id'];
                              final isPublic = cm['public'] == true;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (body.isNotEmpty)
                                        Html(
                                          data: body,
                                          style: {
                                            'body': Style(
                                              margin: Margins.zero,
                                              padding: HtmlPaddings.zero,
                                              fontSize: FontSize(14),
                                            ),
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Colors.grey.shade300)),
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _replyController,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText: 'Type your reply (min 10 characters)...',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: _sending ? null : _sendReply,
                              child: _sending ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Send Reply'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _statusChip(String status) {
    Color bg;
    Color fg;
    switch (status) {
      case 'open':
        bg = const Color(0xFFD1FAE5);
        fg = const Color(0xFF065F46);
        break;
      case 'pending':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFF92400E);
        break;
      case 'solved':
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1E40AF);
        break;
      default:
        bg = Colors.grey.shade200;
        fg = Colors.grey.shade800;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(status.toUpperCase(), style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
