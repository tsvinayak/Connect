import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/recruitment_command_center.dart';
import '../widgets/sticky_filter_header.dart';
import '../widgets/priority_queue_grid.dart';
import '../widgets/enhanced_doctor_card.dart';
import '../widgets/candidate_empty_state.dart';
import '../widgets/recruiter_speed_dial.dart';

class CandidatesScreen extends StatefulWidget {
  final AppState state;

  const CandidatesScreen({super.key, required this.state});

  @override
  State<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends State<CandidatesScreen> {
  late final TextEditingController _searchCtrl;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _searchCtrl =
        TextEditingController(text: widget.state.candidateSearchQuery);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      widget.state.setSearchQuery(query);
    });
  }

  void _clearAllFilters() {
    _debounceTimer?.cancel();
    _searchCtrl.clear();
    widget.state.clearAllFilters();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctors = state.filteredDoctors;

    return Stack(
      children: [
        CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Feature 1: Recruitment Command Center (2x2 KPI Grid)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: RecruitmentCommandCenter(state: state),
              ),
            ),

            // 2. Feature 2: Sticky Search and Filter Header
            SliverPersistentHeader(
              pinned: true,
              delegate: StickyFilterHeaderDelegate(
                state: state,
                searchController: _searchCtrl,
                onSearchChanged: _onSearchChanged,
                onClearAllFilters: _clearAllFilters,
              ),
            ),

            // 3. Feature 3: Recruiter Priority Queue (2x2 Grid)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: PriorityQueueGrid(state: state),
              ),
            ),

            // 4. Section Divider & Results Counter
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Doctor Candidates (${doctors.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (state.hasActiveFilters) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          state.filterOwnership,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      'Kerala Medical Pool',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 5. Feature 4 & 7: Candidate List or Clean Empty State
            if (doctors.isEmpty)
              SliverToBoxAdapter(
                child: CandidateEmptyState(
                  hasActiveFilters: state.hasActiveFilters,
                  onClearFilters: _clearAllFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: doctors.length,
                  itemBuilder: (context, index) {
                    final doctor = doctors[index];
                    return EnhancedDoctorCard(
                      doctor: doctor,
                      index: index,
                      state: state,
                    );
                  },
                ),
              ),

            // 6. Bottom Clearance for FAB and Floating Bottom Nav
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),

        // 7. Feature 6: Speed Dial Expandable FAB
        Positioned(
          bottom: 24,
          right: 18,
          child: RecruiterSpeedDial(state: state),
        ),
      ],
    );
  }
}
