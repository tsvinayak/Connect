import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'state/app_state.dart';
import 'widgets/bottom_nav_bar.dart';
import 'screens/candidates_screen.dart';
import 'screens/doctor_workspace_screen.dart';
import 'screens/job_details_screen.dart';
import 'screens/call_workspace_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/calls_queue_screen.dart';
import 'screens/workflow_guide_screen.dart';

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
        activeScreen = JobDetailsScreen(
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
          activeScreen = WorkflowGuideScreen(state: _state);
          break;
      }
    }

    final titles = ['Candidates', 'Tasks', 'Calls', 'Workflow Guide'];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handlePop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          title: Row(
            children: [
              if (_state.activeNavIndex == 0 &&
                  _state.selectedDoctor == null) ...[
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                        fontFamily: 'Roboto', color: AppTheme.textPrimary),
                    children: [
                      TextSpan(
                          text: 'Hello,\n',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      TextSpan(
                          text: 'Ansal',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ] else ...[
                Text(
                  _state.selectedDoctor != null
                      ? _state.selectedDoctor!.name
                      : titles[_state.activeNavIndex],
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary),
                ),
              ],
            ],
          ),
          actions: [
            // Workflow Guide Action Button
            TextButton.icon(
              onPressed: () => _state.setNavIndex(3),
              icon: const Icon(Icons.schema_outlined,
                  size: 16, color: AppTheme.primary),
              label: const Text(
                'Workflow',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary),
              ),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEAF4EF),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ),
            const SizedBox(width: 8),

            // Demo Account Avatar (AK)
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Anjali K. · Demo account · Fictional data')),
                );
              },
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFDFEBE5),
                child: Text('AK',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary)),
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
