import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class StickyActionBar extends StatelessWidget {
  final Doctor doctor;
  final AppState state;
  final VoidCallback onAddTask;

  const StickyActionBar({
    super.key,
    required this.doctor,
    required this.state,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE2EBE6), width: 1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (doctor.dnc)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.tagRedBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.do_not_disturb_on,
                        size: 14, color: AppTheme.tagRedText),
                    SizedBox(width: 6),
                    Text(
                      'Do Not Call Active — Direct Outreach Disabled',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.tagRedText,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                // Call Action (Primary) - 48dp minimum target
                Expanded(
                  child: ElevatedButton(
                    onPressed: doctor.dnc ? null : state.startCall,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFE2E8F0),
                      disabledForegroundColor: const Color(0xFF94A3B8),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone, size: 16),
                        SizedBox(height: 2),
                        Text(
                          'Call',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 10.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // WhatsApp Action - 48dp minimum target
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        doctor.dnc ? null : () => _showWhatsAppDialog(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF16A34A),
                      disabledForegroundColor: const Color(0xFF94A3B8),
                      side: BorderSide(
                        color: doctor.dnc
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFFBBF7D0),
                      ),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_outlined,
                          size: 16,
                          color: doctor.dnc
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF16A34A),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'WhatsApp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: doctor.dnc
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Add Task Action - 48dp minimum target
                Expanded(
                  child: TextButton(
                    onPressed: doctor.dnc ? null : onAddTask,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      disabledForegroundColor: const Color(0xFF94A3B8),
                      backgroundColor: const Color(0xFFF1F5F9),
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 16),
                        SizedBox(height: 2),
                        Text(
                          'Add Task',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 10.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showWhatsAppDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _WhatsAppOutreachDialog(doctor: doctor),
    );
  }
}

class _WhatsAppOutreachDialog extends StatefulWidget {
  final Doctor doctor;

  const _WhatsAppOutreachDialog({required this.doctor});

  @override
  State<_WhatsAppOutreachDialog> createState() =>
      _WhatsAppOutreachDialogState();
}

class _WhatsAppOutreachDialogState extends State<_WhatsAppOutreachDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final templateText =
        'Hello ${widget.doctor.name}, this is your recruiter at Zerotonin. We have matching ${widget.doctor.specialty} opportunities in ${widget.doctor.place} that fit your profile. Would you be open for a quick conversation?';
    _controller = TextEditingController(text: templateText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.chat_bubble_outline, color: Color(0xFF16A34A), size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'WhatsApp Outreach',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recipient: ${widget.doctor.name}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter outreach message...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Message queued for ${widget.doctor.name}'),
                backgroundColor: AppTheme.primary,
              ),
            );
          },
          icon: const Icon(Icons.send, size: 14),
          label: const Text('Send Message'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
