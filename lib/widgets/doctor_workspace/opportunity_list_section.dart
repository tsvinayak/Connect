import 'package:flutter/material.dart';
import '../../data/seed_data.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import 'opportunity_card.dart';

class OpportunityListSection extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const OpportunityListSection({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final jobs = state.filteredJobsFor(doctor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mode Chips & District Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Associated Jobs'),
                selected: state.jobMode == 'Recommended',
                selectedColor: AppTheme.primary,
                labelStyle: TextStyle(
                  color: state.jobMode == 'Recommended'
                      ? Colors.white
                      : AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => state.setJobMode('Recommended'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Search all jobs'),
                selected: state.jobMode == 'Search all jobs',
                selectedColor: AppTheme.primary,
                labelStyle: TextStyle(
                  color: state.jobMode == 'Search all jobs'
                      ? Colors.white
                      : AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => state.setJobMode('Search all jobs'),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: state.selectedDistricts.isNotEmpty
                      ? AppTheme.primary
                      : AppTheme.textMuted,
                ),
                label: Text(
                  'Districts${state.selectedDistricts.isNotEmpty ? ' (${state.selectedDistricts.length})' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: state.districtMenuOpen
                        ? AppTheme.primary
                        : AppTheme.textPrimary,
                    fontWeight: state.selectedDistricts.isNotEmpty
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                onPressed: state.toggleDistrictMenu,
              ),
            ],
          ),
        ),

        // Search Jobs Input
        const SizedBox(height: 12),
        TextField(
          onChanged: state.setJobSearch,
          decoration: InputDecoration(
            hintText: 'Search title, hospital, location or job code',
            hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
            prefixIcon:
                const Icon(Icons.search, size: 20, color: AppTheme.textMuted),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
          ),
        ),

        // District Menu (Kerala)
        if (state.districtMenuOpen) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'FILTER BY KERALA DISTRICTS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    if (state.selectedDistricts.isNotEmpty)
                      TextButton(
                        onPressed: state.clearDistricts,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Clear all',
                            style: TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: SeedData.keralaDistricts.map((d) {
                    final selected = state.selectedDistricts.contains(d);
                    return FilterChip(
                      label: Text(d, style: const TextStyle(fontSize: 11)),
                      selected: selected,
                      selectedColor: const Color(0xFFDFF5EE),
                      checkmarkColor: AppTheme.primary,
                      onSelected: (_) => state.toggleDistrict(d),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        Text(
          '${jobs.length} ${jobs.length == 1 ? 'vacancy' : 'vacancies'} ${state.selectedDistricts.isNotEmpty ? 'in selected districts' : 'available'}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 10),

        if (jobs.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                const Icon(Icons.search_off,
                    size: 36, color: AppTheme.textMuted),
                const SizedBox(height: 10),
                const Text(
                  'No matching vacancies found',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Try searching all jobs or selecting additional Kerala districts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                if (state.jobMode == 'Recommended')
                  ElevatedButton(
                    onPressed: () => state.setJobMode('Search all jobs'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Search All Jobs'),
                  ),
              ],
            ),
          )
        else
          ...jobs.map((j) => OpportunityCard(
                job: j,
                doctor: doctor,
                state: state,
              )),
      ],
    );
  }
}
