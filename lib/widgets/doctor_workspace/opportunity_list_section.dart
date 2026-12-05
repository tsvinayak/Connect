import 'package:flutter/material.dart';
import '../../data/seed_data.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import 'opportunity_card.dart';

class OpportunityListSection extends StatefulWidget {
  final Doctor doctor;
  final AppState state;

  const OpportunityListSection({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  State<OpportunityListSection> createState() => _OpportunityListSectionState();
}

class _OpportunityListSectionState extends State<OpportunityListSection> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.state.jobSearchQuery);
  }

  @override
  void didUpdateWidget(covariant OpportunityListSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.jobSearchQuery != _searchCtrl.text) {
      _searchCtrl.value = TextEditingValue(
        text: widget.state.jobSearchQuery,
        selection:
            TextSelection.collapsed(offset: widget.state.jobSearchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showFiltersSheet(BuildContext context) {
    final state = widget.state;
    final doctor = widget.doctor;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (ctx, _) {
            final matchCount = state.filteredJobsFor(doctor).length;
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.78,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.tune,
                            size: 20, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        const Text(
                          'Job Filters',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        if (state.selectedDistricts.isNotEmpty)
                          TextButton(
                            onPressed: state.clearDistricts,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Clear all',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.statusDnc,
                              ),
                            ),
                          ),
                        IconButton(
                          icon: const Icon(Icons.close,
                              size: 20, color: AppTheme.textMuted),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Text(
                      'FILTER BY KERALA DISTRICTS${state.selectedDistricts.isNotEmpty ? ' (${state.selectedDistricts.length} selected)' : ''}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: SeedData.keralaDistricts.map((d) {
                        final selected = state.selectedDistricts.contains(d);
                        return FilterChip(
                          label: Text(
                            d,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? AppTheme.primary
                                  : AppTheme.textPrimary,
                            ),
                          ),
                          selected: selected,
                          selectedColor: const Color(0xFFDFF5EE),
                          checkmarkColor: AppTheme.primary,
                          onSelected: (_) => state.toggleDistrict(d),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Show $matchCount ${matchCount == 1 ? 'Vacancy' : 'Vacancies'}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctor = widget.doctor;
    final jobs = state.filteredJobsFor(doctor);
    final isFindJobs = state.jobMode == 'Search all jobs';
    final selectedDistrictsList = state.selectedDistricts.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Mode Controls: Associated Jobs | Find Jobs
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
                label: const Text('Find Jobs'),
                selected: isFindJobs,
                selectedColor: AppTheme.primary,
                labelStyle: TextStyle(
                  color: isFindJobs ? Colors.white : AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => state.setJobMode('Search all jobs'),
              ),
            ],
          ),
        ),

        // Job Search Bar + Inline Filters Action (inside Find Jobs)
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onChanged: state.setJobSearch,
                decoration: InputDecoration(
                  hintText: 'Search title, hospital, location or job code',
                  hintStyle:
                      const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  prefixIcon: const Icon(Icons.search,
                      size: 20, color: AppTheme.textMuted),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close,
                              size: 18, color: AppTheme.textMuted),
                          onPressed: () {
                            _searchCtrl.clear();
                            state.setJobSearch('');
                          },
                        )
                      : null,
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
                    borderSide:
                        const BorderSide(color: AppTheme.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            if (isFindJobs) ...[
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _showFiltersSheet(context),
                icon: Icon(
                  Icons.tune,
                  size: 16,
                  color: selectedDistrictsList.isNotEmpty
                      ? AppTheme.primary
                      : AppTheme.textPrimary,
                ),
                label: Text(
                  selectedDistrictsList.isNotEmpty
                      ? 'Filters (${selectedDistrictsList.length})'
                      : 'Filters',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selectedDistrictsList.isNotEmpty
                        ? AppTheme.primary
                        : AppTheme.textPrimary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: selectedDistrictsList.isNotEmpty
                      ? const Color(0xFFDFF5EE)
                      : Colors.white,
                  side: BorderSide(
                    color: selectedDistrictsList.isNotEmpty
                        ? AppTheme.primary
                        : AppTheme.border,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),

        // Selected District Filter Chips & Clear Action
        if (selectedDistrictsList.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...selectedDistrictsList.map(
                (district) => InputChip(
                  label: Text(
                    district,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                  backgroundColor: const Color(0xFFDFF5EE),
                  side: const BorderSide(color: Color(0xFFB2DCD0)),
                  deleteIconColor: AppTheme.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  onDeleted: () => state.toggleDistrict(district),
                ),
              ),
              TextButton(
                onPressed: state.clearDistricts,
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.statusDnc,
                  ),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 14),
        Text(
          '${jobs.length} ${jobs.length == 1 ? 'vacancy' : 'vacancies'} ${selectedDistrictsList.isNotEmpty ? 'in selected districts' : 'available'}',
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
                  'Try adjusting your search or district filters, or explore Find Jobs.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (selectedDistrictsList.isNotEmpty)
                      OutlinedButton(
                        onPressed: state.clearDistricts,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          side: const BorderSide(color: AppTheme.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Clear Filters'),
                      ),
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
                        child: const Text('Find Jobs'),
                      ),
                  ],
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
