import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class AdvancedFilterSheet extends StatelessWidget {
  final AppState state;

  const AdvancedFilterSheet({super.key, required this.state});

  static void show(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AdvancedFilterSheet(state: state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final specialties = [
      'All specialties',
      ...state.doctors.map((d) => d.specialty).toSet(),
    ];

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.tune, color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Advanced Filters',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              if (state.hasActiveFilters)
                TextButton(
                  onPressed: () {
                    state.clearAllFilters();
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Reset All',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.statusDnc),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.close,
                    size: 20, color: AppTheme.textMuted),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 16),

          // 1. Specialty Dropdown
          const Text(
            'Medical Specialty',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: specialties.contains(state.selectedSpecialty)
                    ? state.selectedSpecialty
                    : 'All specialties',
                isExpanded: true,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600),
                items: specialties.map((s) {
                  return DropdownMenuItem<String>(
                    value: s,
                    child: Text(s),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) state.setSpecialty(val);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Candidates Only Toggle
          InkWell(
            onTap: () => state.toggleOnlyCandidates(!state.onlyCandidates),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: state.onlyCandidates
                    ? AppTheme.primary.withValues(alpha: 0.08)
                    : AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color:
                      state.onlyCandidates ? AppTheme.primary : AppTheme.border,
                ),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: state.onlyCandidates,
                    activeColor: AppTheme.primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (v) => state.toggleOnlyCandidates(v ?? false),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active Candidates Only',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary),
                        ),
                        Text(
                          'Exclude doctor profiles not currently tagged as active recruitment candidates',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Status & Ownership Filters
          const Text(
            'Candidate Status & Ownership',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterOption(
                label: 'Never Called',
                filterKey: 'Never called',
                icon: Icons.call_missed_outgoing_outlined,
              ),
              _buildFilterOption(
                label: '★ Plus Candidates',
                filterKey: 'Plus candidates',
                icon: Icons.star_border,
              ),
              _buildFilterOption(
                label: 'Unclaimed Pool',
                filterKey: 'Unclaimed',
                icon: Icons.group_outlined,
              ),
              _buildFilterOption(
                label: 'Do Not Call (DNC)',
                filterKey: 'Do not call',
                icon: Icons.block_outlined,
                activeColor: AppTheme.statusDnc,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Apply / Done Action
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                'Show ${state.filteredDoctors.length} Candidates',
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption({
    required String label,
    required String filterKey,
    required IconData icon,
    Color activeColor = AppTheme.primary,
  }) {
    final isSelected = state.filterOwnership == filterKey;
    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      avatar: Icon(
        icon,
        size: 14,
        color: isSelected ? Colors.white : AppTheme.textMuted,
      ),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? Colors.white : AppTheme.textPrimary,
      ),
      backgroundColor: Colors.white,
      selectedColor: activeColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? activeColor : AppTheme.border,
        ),
      ),
      onSelected: (_) =>
          state.setOwnershipFilter(isSelected ? 'All doctors' : filterKey),
    );
  }
}
