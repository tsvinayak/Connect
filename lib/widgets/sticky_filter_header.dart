import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class StickyFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final AppState state;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearAllFilters;

  const StickyFilterHeaderDelegate({
    required this.state,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearAllFilters,
  });

  @override
  double get minExtent => 148.0;

  @override
  double get maxExtent => 148.0;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final specialties = [
      'All specialties',
      ...state.doctors.map((d) => d.specialty).toSet(),
    ];

    return Container(
      height: 148,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          bottom: BorderSide(color: AppTheme.border, width: 1.0),
        ),
        boxShadow: overlapsContent
            ? const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Search Bar
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: AppTheme.textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textPrimary),
                    decoration: const InputDecoration(
                      hintText:
                          'Search by candidate name, specialty, or location...',
                      hintStyle:
                          TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (searchController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      searchController.clear();
                      onSearchChanged('');
                    },
                    child: const Icon(Icons.cancel,
                        size: 16, color: AppTheme.textMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 2. Filter Chips Scroll
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip('All', 'All doctors'),
                _buildFilterChip('Mine', 'Mine'),
                _buildFilterChip('Follow-up Due', 'Follow-up due'),
                _buildFilterChip('Hot Leads', 'Hot leads'),
                _buildFilterChip('Never Called', 'Never called'),
                _buildFilterChip('Plus Candidates', 'Plus candidates'),
                _buildFilterChip('Do Not Call', 'Do not call'),
                _buildFilterChip('Unclaimed', 'Unclaimed'),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // 3. Specialty Dropdown + Candidates-Only Checkbox + Clear Filter Action
          Row(
            children: [
              // Specialty Dropdown
              Expanded(
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: specialties.contains(state.selectedSpecialty)
                          ? state.selectedSpecialty
                          : 'All specialties',
                      isDense: true,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600),
                      icon: const Icon(Icons.arrow_drop_down,
                          size: 18, color: AppTheme.textMuted),
                      items: specialties.map((s) {
                        return DropdownMenuItem<String>(
                          value: s,
                          child: Text(
                            s,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) state.setSpecialty(val);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Candidates Only Filter
              InkWell(
                onTap: () => state.toggleOnlyCandidates(!state.onlyCandidates),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: state.onlyCandidates
                        ? AppTheme.primary.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: state.onlyCandidates
                          ? AppTheme.primary
                          : AppTheme.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: Checkbox(
                          value: state.onlyCandidates,
                          activeColor: AppTheme.primary,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          onChanged: (v) =>
                              state.toggleOnlyCandidates(v ?? false),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Candidates',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),

              // Clear All Filters Button (if active)
              if (state.hasActiveFilters) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: onClearAllFilters,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.filter_alt_off_outlined,
                            size: 14, color: AppTheme.statusDnc),
                        SizedBox(width: 4),
                        Text(
                          'Clear',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.statusDnc),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String filterKey) {
    final isSelected = state.filterOwnership == filterKey;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppTheme.textPrimary,
        ),
        backgroundColor: AppTheme.surfaceMuted,
        selectedColor: AppTheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isSelected ? AppTheme.primary : AppTheme.border,
          ),
        ),
        onSelected: (_) => state.setOwnershipFilter(filterKey),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickyFilterHeaderDelegate oldDelegate) {
    return true;
  }
}
