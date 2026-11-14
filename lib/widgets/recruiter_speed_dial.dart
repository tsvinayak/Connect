import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/doctor.dart';
import '../data/seed_data.dart';

class RecruiterSpeedDial extends StatefulWidget {
  final AppState state;

  const RecruiterSpeedDial({super.key, required this.state});

  @override
  State<RecruiterSpeedDial> createState() => _RecruiterSpeedDialState();
}

class _RecruiterSpeedDialState extends State<RecruiterSpeedDial>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _animCtrl;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _expandAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      if (_isOpen) {
        _animCtrl.forward();
      } else {
        _animCtrl.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Action 1: Add Candidate
        ScaleTransition(
          scale: _expandAnim,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionLabel('Add Candidate'),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  heroTag: 'fab_add_candidate',
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  onPressed: () {
                    _toggle();
                    _showAddCandidateDialog(context);
                  },
                  child: const Icon(Icons.person_add_outlined, size: 18),
                ),
              ],
            ),
          ),
        ),

        // Action 2: Import Resume (ATS)
        ScaleTransition(
          scale: _expandAnim,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionLabel('Import Resume'),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  heroTag: 'fab_import_resume',
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  onPressed: () {
                    _toggle();
                    _showImportResumeDialog(context);
                  },
                  child: const Icon(Icons.upload_file_outlined, size: 18),
                ),
              ],
            ),
          ),
        ),

        // Action 3: Create Follow-Up
        ScaleTransition(
          scale: _expandAnim,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionLabel('Create Follow-Up'),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  heroTag: 'fab_create_followup',
                  backgroundColor: AppTheme.statusFollowUp,
                  foregroundColor: Colors.white,
                  onPressed: () {
                    _toggle();
                    _showCreateFollowUpDialog(context);
                  },
                  child: const Icon(Icons.alarm_add_outlined, size: 18),
                ),
              ],
            ),
          ),
        ),

        // Primary FAB
        FloatingActionButton(
          heroTag: 'fab_main_recruiter',
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onPressed: _toggle,
          child: AnimatedRotation(
            turns: _isOpen ? 0.125 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Icon(_isOpen ? Icons.close : Icons.add, size: 26),
          ),
        ),
      ],
    );
  }

  Widget _buildActionLabel(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  void _showAddCandidateDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final expCtrl = TextEditingController(text: '5 years');
    String selectedSpecialty = 'General Medicine';
    String selectedPlace = 'Kochi, Kerala';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.person_add_alt_1, color: AppTheme.primary, size: 22),
              SizedBox(width: 8),
              Text('Add Candidate',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Doctor Name *',
                      hintText: 'e.g. Dr. Rajesh Kumar',
                      isDense: true,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedSpecialty,
                    decoration: const InputDecoration(
                        labelText: 'Specialty', isDense: true),
                    items: const [
                      'General Medicine',
                      'Cardiology',
                      'Paediatrics',
                      'Anaesthesiology',
                      'Radiology',
                      'Orthopaedics',
                      'Dermatology',
                    ]
                        .map((s) => DropdownMenuItem(
                            value: s,
                            child:
                                Text(s, style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) => setDlgState(
                        () => selectedSpecialty = v ?? selectedSpecialty),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedPlace,
                    decoration: const InputDecoration(
                        labelText: 'Location / District', isDense: true),
                    items: SeedData.keralaDistricts
                        .map((d) => DropdownMenuItem(
                            value: '$d, Kerala',
                            child: Text('$d, Kerala',
                                style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) =>
                        setDlgState(() => selectedPlace = v ?? selectedPlace),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: expCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Experience',
                      hintText: 'e.g. 7 years',
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  widget.state.addDoctor(
                    name: nameCtrl.text,
                    specialty: selectedSpecialty,
                    place: selectedPlace,
                    experience:
                        expCtrl.text.isNotEmpty ? expCtrl.text : '3 years',
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Candidate ${nameCtrl.text.trim()} added to your active roster!'),
                      backgroundColor: AppTheme.primary,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Save Candidate'),
            ),
          ],
        ),
      ),
    );
  }

  void _showImportResumeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.document_scanner_outlined,
                color: Color(0xFF1565C0), size: 22),
            SizedBox(width: 8),
            Text('ATS Resume Parser',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Automated OCR & ATS Parsing API',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
            ),
            SizedBox(height: 8),
            Text(
              'Upload medical CVs in PDF or DOCX format. The recruitment engine automatically extracts candidate name, Medical Council registration, specialty, past hospital affiliations, and notice period.',
              style: TextStyle(
                  fontSize: 12, color: AppTheme.textMuted, height: 1.4),
            ),
            SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.cloud_upload_outlined,
                    size: 16, color: Color(0xFF1565C0)),
                SizedBox(width: 6),
                Text('Supported formats: PDF, DOCX (Max 15MB)',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Dismiss'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Resume parser backend endpoint ready for file picker upload integration.'),
                  backgroundColor: Color(0xFF1565C0),
                ),
              );
            },
            icon: const Icon(Icons.file_upload, size: 16),
            label: const Text('Select File'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateFollowUpDialog(BuildContext context) {
    Doctor? selectedDoctor =
        widget.state.doctors.isNotEmpty ? widget.state.doctors.first : null;
    final titleCtrl = TextEditingController(
        text: 'Check in regarding new hospital vacancies');
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Row(
            children: [
              Icon(Icons.alarm_add, color: AppTheme.statusFollowUp, size: 22),
              SizedBox(width: 8),
              Text('Schedule Follow-Up',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<Doctor>(
                  initialValue: selectedDoctor,
                  decoration: const InputDecoration(
                      labelText: 'Select Doctor *', isDense: true),
                  items: widget.state.doctors.where((d) => !d.dnc).map((d) {
                    return DropdownMenuItem(
                      value: d,
                      child: Text('${d.name} (${d.specialty})',
                          style: const TextStyle(fontSize: 12)),
                    );
                  }).toList(),
                  onChanged: (v) => setDlgState(() => selectedDoctor = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Follow-Up Objective *',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today,
                      size: 20, color: AppTheme.primary),
                  title: Text(
                    'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  trailing: const Text('Change',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700)),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (picked != null) {
                      setDlgState(() => selectedDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedDoctor != null &&
                    titleCtrl.text.trim().isNotEmpty) {
                  widget.state.createTask(
                    selectedDoctor!.id,
                    titleCtrl.text.trim(),
                    selectedDate,
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Follow-up scheduled with ${selectedDoctor!.name}!'),
                      backgroundColor: AppTheme.primary,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.statusFollowUp,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Schedule'),
            ),
          ],
        ),
      ),
    );
  }
}
