import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'widgets/bottom_nav_bar.dart';
import 'screens/candidates_screen.dart';
import 'screens/doctor_workspace_screen.dart';
import 'screens/associated_job_workspace_screen.dart';
import 'screens/call_workspace_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/calls_queue_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/scripts_screen.dart';

void main() {
  runApp(const AnsalCandidateApp());
}

class AnsalCandidateApp extends StatelessWidget {
  const AnsalCandidateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ANSAL · Agent Workspace',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeData,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChange);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChange);
    _state.dispose();
    super.dispose();
  }

  void _onStateChange() {
    setState(() {});
  }

  Future<void> _handlePop() async {
    final handled = _state.handleHardwareBack();
    if (handled) return;

    // Show native exit confirmation dialog (matches APK MainActivity)
    final shouldClose = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Close ANSAL Agent?'),
        content: const Text(
            'Your demo changes and call drafts are saved on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white),
            child: const Text('Close'),
          ),
        ],
      ),
    );

    if (shouldClose == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget activeScreen;

    if (_state.selectedDoctor != null) {
      if (_state.selectedJob != null) {
        activeScreen = AssociatedJobWorkspaceScreen(
          doctor: _state.selectedDoctor!,
          job: _state.selectedJob!,
          state: _state,
        );
      } else if (_state.isInCall) {
        activeScreen = CallWorkspaceScreen(
          doctor: _state.selectedDoctor!,
          state: _state,
        );
      } else {
        activeScreen = DoctorWorkspaceScreen(
          doctor: _state.selectedDoctor!,
          state: _state,
        );
      }
    } else {
      switch (_state.activeNavIndex) {
        case 0:
          activeScreen = CandidatesScreen(state: _state);
          break;
        case 1:
          activeScreen = TasksScreen(state: _state);
          break;
        case 2:
          activeScreen = CallsQueueScreen(state: _state);
          break;
        case 3:
        default:
          activeScreen = SettingsScreen(state: _state);
          break;
      }
    }

    final titles = ['Candidates', 'Tasks', 'Call Log', 'Settings'];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handlePop();
        }
      },
      child: Scaffold(
        appBar: _state.activeNavIndex == 0 && _state.selectedDoctor == null
            ? null
            : AppBar(
                backgroundColor: Colors.white,
                elevation: 0.5,
                title: Text(
                  _state.selectedDoctor != null
                      ? _state.selectedDoctor!.name
                      : titles[_state.activeNavIndex],
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary),
                ),
                actions: [
                  // Scripts Guide Action Button
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Scaffold(
                            backgroundColor: const Color(0xFFF8FAFC),
                            appBar: AppBar(
                              backgroundColor: Colors.white,
                              elevation: 0.5,
                              leading: IconButton(
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 19,
                                  color: Color(0xFF0F172A),
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              title: const Text(
                                'Recruiter Scripts',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            body: SafeArea(
                              child: ScriptsScreen(state: _state),
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.description_outlined,
                        size: 16, color: AppTheme.primary),
                    label: const Text(
                      'Scripts',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFEAF4EF),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Recruiter Profile Button
                  Tooltip(
                    message: 'Recruiter Profile',
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(state: _state),
                          ),
                        );
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFF1F5F9),
                          border: Border.all(
                              color: const Color(0xFFCBD5E1), width: 1.2),
                        ),
                        child: const Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 20,
                              color: Color(0xFF1E293B),
                            ),
                            Positioned(
                              bottom: 1,
                              right: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                                child: SizedBox(width: 8, height: 8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
              ),
        body: SafeArea(child: activeScreen),
        bottomNavigationBar: _state.selectedDoctor == null
            ? FloatingBottomNavBar(
                selectedIndex: _state.activeNavIndex,
                onItemSelected: _state.setNavIndex,
              )
            : null,
      ),
    );
  }
}
