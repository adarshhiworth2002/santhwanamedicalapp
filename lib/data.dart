import 'package:flutter/material.dart';

import 'widgets.dart';

// ======================================================================
// Hard-coded demo data (same sample data as the HTML design).
// Replace with Odoo API calls later.
// ======================================================================

class Patient {
  final String name, uhid, gender, dob, avatar;
  final int age;
  final bool pending;
  const Patient(this.name, this.uhid, this.age, this.gender, this.dob, this.avatar, {this.pending = false});
}

class Doctor {
  final String name, qual, dept, avatar, next;
  final double rating;
  final int years;
  final bool today;
  const Doctor(this.name, this.qual, this.dept, this.avatar, this.rating, this.years, this.next, {this.today = true});
}

class Dept {
  final String name, blurb, hours;
  final IconData icon;
  final Tone tone;
  final String avail;
  final bool availToday;
  const Dept(this.name, this.icon, this.tone, this.avail, this.availToday, this.blurb, this.hours);

  List<Doctor> get doctors => kDoctors.where((d) => d.dept == name).toList();
}

class Appt {
  final String id, doctor, dept, reason, date, time, avatar;
  final int? token;
  String status; // confirmed | pending | completed | cancelled
  Appt(this.id, this.doctor, this.dept, this.reason, this.date, this.time, this.avatar, this.status, {this.token});
}

class Visit {
  final String date, type, title, doctor;
  final List<(IconData, String)> chips;
  const Visit(this.date, this.type, this.title, this.doctor, this.chips);
}

class Med {
  final String name, sig;
  final bool morning, noon, night;
  const Med(this.name, this.sig, {this.morning = false, this.noon = false, this.night = false});
}

class Param {
  final String name, ref, value;
  final bool high;
  const Param(this.name, this.ref, this.value, {this.high = false});
}

class Report {
  final String title, date, by, kind; // kind: lab | xray | ct | mri | audiology
  final bool ready;
  final List<Param> params;
  final String? note;
  const Report(this.title, this.date, this.by, this.kind, {this.ready = true, this.params = const [], this.note});
}

class Bill {
  final String title, sub, amount, status, cat; // status: Paid | Unpaid | Credit
  final IconData icon;
  final Tone tone;
  const Bill(this.title, this.sub, this.amount, this.status, this.cat, this.icon, this.tone);
}

// ---------------------------------------------------------------- state
class AppState extends ChangeNotifier {
  static final AppState i = AppState._();
  AppState._();

  final List<Patient> patients = [
    const Patient('Ravi Kumar', 'SC-021478', 52, 'Male', '12 / 05 / 1974', 'a-p1'),
    const Patient('Sheela Kumar', 'SC-021479', 48, 'Female', '03 / 09 / 1978', 'a-p2'),
    const Patient('Arjun Kumar', 'SC-030211', 14, 'Male', '21 / 02 / 2012', 'a-p3'),
  ];
  int current = 0;
  Patient get patient => patients[current];

  int tab = 0;
  String phone = '98470 12345';

  void setTab(int t) {
    tab = t;
    notifyListeners();
  }

  void select(int i) {
    current = i;
    notifyListeners();
  }

  void addPatient(Patient p) {
    patients.add(p);
    notifyListeners();
  }

  final List<Appt> appts = [
    Appt('OP-2026-8841', 'Dr. Anitha Menon', 'General Medicine', 'Follow-up', 'Today, 4 Dec', '04:30 PM', 'a-d1', 'confirmed', token: 14),
    Appt('REQ-2026-0457', 'Dr. Priya Varma', 'Audiology', 'Hearing test', 'Mon, 7 Dec', '11:30 AM', 'a-d3', 'pending'),
    Appt('OP-2026-7102', 'Dr. Anitha Menon', 'General Medicine', 'Diabetes follow-up', '12 Nov', '10:20 AM', 'a-d1', 'completed', token: 6),
    Appt('OP-2026-6410', 'Dr. Suresh Nair', 'ENT', 'Acute sinusitis', '02 Oct', '11:00 AM', 'a-d2', 'completed', token: 9),
    Appt('OP-2026-6012', 'Dr. Rajesh Pillai', 'Orthopaedics', 'Knee pain', '20 Oct', '02:00 PM', 'a-d4', 'cancelled'),
  ];

  void addAppt(Appt a) {
    appts.insert(0, a);
    notifyListeners();
  }

  void cancel(Appt a) {
    a.status = 'cancelled';
    notifyListeners();
  }
}

// ---------------------------------------------------------------- departments / doctors
const kDepts = <Dept>[
  Dept('General Medicine', Icons.medical_services_rounded, Tone.p, 'Today', true, 'Primary care, diabetes, BP and fever clinics', 'OP 9:00 AM – 5:00 PM · Mon–Sat'),
  Dept('ENT', Icons.hearing_rounded, Tone.b, 'Today', true, 'Ear, nose & throat care', 'OP 9:00 AM – 5:00 PM · Mon–Sat'),
  Dept('Audiology', Icons.graphic_eq_rounded, Tone.v, 'Next: Mon', false, 'Hearing tests and hearing-aid fitting', 'OP 10:00 AM – 4:00 PM · Mon–Fri'),
  Dept('Orthopaedics', Icons.accessibility_new_rounded, Tone.a, 'Today', true, 'Bone, joint and spine care', 'OP 2:00 PM – 6:00 PM · Mon–Sat'),
  Dept('Paediatrics', Icons.child_care_rounded, Tone.r, 'Today', true, 'Child health and vaccinations', 'OP 9:00 AM – 5:00 PM · Mon–Sat'),
  Dept('Ophthalmology', Icons.visibility_rounded, Tone.g, 'Next: Tue', false, 'Eye check-ups and treatment', 'OP 10:00 AM – 1:00 PM · Tue, Thu'),
];

const kDoctors = <Doctor>[
  Doctor('Dr. Anitha Menon', 'MBBS, MD · General Medicine', 'General Medicine', 'a-d1', 4.8, 14, 'Today 4:30 PM'),
  Doctor('Dr. Vijay Rao', 'MBBS, MD · Diabetologist', 'General Medicine', 'a-d2', 4.7, 10, 'Today 5:00 PM'),
  Doctor('Dr. Lakshmi Nair', 'MBBS, DNB · Family medicine', 'General Medicine', 'a-d3', 4.6, 8, 'Sat 10:00 AM', today: false),
  Doctor('Dr. Thomas George', 'MD · Internal medicine', 'General Medicine', 'a-d4', 4.8, 20, 'Mon 9:30 AM', today: false),
  Doctor('Dr. Suresh Nair', 'MS ENT · Ear & sinus surgeon', 'ENT', 'a-d2', 4.9, 18, 'Today 4:30 PM'),
  Doctor('Dr. Meera Iyer', 'MS ENT · Paediatric ENT', 'ENT', 'a-d3', 4.8, 11, 'Today 5:00 PM'),
  Doctor('Dr. Arun Das', 'DNB ENT · Head & neck', 'ENT', 'a-d4', 4.6, 15, 'Mon 9:30 AM', today: false),
  Doctor('Dr. Priya Varma', 'MASLP · Audiologist', 'Audiology', 'a-d3', 4.7, 9, 'Mon 11:30 AM', today: false),
  Doctor('Dr. Kiran Menon', 'MASLP · Speech & hearing', 'Audiology', 'a-d2', 4.5, 7, 'Tue 10:00 AM', today: false),
  Doctor('Dr. Rajesh Pillai', 'MS Ortho · Joint replacement', 'Orthopaedics', 'a-d4', 4.6, 12, 'Today 3:00 PM'),
  Doctor('Dr. Sanjay Kurup', 'MS Ortho · Spine surgeon', 'Orthopaedics', 'a-d2', 4.7, 16, 'Today 3:40 PM'),
  Doctor('Dr. Divya Menon', 'MD Paediatrics', 'Paediatrics', 'a-d1', 4.9, 10, 'Today 4:00 PM'),
  Doctor('Dr. Rahul Pai', 'DCH · Child specialist', 'Paediatrics', 'a-d2', 4.6, 6, 'Sat 10:20 AM', today: false),
  Doctor('Dr. Neha Shetty', 'MS Ophthalmology', 'Ophthalmology', 'a-d3', 4.7, 9, 'Tue 10:00 AM', today: false),
  Doctor('Dr. Ashok Varghese', 'MS, FRCS · Cataract surgeon', 'Ophthalmology', 'a-d4', 4.8, 22, 'Tue 11:00 AM', today: false),
];

// ---------------------------------------------------------------- visits / records
const kVisits = <Visit>[
  Visit('12 NOV 2026', 'OP', 'Type 2 Diabetes – follow-up', 'Dr. Anitha Menon · General Medicine',
      [(Icons.medication_rounded, '4 medicines'), (Icons.water_drop_rounded, '2 tests')]),
  Visit('02 OCT 2026', 'OP', 'Acute sinusitis', 'Dr. Suresh Nair · ENT',
      [(Icons.medication_rounded, '3 medicines'), (Icons.document_scanner_rounded, 'X-ray PNS')]),
  Visit('14–18 AUG 2026', 'IP', 'Septoplasty (inpatient)', 'Dr. Suresh Nair · OT & Ward',
      [(Icons.description_rounded, 'Discharge summary')]),
  Visit('03 JUL 2026', 'OP', 'Hearing assessment', 'Dr. Priya Varma · Audiology',
      [(Icons.hearing_rounded, 'Audiometry')]),
];

const kMeds = <Med>[
  Med('Metformin 500 mg', '1 tablet · after food · 30 days', morning: true, night: true),
  Med('Glimepiride 1 mg', '1 tablet · before breakfast · 30 days', morning: true),
  Med('Vitamin B12 500 mcg', '1 tablet · after lunch · 30 days', noon: true),
  Med('Atorvastatin 10 mg', '1 tablet · after dinner · 30 days', night: true),
];

const kReports = <Report>[
  Report('HbA1c & Lipid profile', '2 Dec 2026', 'Dr. A. Menon', 'lab', params: [
    Param('HbA1c', 'Ref: 4.0 – 5.6 %', '6.8 %', high: true),
    Param('Total cholesterol', 'Ref: < 200 mg/dL', '176 mg/dL'),
    Param('LDL', 'Ref: < 100 mg/dL', '92 mg/dL'),
    Param('Triglycerides', 'Ref: < 150 mg/dL', '168 mg/dL', high: true),
  ]),
  Report('CBC & ESR', 'Today', 'Sample collected', 'lab', ready: false),
  Report('X-Ray Chest PA', '28 Nov 2026', 'Radiology', 'xray',
      note: 'Impression: Lung fields clear. Heart size normal. No pleural effusion.'),
  Report('CT PNS (Coronal)', '03 Oct 2026', 'Radiology', 'ct',
      note: 'Impression: Mild mucosal thickening in both maxillary sinuses.'),
  Report('MRI Brain – Plain', '10 Sep 2026', 'Radiology', 'mri',
      note: 'Impression: No acute intracranial abnormality.'),
  Report('Pure Tone Audiometry', '03 Jul 2026', 'Audiology', 'audiology',
      note: 'Impression: Mild bilateral high-frequency sensorineural hearing loss.'),
];

// ---------------------------------------------------------------- payments
const kBills = <Bill>[
  Bill('IP Final bill', '18 Aug · Billed', '₹1,850', 'Unpaid', 'IP', Icons.bed_rounded, Tone.r),
  Bill('X-Ray Chest PA', '28 Nov · Cash', '₹450', 'Paid', 'Scan', Icons.document_scanner_rounded, Tone.v),
  Bill('Pharmacy', '12 Nov · Cash', '₹640', 'Paid', 'Pharmacy', Icons.medication_rounded, Tone.a),
  Bill('Laboratory', '12 Nov · Card', '₹980', 'Paid', 'Lab', Icons.water_drop_rounded, Tone.b),
  Bill('Consultation', '12 Nov · Wallet', '₹300', 'Paid', 'OP', Icons.description_rounded, Tone.p),
  Bill('Wallet top-up', '05 Nov · UPI at counter', '+₹1,000', 'Credit', 'Wallet', Icons.account_balance_wallet_rounded, Tone.g),
];

// ---------------------------------------------------------------- vitals
const kMonths = ['Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

class VitalSeries {
  final String key, title, unit, trend;
  final bool good;
  final List<List<double>> series;
  final List<String> names;
  final List<Color> colors;
  final double min, max;
  const VitalSeries(this.key, this.title, this.unit, this.trend, this.good, this.series, this.names, this.colors, this.min, this.max);
}

const kVitals = <VitalSeries>[
  VitalSeries('BP', 'BLOOD PRESSURE', 'mmHg', '▼ Improving', true, [
    [138, 134, 132, 130, 131, 128, 128],
    [88, 86, 85, 84, 84, 82, 82],
  ], ['Systolic', 'Diastolic'], [C_red, C_blue], 70, 150),
  VitalSeries('Sugar', 'FASTING SUGAR', 'mg/dL', '▼ Improving', true, [
    [156, 148, 140, 132, 125, 118, 112],
  ], ['Fasting'], [C_amber], 90, 170),
  VitalSeries('Weight', 'WEIGHT', 'kg', '▼ 4 kg', true, [
    [76, 75.5, 75, 74, 73.5, 72.5, 72],
  ], ['Weight'], [C_blue], 68, 78),
  VitalSeries('Pulse', 'PULSE', 'bpm', '● Stable', false, [
    [82, 80, 78, 79, 76, 75, 76],
  ], ['Pulse'], [C_green], 65, 90),
];

const C_red = Color(0xFFE5484D);
const C_blue = Color(0xFF2F6FED);
const C_amber = Color(0xFFF59E0B);
const C_green = Color(0xFF0F766E);

// ---------------------------------------------------------------- notifications
const kNotifs = <(IconData, Tone, String, String, bool, bool)>[
  (Icons.calendar_month_rounded, Tone.p, 'Appointment today at 4:30 PM', 'Dr. Anitha Menon · Token #14. Please arrive 10 minutes early.', true, true),
  (Icons.water_drop_rounded, Tone.b, 'Lab report ready', 'HbA1c & Lipid profile is available to view.', true, true),
  (Icons.check_rounded, Tone.g, 'Request received', 'Your request for Dr. Priya Varma, Mon 7 Dec 11:30 AM is awaiting confirmation.', false, false),
  (Icons.medication_rounded, Tone.a, 'Medicine reminder', 'Metformin 500 mg after dinner.', false, false),
  (Icons.info_outline_rounded, Tone.r, 'Outstanding bill', '₹1,850 for IP Final bill. Please settle at the billing counter.', false, false),
];
