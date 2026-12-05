import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'script_details_screen.dart';

class ScriptsScreen extends StatelessWidget {
  final AppState state;

  const ScriptsScreen({super.key, required this.state});

  static void open(BuildContext context, AppState state) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 19,
                color: Color(0xFF0F172A),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Recruiter Scripts',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          body: SafeArea(
            child: ScriptsScreen(state: state),
          ),
        ),
      ),
    );
  }

  // Section 1: Default Scripts
  static const ScriptItemModel _doctorCallScript = ScriptItemModel(
    id: 'doc_call_script',
    title: 'Doctor Call Script',
    section: 'Default Scripts',
    version: 'v1.2',
    description:
        'Standard candidate outreach and telephonic qualification protocol for medical recruiters.',
    dialogue:
        'Good morning/afternoon Dr. {{doctorName}}, this is {{associateName}} from Zerotonin Healthcare Recruitment. We specialize in verified senior consultant placements across Kerala multispecialty hospitals, including Lakeside Hospital in Kochi.\n\nWe noticed your clinical background in {{specialty}} and wanted to check if this is a convenient moment for a brief 2-minute conversation regarding upcoming consultant vacancies?',
    questions: [
      'Is this a convenient time to speak with Dr. {{doctorName}}?',
      'Confirm current clinical role in {{specialty}} and hospital attachment',
      'Discuss preferred Kerala district location and work schedule expectations',
      'Review relevant {{specialty}} vacancies and applications',
      'Agree on the next step and follow-up with {{associateName}}',
    ],
    complianceNotes: [
      'Always verify call convenience before pitching any opening.',
      'Check current employment status and confidentiality requirements.',
      'Confirm preferred Kerala districts (Ernakulam, Thrissur, Kozhikode, etc.).',
      'Obtain explicit doctor consent before saving application details.',
    ],
  );

  // Section 2: Specialty Questions
  static const List<ScriptItemModel> _specialtyQuestions = [
    ScriptItemModel(
      id: 'spec_any_other',
      title: 'Any Other Specialty',
      section: 'Specialty Questions',
      version: 'v1.0',
      description:
          'Universal clinical qualification framework for medical, surgical, and allied specialties.',
      questions: [
        'What is your current clinical designation and primary hospital attachment in Kerala?',
        'What are your primary clinical focus areas and typical weekly OPD / IPD case volumes in {{specialty}}?',
        'Are you seeking a full-time consultant role, visiting attachment, or department head role?',
        'Which Kerala districts are within your preferred commuting or relocation radius?',
        'What is your expected compensation structure and standard notice period?',
      ],
      complianceNotes: [
        'Use when candidate specialty does not have a dedicated pre-formatted protocol.',
        'Document specific sub-specialty fellowship certifications in candidate notes.',
      ],
    ),
    ScriptItemModel(
      id: 'spec_anaesthesiology',
      title: 'Anaesthesiology',
      section: 'Specialty Questions',
      version: 'v1.1',
      description:
          'Qualification questions covering OT cases, surgical ICU coverage, and emergency on-call.',
      questions: [
        'What is your experience in managing major surgical ICU and critical care cases?',
        'Do you have specialized exposure to neuro, cardiac, or pediatric anaesthesia?',
        'What are your preferences regarding emergency on-call rotations and night cover in Kerala hospitals?',
        'Experience with ultrasound-guided nerve blocks and modern regional anaesthesia techniques?',
        'What OT case volumes and surgical specialties do you work with currently?',
      ],
      complianceNotes: [
        'Hospitals frequently require round-the-clock emergency casualty coverage.',
        'Clarify if candidate prefers standalone critical care vs. operative OT anaesthesia.',
      ],
    ),
    ScriptItemModel(
      id: 'spec_cardiology',
      title: 'Cardiology',
      section: 'Specialty Questions',
      version: 'v1.0',
      description:
          'Diagnostic, non-invasive, and interventional cardiology candidate assessment.',
      questions: [
        'Is your primary clinical focus in non-invasive diagnostics or interventional cardiology?',
        'What is your average monthly volume for primary and elective coronary interventions (PCI)?',
        'Experience with complex coronary interventions, imaging (IVUS/OCT), or electrophysiology?',
        'What are your expectations regarding CCU management and 24/7 primary angioplasty cover?',
        'Preferred cath lab setup, equipment tier, and hospital support infrastructure in Kerala?',
      ],
      complianceNotes: [
        'Verify state medical council registration and DM/DNB Cardiology recognition.',
        'Ask about team requirements (dedicated cath lab technicians, perfusionists).',
      ],
    ),
    ScriptItemModel(
      id: 'spec_radiology',
      title: 'Radiology',
      section: 'Specialty Questions',
      version: 'v1.0',
      description:
          'Cross-sectional imaging, MRI/CT case reporting, and ultrasound qualification.',
      questions: [
        'Which imaging modalities represent your primary clinical workload (MRI, CT, USG, X-Ray)?',
        'What is your average daily reporting volume for 1.5T/3T MRI and multislice CT scans?',
        'Do you perform non-vascular image-guided interventions (biopsies, FNAC, drainage)?',
        'Do you have a subspecialty interest (e.g. Musculoskeletal, Neuro, or Fetal Imaging)?',
        'Are you open to on-site hospital reporting, or do you require hybrid teleradiology options?',
      ],
      complianceNotes: [
        'Check specific PACS/RIS familiarity and reporting turnaround commitments.',
        'Clarify night call reading requirements with prospective hospital.',
      ],
    ),
    ScriptItemModel(
      id: 'spec_gen_med',
      title: 'General Medicine',
      section: 'Specialty Questions',
      version: 'v1.0',
      description:
          'Internal medicine, acute care, diabetic management, and inpatient admissions.',
      questions: [
        'What is your current daily OPD consultation volume and inpatient bed occupancy?',
        'Experience with acute medical ICU emergencies and multi-organ failure management in {{specialty}}?',
        'Do you have subspecialty interests in diabetology, rheumatology, or infectious diseases?',
        'What is your preferred balance between OPD clinics and IPD ward rounds?',
        'Are you interested in academic teaching (DNB program) or clinical leadership roles?',
      ],
      complianceNotes: [
        'General Medicine consultants often anchor hospital emergency admissions in Kerala.',
        'Confirm if candidate has private clinic commitments in addition to hospital hours.',
      ],
    ),
    ScriptItemModel(
      id: 'spec_paediatrics',
      title: 'Paediatrics',
      section: 'Specialty Questions',
      version: 'v1.0',
      description:
          'General pediatrics, neonatal care (NICU Level III), and pediatric emergencies.',
      questions: [
        'What is your experience with Level II/III NICU management and neonatal resuscitation?',
        'What are your average daily pediatric OPD consultation numbers?',
        'Do you have subspecialty training or interest in pediatric allergy, neurology, or cardiology?',
        'What is your availability for pediatric emergency admissions and night call rotas?',
        'Experience managing comprehensive childhood vaccination clinics and growth tracking?',
      ],
      complianceNotes: [
        'Verify NALS/PALS certification currency.',
        'High demand in peripheral district hospitals across Ernakulam and Thrissur.',
      ],
    ),
    ScriptItemModel(
      id: 'spec_orthopaedics',
      title: 'Orthopaedics',
      section: 'Specialty Questions',
      version: 'v1.0',
      description:
          'Trauma surgery, arthroplasty (joint replacement), arthroscopy, and spine.',
      questions: [
        'What is your surgical focus: Joint Replacement, Sports Medicine/Arthroscopy, Trauma, or Spine?',
        'What is your monthly surgical volume for primary knee and hip arthroplasties?',
        'Experience managing high-velocity poly-trauma and emergency orthopaedic fixations?',
        'What are your OT setup expectations (laminar airflow, C-arm, navigation systems)?',
        'Are you seeking an independent consultant unit or collaborative group practice?',
      ],
      complianceNotes: [
        'Confirm availability for emergency trauma on-call rosters.',
        'Verify implant brand preferences and hospital procurement flexibility.',
      ],
    ),
  ];

  void _onTapScript(BuildContext context, ScriptItemModel script) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScriptDetailsScreen(
          script: script,
          doctor: state.selectedDoctor,
          associateName: 'Gokul V.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. SECTION 1: Default Scripts
          _buildSectionHeader(
            title: 'Default Scripts',
            count: 1,
            icon: Icons.bookmark_border_rounded,
          ),
          const SizedBox(height: 8),
          _buildScriptTile(context, _doctorCallScript),
          const SizedBox(height: 20),

          // 2. SECTION 2: Specialty Questions
          _buildSectionHeader(
            title: 'Specialty Questions',
            count: _specialtyQuestions.length,
            icon: Icons.medical_services_outlined,
          ),
          const SizedBox(height: 8),
          ..._specialtyQuestions.map((s) => _buildScriptTile(context, s)),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required int count,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF2563EB)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2563EB),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScriptTile(BuildContext context, ScriptItemModel script) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onTapScript(context, script),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Icon(
                    script.section == 'Default Scripts'
                        ? Icons.description_outlined
                        : Icons.help_outline_rounded,
                    size: 18,
                    color: const Color(0xFF334155),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              script.title,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (script.version != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: const Color(0xFFCBD5E1)),
                              ),
                              child: Text(
                                script.version!,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        script.description,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
