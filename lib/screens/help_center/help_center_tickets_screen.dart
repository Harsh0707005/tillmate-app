import 'package:flutter/material.dart';
import 'package:tillmate/api/help_center.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/screens/help_center/help_center_create_ticket_screen.dart';
import 'package:tillmate/screens/help_center/help_center_ticket_detail_screen.dart';

const Color _kPrimaryBlue = Color(0xFF2563EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class HelpCenterTicketsScreen extends StatefulWidget {
  const HelpCenterTicketsScreen({super.key});

  @override
  State<HelpCenterTicketsScreen> createState() => _HelpCenterTicketsScreenState();
}

class _HelpCenterTicketsScreenState extends State<HelpCenterTicketsScreen> {
  List<Map<String, dynamic>> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await HelpCenterAPI.getTickets();
    if (mounted) setState(() {
      _tickets = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.helpCenterMyTickets),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HelpCenterCreateTicketScreen(),
                ),
              );
              _load();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _tickets.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.support_agent, size: 64, color: _kTextMuted),
                            const SizedBox(height: 16),
                            Text(
                              'No tickets yet',
                              style: TextStyle(color: _kTextPrimary, fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "You haven't created any support tickets.",
                              style: TextStyle(color: _kTextMuted),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const HelpCenterCreateTicketScreen(),
                                  ),
                                );
                                _load();
                              },
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Create Ticket'),
                              style: FilledButton.styleFrom(backgroundColor: _kPrimaryBlue),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _tickets.length,
                    itemBuilder: (context, i) {
                      final t = _tickets[i];
                      final id = t['id'];
                      final subject = t['subject']?.toString() ?? '#$id';
                      final status = t['status']?.toString() ?? 'open';
                      final createdAt = t['created_at']?.toString() ?? '';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            '#$id – $subject',
                            style: const TextStyle(fontWeight: FontWeight.w600, color: _kPrimaryBlue),
                          ),
                          subtitle: Text(
                            '${status.toUpperCase()} · $createdAt',
                            style: TextStyle(color: _kTextMuted, fontSize: 12),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            final tid = id is int ? id : int.tryParse(id.toString());
                            if (tid != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HelpCenterTicketDetailScreen(ticketId: tid),
                                ),
                              ).then((_) => _load());
                            }
                          },
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
