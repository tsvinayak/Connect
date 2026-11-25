import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import 'profile_screen.dart';
import 'scripts_screen.dart';

class SettingsScreen extends StatefulWidget {
  final AppState state;

  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _doctorAlerts = true;
  bool _followUpReminders = true;
  bool _whatsappTemplate = true;
  bool _autoSync = true;
  bool _soundVibrate = true;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Recruiter Account Quick Card
          _buildAccountHeaderCard(context, state),
          const SizedBox(height: 14),

          // 2. Preferences & Notifications
          _buildSectionHeader('Notifications & Alerts'),
          const SizedBox(height: 8),
          _buildNotificationSettingsCard(),
          const SizedBox(height: 16),

          // 3. Recruitment Communication
          _buildSectionHeader('Communication & Templates'),
          const SizedBox(height: 8),
          _buildCommunicationCard(),
          const SizedBox(height: 16),

          // 4. Resources & Guides
          _buildSectionHeader('Resources & Workflow'),
          const SizedBox(height: 8),
          _buildResourcesCard(context, state),
          const SizedBox(height: 16),

          // 5. System & Account Actions
          _buildSectionHeader('Account & System'),
          const SizedBox(height: 8),
          _buildSystemCard(context),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: Color(0xFF475569),
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildAccountHeaderCard(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'GV',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 1,
                right: 1,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gokul V.',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Lead Recruiter · Lakeside / Zerotonin',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Active on shift · ${state.doctors.length} candidates in pool',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(state: state),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Profile',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2563EB)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          SwitchListTile.adaptive(
            value: _doctorAlerts,
            onChanged: (v) => setState(() => _doctorAlerts = v),
            title: const Text('Doctor Applications & Leads',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
            subtitle: const Text('Receive push alerts for new doctor inquiries',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            activeColor: AppTheme.primary,
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SwitchListTile.adaptive(
            value: _followUpReminders,
            onChanged: (v) => setState(() => _followUpReminders = v),
            title: const Text('Follow-up Reminders',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
            subtitle: const Text('Prompt when doctor tasks become overdue',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            activeColor: AppTheme.primary,
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SwitchListTile.adaptive(
            value: _soundVibrate,
            onChanged: (v) => setState(() => _soundVibrate = v),
            title: const Text('Sound & In-App Haptics',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
            subtitle: const Text('Play subtle tone for call and follow-up alerts',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildCommunicationCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          SwitchListTile.adaptive(
            value: _whatsappTemplate,
            onChanged: (v) => setState(() => _whatsappTemplate = v),
            title: const Text('Quick WhatsApp Intro Script',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
            subtitle: const Text('Auto-format recruiter introduction messages',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            activeColor: AppTheme.primary,
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SwitchListTile.adaptive(
            value: _autoSync,
            onChanged: (v) => setState(() => _autoSync = v),
            title: const Text('Auto-save Call Notes',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
            subtitle: const Text('Sync conversation notes directly to candidate card',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesCard(BuildContext context, AppState state) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.description_outlined, size: 20, color: Color(0xFF2563EB)),
            ),
            title: const Text('Recruitment Workflow Guide & Scripts',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
            subtitle: const Text('4-phase candidate placement architecture and talking points',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF94A3B8)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    appBar: AppBar(
                      title: const Text('Doctor Recruitment Scripts'),
                      elevation: 0.5,
                      backgroundColor: Colors.white,
                    ),
                    body: ScriptsScreen(state: state),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSystemCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.info_outline, size: 20, color: Color(0xFF475569)),
            ),
            title: const Text('About ANSAL Recruiter Workspace',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
            subtitle: const Text('Version 1.2.4 · Kerala Healthcare Division',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.logout_rounded, size: 20, color: Color(0xFFDC2626)),
            ),
            title: const Text('Sign Out / Switch Recruiter',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFDC2626))),
            subtitle: const Text('End session on this device',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sign Out?'),
                  content: const Text('Are you sure you want to sign out of Gokul V. account?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Signed out successfully'),
                            backgroundColor: Color(0xFF0F172A),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
