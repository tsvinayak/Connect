import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import 'advanced_filter_sheet.dart';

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
  double get minExtent => 92.0;

  @override
  double get maxExtent => 92.0;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final hasAdvancedActive = [
          'Never called',
          'Plus candidates',
          'Do not call',
          'Unclaimed',
        ].contains(state.filterOwnership) ||
        state.selectedSpecialty != 'All specialties' ||
        state.onlyCandidates;

    return Container(
      height: 92,
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          bottom: BorderSide(color: AppTheme.border, width: 1.0),
        ),
        boxShadow: overlapsContent
            ? const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Search Bar
          Container(
            height: 38,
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
                          'Search by candidate name, specialty, location...',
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
          const SizedBox(height: 6),

          // 2. Primary 4 Filter Chips + Advanced Filter Sheet Button
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildPrimaryChip('All', 'All doctors'),
                _buildPrimaryChip('Mine', 'Mine'),
                _buildPrimaryChip('Follow-Up Due', 'Follow-up due'),
                _buildPrimaryChip('Hot Leads', 'Hot leads'),
                const SizedBox(width: 4),

                // Advanced Filter Button
                ActionChip(
                  avatar: Icon(
                    Icons.tune,
                    size: 14,
                    color:
                        hasAdvancedActive ? Colors.white : AppTheme.textPrimary,
                  ),
                  label: Text(
                    hasAdvancedActive ? 'Filters (Active)' : 'More Filters',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: hasAdvancedActive
                          ? Colors.white
                          : AppTheme.textPrimary,
                    ),
                  ),
                  backgroundColor: hasAdvancedActive
                      ? AppTheme.primary
                      : AppTheme.surfaceMuted,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: hasAdvancedActive
                          ? AppTheme.primary
                          : AppTheme.border,
                    ),
                  ),
                  onPressed: () => AdvancedFilterSheet.show(context, state),
                ),

                if (state.hasActiveFilters) ...[
                  const SizedBox(width: 6),
                  ActionChip(
                    avatar: const Icon(Icons.close,
                        size: 13, color: AppTheme.statusDnc),
                    label: const Text(
                      'Clear',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.statusDnc),
                    ),
                    backgroundColor: const Color(0xFFFFEBEE),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: Color(0xFFFFCDD2)),
                    ),
                    onPressed: onClearAllFilters,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryChip(String label, String filterKey) {
    final isSelected = state.filterOwnership == filterKey;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: 11.5,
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
        onSelected: (_) =>
            state.setOwnershipFilter(isSelected ? 'All doctors' : filterKey),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickyFilterHeaderDelegate oldDelegate) {
    return true;
  }
}
