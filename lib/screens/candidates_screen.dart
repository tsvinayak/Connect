import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../state/app_state.dart';

class CandidatesScreen extends StatefulWidget {
  final AppState state;

  const CandidatesScreen({super.key, required this.state});

  @override
  State<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends State<CandidatesScreen> {
  bool _filtersOpen = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.state.candidateSearchQuery;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctors = state.filteredDoctors;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 3-Stat Cards Row
          Row(
            children: [
              _buildStatCard(
                icon: Icons.people_outline,
                count: state.candidateCount,
                label: 'Candidates',
              ),
              const SizedBox(width: 10),
              _buildStatCard(
                icon: Icons.calendar_today_outlined,
                count: state.openFollowUpCount,
                label: 'Open follow-ups',
              ),
              const SizedBox(width: 10),
              _buildStatCard(
                icon: Icons.work_outline,
                count: state.activeAssociatedJobsCount,
                label: 'Active jobs',
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Search Bar & Filter Button
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, size: 20, color: AppTheme.textMuted),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: state.setSearchQuery,
                                decoration: const InputDecoration(
                                  hintText: 'Search doctors by name, specialty, location',
                                  hintStyle: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                                ),
                              ),
                            ),
                            if (_searchCtrl.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _searchCtrl.clear();
                                  state.setSearchQuery('');
                                },
                                child: const Icon(Icons.close, size: 18, color: AppTheme.textMuted),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => setState(() => _filtersOpen = !_filtersOpen),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: _filtersOpen ? AppTheme.primary : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune,
                              size: 18,
                              color: _filtersOpen ? Colors.white : AppTheme.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Filters',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _filtersOpen ? Colors.white : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Ownership Chips
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'All doctors',
                      'Mine',
                      'Unclaimed',
                      'Follow-up due',
                    ].map((f) {
                      final active = state.filterOwnership == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            f == 'All doctors' ? 'All' : f == 'Follow-up due' ? 'Follow-up' : f,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? Colors.white : AppTheme.textPrimary,
                            ),
                          ),
                          selected: active,
                          selectedColor: AppTheme.primary,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: active ? AppTheme.primary : AppTheme.border,
                            ),
                          ),
                          onSelected: (_) => state.setOwnershipFilter(f),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Filter Drawer (Expandable)
                if (_filtersOpen) ...[
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: state.selectedSpecialty,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: AppTheme.border),
                            ),
                          ),
                          style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                          items: [
                            'All specialties',
                            ...state.doctors.map((d) => d.specialty).toSet(),
                          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (val) {
                            if (val != null) state.setSpecialty(val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          Checkbox(
                            value: state.onlyCandidates,
                            activeColor: AppTheme.primary,
                            onChanged: (v) => state.toggleOnlyCandidates(v ?? false),
                          ),
                          const Text('Candidates only', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Doctor Cards List
          if (doctors.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: const Text('No doctors found.', style: TextStyle(color: AppTheme.textMuted)),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: doctors.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _buildDoctorCard(doctors[i], i),
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required int count,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: AppTheme.primary),
            ),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(Doctor d, int index) {
    final state = widget.state;
    final associatedCount = state.associatedFor(d.id).length;
    final avatarBg = AppTheme.avatarColors[index % AppTheme.avatarColors.length];
    final avatarColor = AppTheme.avatarTextColors[index % AppTheme.avatarTextColors.length];

    return InkWell(
      onTap: () => state.selectDoctor(d),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A214C35),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: avatarBg,
                  child: Text(
                    d.initials,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: avatarColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.specialty,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                if (d.plus)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.tagGoldBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('★ Plus', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.tagGoldText)),
                  ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppTheme.textMuted),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppTheme.divider),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(d.place.split(',')[0], style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                const SizedBox(width: 14),
                Icon(Icons.work_outline, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text('$associatedCount ${associatedCount == 1 ? 'job' : 'jobs'}', style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                const SizedBox(width: 14),
                Icon(Icons.access_time, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(d.experience, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                const Spacer(),
                if (d.dnc)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.tagRedBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('Do not call', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.tagRedText)),
                  )
                else if (!d.candidate)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.tagGrayBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('Doctor', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppTheme.tagGrayText)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
