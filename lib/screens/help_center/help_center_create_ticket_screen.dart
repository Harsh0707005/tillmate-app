import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/help_center.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/providers/common_data_provider.dart';

const Color _kPrimaryBlue = Color(0xFF2563EB);

class HelpCenterCreateTicketScreen extends StatefulWidget {
  const HelpCenterCreateTicketScreen({super.key});

  @override
  State<HelpCenterCreateTicketScreen> createState() => _HelpCenterCreateTicketScreenState();
}

class _HelpCenterCreateTicketScreenState extends State<HelpCenterCreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _type = 'question';
  String _priority = 'normal';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<CommonDataProvider>().user;
      if (user?.email != null || user?.name != null) {
        // Prefill not needed here; we'll use user from provider in submit
      }
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<CommonDataProvider>().user;
    final name = user?.name ?? '';
    final email = user?.email ?? '';

    setState(() => _sending = true);
    final result = await HelpCenterAPI.createTicket(
      subject: _subjectController.text.trim(),
      description: _descriptionController.text.trim(),
      email: email,
      name: name,
      type: _type,
      priority: _priority,
    );
    if (mounted) {
      setState(() => _sending = false);
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'Ticket created')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'Failed to create ticket')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final user = context.watch<CommonDataProvider>().user;
    final name = user?.name ?? '';
    final email = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.createSupportTicket),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Fill out the form and our support team will get back to you.',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: TextEditingController(text: name),
                decoration: const InputDecoration(
                  labelText: 'Name *',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: TextEditingController(text: email),
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject *',
                  hintText: 'Brief description of your issue',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'question', child: Text('Question')),
                  DropdownMenuItem(value: 'incident', child: Text('Incident')),
                  DropdownMenuItem(value: 'problem', child: Text('Problem')),
                  DropdownMenuItem(value: 'task', child: Text('Task')),
                ],
                onChanged: (v) => setState(() => _type = v ?? 'question'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'low', child: Text('Low')),
                  DropdownMenuItem(value: 'normal', child: Text('Normal')),
                  DropdownMenuItem(value: 'high', child: Text('High')),
                  DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? 'normal'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Please provide details...',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 10) return 'At least 10 characters required';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _sending ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: _kPrimaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _sending
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Submit Ticket'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
