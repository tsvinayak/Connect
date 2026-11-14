import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/seed_data.dart';

class AddCandidateDialog extends StatefulWidget {
  final AppState state;

  const AddCandidateDialog({super.key, required this.state});

  static void show(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (ctx) => AddCandidateDialog(state: state),
    );
  }

  @override
  State<AddCandidateDialog> createState() => _AddCandidateDialogState();
}

class _AddCandidateDialogState extends State<AddCandidateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _expCtrl = TextEditingController(text: '5 years');
  String _selectedSpecialty = 'General Medicine';
  String _selectedPlace = 'Kochi, Kerala';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _expCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Row(
        children: [
          Icon(Icons.person_add_alt_1, color: AppTheme.primary, size: 22),
          SizedBox(width: 8),
          Text(
            'Add Candidate',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Doctor Name *',
                  hintText: 'e.g. Dr. Rajesh Kumar',
                  isDense: true,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedSpecialty,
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
                        child: Text(s, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) => setState(
                    () => _selectedSpecialty = v ?? _selectedSpecialty),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedPlace,
                decoration: const InputDecoration(
                    labelText: 'Location / District', isDense: true),
                items: SeedData.keralaDistricts
                    .map((d) => DropdownMenuItem(
                        value: '$d, Kerala',
                        child: Text('$d, Kerala',
                            style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _selectedPlace = v ?? _selectedPlace),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _expCtrl,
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              widget.state.addDoctor(
                name: _nameCtrl.text,
                specialty: _selectedSpecialty,
                place: _selectedPlace,
                experience:
                    _expCtrl.text.isNotEmpty ? _expCtrl.text : '3 years',
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Candidate ${_nameCtrl.text.trim()} added to your roster!'),
                  backgroundColor: AppTheme.primary,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Save Candidate'),
        ),
      ],
    );
  }
}
