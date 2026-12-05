import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../screens/profile_screen.dart';
import '../screens/scripts_screen.dart';

class FilterPillItem {
  final String key;
  final String label;
  final int? count;
  final bool isRemoved;

  const FilterPillItem({
    required this.key,
    required this.label,
    this.count,
    this.isRemoved = false,
  });
}

class CandidatesDashboardHeader extends StatefulWidget {
  final AppState state;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const CandidatesDashboardHeader({
    super.key,
    required this.state,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  State<CandidatesDashboardHeader> createState() =>
      _CandidatesDashboardHeaderState();
}

class _CandidatesDashboardHeaderState extends State<CandidatesDashboardHeader> {
  static const List<FilterPillItem> _filterPills = [
    FilterPillItem(key: 'Unclaimed', label: 'Unclaimed', count: 7),
    FilterPillItem(key: 'Mine', label: 'Mine'),
    FilterPillItem(key: 'Claimed', label: 'Claimed'),
    FilterPillItem(key: 'Not Interested', label: 'Not Interested'),
    FilterPillItem(key: 'No match found', label: 'No match found'),
    FilterPillItem(key: 'All candidates', label: 'All candidates', count: 322),
    FilterPillItem(
        key: 'Show removed',
        label: 'Show removed',
        count: 268,
        isRemoved: true),
  ];

  static const List<String> _specialties = [
    'All specialties',
    'General Medicine',
    'Cardiology',
    'Paediatrics',
    'Anaesthesiology',
    'Radiology',
    'Orthopaedics',
    'Dermatology',
  ];

  static const List<String> _locations = [
    'All locations',
    'Kasaragod',
    'Kannur',
    'Wayanad',
    'Kozhikode',
    'Malappuram',
    'Palakkad',
    'Thrissur',
    'Ernakulam',
    'Idukki',
    'Kottayam',
    'Alappuzha',
    'Pathanamthitta',
    'Kollam',
    'Thiruvananthapuram',
  ];

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.0),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Section: Greeting + Title + Actions
          _buildTopRow(context, state),
          const SizedBox(height: 10),

          // 2. Search Bar
          _buildSearchBar(),
          const SizedBox(height: 8),

          // 3. Dropdowns Row: All specialties ⌄ | 📍 All locations ⌄
          _buildDropdownsRow(context, state),
          const SizedBox(height: 8),

          // 4. Horizontal Scrollable Filter Pills with Badges
          _buildFilterPillsRow(state),
        ],
      ),
    );
  }

  Widget _buildTopRow(BuildContext context, AppState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GOOD MORNING, GOKUL',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2563EB),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Flexible(
                    child: Text(
                      'Doctors',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Shift ended · Great work today Gokul!'),
                          backgroundColor: Color(0xFF0F172A),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Text(
                        'End shift',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: () => ScriptsScreen.open(context, state),
              icon: const Icon(Icons.description_outlined,
                  size: 16, color: AppTheme.primary),
              label: const Text(
                'Scripts',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEAF4EF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ),
            const SizedBox(width: 8),
            _buildProfileButton(context, state),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileButton(BuildContext context, AppState state) {
    return Tooltip(
      message: 'Recruiter Profile',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ProfileScreen(state: state),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF8FAFC),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 22,
                  color: Color(0xFF1E293B),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: 9, height: 9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: widget.searchController,
              onChanged: widget.onSearchChanged,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                hintText:
                    'Search any doctor by name or phone. Press / to jump here',
                hintStyle: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (widget.searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                widget.searchController.clear();
                widget.onSearchChanged('');
              },
              child:
                  const Icon(Icons.cancel, size: 16, color: Color(0xFF94A3B8)),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdownsRow(BuildContext context, AppState state) {
    return Row(
      children: [
        // All specialties ⌄
        _buildDropdownPill(
          context: context,
          label: state.selectedSpecialty,
          hasValue: state.selectedSpecialty != 'All specialties',
          icon: null,
          onTap: () => _showOptionsSheet(
            context: context,
            title: 'Filter by Specialty',
            currentValue: state.selectedSpecialty,
            options: _specialties,
            onSelect: state.setSpecialty,
          ),
        ),
        const SizedBox(width: 8),

        // 📍 All locations ⌄
        _buildDropdownPill(
          context: context,
          label: state.selectedLocation,
          hasValue: state.selectedLocation != 'All locations',
          icon: Icons.location_on_outlined,
          onTap: () => _showOptionsSheet(
            context: context,
            title: 'Filter by Location',
            currentValue: state.selectedLocation,
            options: _locations,
            onSelect: state.setLocation,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownPill({
    required BuildContext context,
    required String label,
    required bool hasValue,
    required IconData? icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: hasValue ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasValue ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: const Color(0xFF475569)),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: hasValue ? FontWeight.w700 : FontWeight.w600,
                color: hasValue
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF334155),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 15,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPillsRow(AppState state) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filterPills.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final item = _filterPills[index];
          final isSelected = state.filterOwnership == item.key;

          if (item.isRemoved) {
            return InkWell(
              onTap: () => state.setOwnershipFilter(
                isSelected ? 'All doctors' : item.key,
              ),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE11D48)
                      : const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFE11D48)
                        : const Color(0xFFFECDD3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color:
                            isSelected ? Colors.white : const Color(0xFFE11D48),
                      ),
                    ),
                    if (item.count != null) ...[
                      const SizedBox(width: 5),
                      Text(
                        '${item.count}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFFE11D48),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return InkWell(
            onTap: () => state.setOwnershipFilter(
              isSelected ? 'All doctors' : item.key,
            ),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color:
                          isSelected ? Colors.white : const Color(0xFF334155),
                    ),
                  ),
                  if (item.count != null) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${item.count}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showOptionsSheet({
    required BuildContext context,
    required String title,
    required String currentValue,
    required List<String> options,
    required ValueChanged<String> onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, i) {
                    final opt = options[i];
                    final isCurrent = opt == currentValue;
                    return ListTile(
                      dense: true,
                      title: Text(
                        opt,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w500,
                          color: isCurrent
                              ? const Color(0xFF2563EB)
                              : const Color(0xFF334155),
                        ),
                      ),
                      trailing: isCurrent
                          ? const Icon(Icons.check,
                              size: 16, color: Color(0xFF2563EB))
                          : null,
                      onTap: () {
                        onSelect(opt);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
