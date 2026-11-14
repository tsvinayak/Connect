import '../models/doctor.dart';
import '../models/job.dart';
import '../models/associated_job.dart';
import '../models/task_item.dart';
import '../models/call_record.dart';

class SeedData {
  static List<Doctor> getDoctors() => [
        Doctor(
          id: 'd1',
          name: 'Dr. Ananya Menon',
          specialty: 'General Medicine',
          place: 'Kochi, Kerala',
          initials: 'AM',
          owner: 'You',
          plus: true,
          verified: true,
          next: 'Discuss shortlist with Lakeside Hospital',
          due: 'Due today',
          intent: 'Actively looking',
          experience: '6 years',
          preference: 'Kochi, Thrissur',
          candidate: true,
        ),
        Doctor(
          id: 'd2',
          name: 'Dr. Rahul Nair',
          specialty: 'Cardiology',
          place: 'Thrissur, Kerala',
          initials: 'RN',
          owner: 'Unclaimed',
          verified: true,
          next: 'Follow up on application progress',
          due: 'Overdue',
          intent: 'Passively looking',
          experience: '8 years',
          preference: 'Thrissur, Kochi',
          candidate: true,
        ),
        Doctor(
          id: 'd3',
          name: 'Dr. Meera Thomas',
          specialty: 'Paediatrics',
          place: 'Kottayam, Kerala',
          initials: 'MT',
          owner: 'You',
          verified: true,
          next: 'Share suitable paediatric vacancies',
          due: 'Tomorrow',
          intent: 'Actively looking',
          experience: '4 years',
          preference: 'Kottayam',
          candidate: true,
        ),
        Doctor(
          id: 'd4',
          name: 'Dr. Arjun Pillai',
          specialty: 'Anaesthesiology',
          place: 'Kozhikode, Kerala',
          initials: 'AP',
          owner: 'Unclaimed',
          plus: true,
          next: 'First conversation · understand preferences',
          due: 'Never called',
          intent: 'Exploring opportunities',
          experience: '5 years',
          preference: 'Kozhikode, Kannur',
          candidate: false,
        ),
        Doctor(
          id: 'd5',
          name: 'Dr. Neha Varma',
          specialty: 'General Medicine',
          place: 'Ernakulam, Kerala',
          initials: 'NV',
          owner: 'You',
          verified: true,
          next: 'Doctor requested no further contact',
          due: 'Do not call',
          dnc: true,
          intent: 'Not looking',
          experience: '7 years',
          preference: 'Ernakulam',
          candidate: true,
        ),
        Doctor(
          id: 'd6',
          name: 'Dr. Joseph Mathew',
          specialty: 'Radiology',
          place: 'Kannur, Kerala',
          initials: 'JM',
          owner: 'Unclaimed',
          verified: true,
          next: 'Check availability for hospital interview',
          due: 'Due today',
          intent: 'Actively looking',
          experience: '10 years',
          preference: 'Kannur, Kozhikode',
          candidate: true,
        ),
      ];

  static List<Job> getJobs() => [
        Job(
          id: 'j1',
          title: 'Consultant Physician',
          hospital: 'Lakeside Multispecialty Hospital',
          place: 'Kochi',
          specialty: 'General Medicine',
          salary: '₹1.5L – ₹2L / month',
          elite: true,
          open: true,
          score: 96,
          description:
              'Full-time consultant role in a multidisciplinary medicine team. Six-day schedule, with duty arrangements discussed at interview.',
          hr: 'Priya · HR Manager',
        ),
        Job(
          id: 'j2',
          title: 'Senior Consultant — General Medicine',
          hospital: 'Green Valley Medical Centre',
          place: 'Thrissur',
          specialty: 'General Medicine',
          salary: '₹1.8L – ₹2.4L / month',
          elite: false,
          open: true,
          score: 89,
          description:
              'Lead outpatient and inpatient general medicine services. Accommodation support available; final terms confirmed by the hospital.',
          hr: 'Arun · Recruitment',
        ),
        Job(
          id: 'j3',
          title: 'Consultant Cardiologist',
          hospital: 'Northshore Heart Institute',
          place: 'Thrissur',
          specialty: 'Cardiology',
          salary: '₹2.5L – ₹3.5L / month',
          elite: true,
          open: true,
          score: 94,
          description:
              'Cardiology consultant position with inpatient and outpatient responsibilities. Discuss procedural scope directly with the hospital.',
          hr: 'Devika · HR Lead',
        ),
        Job(
          id: 'j4',
          title: 'Consultant Paediatrician',
          hospital: 'Little Leaf Hospital',
          place: 'Kottayam',
          specialty: 'Paediatrics',
          salary: '₹1.3L – ₹1.8L / month',
          elite: true,
          open: true,
          score: 97,
          description:
              'Join the paediatrics team for outpatient clinics and inpatient care. On-call schedule to be agreed with the hospital.',
          hr: 'Susan · HR Manager',
        ),
        Job(
          id: 'j5',
          title: 'Consultant Anaesthesiologist',
          hospital: 'Westwood Medical Centre',
          place: 'Kozhikode',
          specialty: 'Anaesthesiology',
          salary: '₹1.6L – ₹2.2L / month',
          elite: true,
          open: true,
          score: 93,
          description:
              'Full-time anaesthesia position. The hospital will confirm theatre schedules, on-call duties and final terms.',
          hr: 'Kiran · HR Manager',
        ),
        Job(
          id: 'j6',
          title: 'Consultant Radiologist',
          hospital: 'Harbour Diagnostics',
          place: 'Kannur',
          specialty: 'Radiology',
          salary: 'Negotiable',
          elite: false,
          open: true,
          score: 95,
          description:
              'Consultant radiology position. Review the reporting scope and interview arrangements with the hospital.',
          hr: 'Reena · HR Lead',
        ),
      ];

  static List<AssociatedJob> getAssociatedJobs() => [
        AssociatedJob(
            id: 'a1',
            doctorId: 'd1',
            jobId: 'j1',
            stage: 'Shortlisted',
            official: 'SHORTLISTED'),
        AssociatedJob(
            id: 'a2',
            doctorId: 'd1',
            jobId: 'j2',
            stage: 'Applied',
            official: 'NEW'),
        AssociatedJob(
            id: 'a3',
            doctorId: 'd2',
            jobId: 'j3',
            stage: 'Applied',
            official: 'NEW'),
        AssociatedJob(
            id: 'a4',
            doctorId: 'd3',
            jobId: 'j4',
            stage: 'Interested',
            official: null),
        AssociatedJob(
            id: 'a5',
            doctorId: 'd5',
            jobId: 'j2',
            stage: 'Applied',
            official: 'NEW'),
        AssociatedJob(
            id: 'a6',
            doctorId: 'd6',
            jobId: 'j6',
            stage: 'Shortlisted',
            official: 'SHORTLISTED'),
      ];

  static List<TaskItem> getTasks() => [
        TaskItem(
            id: 't1',
            doctorId: 'd1',
            text: 'Discuss shortlist with Lakeside Hospital',
            due: 'Today'),
        TaskItem(
            id: 't2',
            doctorId: 'd2',
            text: 'Follow up on application progress',
            due: 'Overdue'),
        TaskItem(
            id: 't3',
            doctorId: 'd3',
            text: 'Share suitable paediatric vacancies',
            due: 'Tomorrow'),
      ];

  static List<NoteRecord> getNotes() => [
        NoteRecord(
          id: 'n1',
          doctorId: 'd1',
          text:
              'Currently in Kochi. Interested in a consultant role with predictable working hours. Asked us to check application progress.',
          date: 'Previous conversation',
        ),
      ];

  static const List<String> keralaDistricts = [
    'Alappuzha',
    'Ernakulam',
    'Idukki',
    'Kannur',
    'Kasaragod',
    'Kollam',
    'Kottayam',
    'Kozhikode',
    'Malappuram',
    'Palakkad',
    'Pathanamthitta',
    'Thiruvananthapuram',
    'Thrissur',
    'Wayanad'
  ];

  static const List<String> talkingPoints = [
    'Is this a convenient time to speak?',
    'Confirm current role and availability',
    'Discuss preferred location and work schedule',
    'Review relevant vacancies and applications',
    'Agree on the next step and follow-up'
  ];
}
