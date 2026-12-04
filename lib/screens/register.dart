import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _addr = TextEditingController();
  final _pin = TextEditingController();
  final _email = TextEditingController();
  final _vssc = TextEditingController();
  DateTime? _dob;
  int _gender = 0;
  int _rel = 1;
  bool _isVssc = false;

  static const _genders = ['Male', 'Female', 'Other'];
  static const _rels = ['Self', 'Spouse', 'Child', 'Parent', 'Other'];
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  bool get _valid => _name.text.trim().length > 2 && _dob != null && _addr.text.trim().isNotEmpty && _pin.text.trim().length == 6;

  int _age(DateTime d) {
    final n = DateTime(2026, 12, 4);
    var a = n.year - d.year;
    if (n.month < d.month || (n.month == d.month && n.day < d.day)) a--;
    return a;
  }

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime(2026, 12, 4),
      builder: (c, child) => Theme(data: Theme.of(c).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: C.p, primary: C.p)), child: child!),
    );
    if (d != null) setState(() => _dob = d);
  }

  void _submit() {
    final d = _dob!;
    final age = _age(d);
    final avatar = age < 18 ? 'a-p3' : (_gender == 1 ? 'a-p2' : 'a-p1');
    AppState.i.addPatient(Patient(
      _name.text.trim(),
      'Pending',
      age,
      _genders[_gender],
      '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}',
      avatar,
      pending: true,
    ));
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(color: C.greenL, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: C.green, size: 40),
            ),
            const SizedBox(height: 16),
            Text('Registration submitted', style: ts(19, w: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('${_name.text.trim()} has been registered. Your UHID will be generated once the clinic verifies the details.',
                textAlign: TextAlign.center, style: ts(13, color: C.mute, h: 1.55)),
            const SizedBox(height: 20),
            Btn('Done', onTap: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            }),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _addr, _pin, _email, _vssc]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      body: Column(children: [
        SizedBox(
          height: mq.padding.top + 64,
          child: GradientHeader(bottom: 10, child: const HeaderBar('Register new patient')),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              const InfoNote('For new patients only. Existing patients are already listed under your mobile number.', icon: Icons.person_add_alt_1_rounded),
              const SizedBox(height: 18),
              sectionLabel('PATIENT DETAILS'),
              Field(Icons.person_rounded, 'Full name *', controller: _name, hint: 'As per ID proof', onChanged: (_) => setState(() {})),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _pickDob,
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.line, width: 1.5)),
                  child: Row(children: [
                    const Icon(Icons.cake_rounded, size: 20, color: C.mute),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Date of birth *', style: ts(11, w: FontWeight.w600, color: C.mute)),
                        Text(
                          _dob == null ? 'Select date' : '${_dob!.day} ${_months[_dob!.month - 1]} ${_dob!.year}  ·  ${_age(_dob!)} yrs',
                          style: ts(15.5, w: FontWeight.w600, color: _dob == null ? const Color(0xFF9BB0B2) : C.ink),
                        ),
                      ]),
                    ),
                    const Icon(Icons.calendar_month_rounded, size: 20, color: C.mute),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              sectionLabel('GENDER'),
              _chips(_genders, _gender, (i) => setState(() => _gender = i)),
              const SizedBox(height: 16),
              sectionLabel('RELATION TO YOU'),
              _chips(_rels, _rel, (i) => setState(() => _rel = i)),
              const SizedBox(height: 20),
              sectionLabel('CONTACT & ADDRESS'),
              Field(Icons.home_rounded, 'Address *', controller: _addr, hint: 'House name / no., street, place', maxLines: 3, onChanged: (_) => setState(() {})),
              const SizedBox(height: 12),
              Field(Icons.pin_drop_rounded, 'PIN code *', controller: _pin, hint: '6-digit PIN', keyboard: TextInputType.number, onChanged: (_) => setState(() {})),
              const SizedBox(height: 12),
              Field(Icons.mail_rounded, 'Email (optional)', controller: _email, hint: 'name@example.com', keyboard: TextInputType.emailAddress),
              const SizedBox(height: 20),
              sectionLabel('VSSC MEMBER?'),
              Row(children: [
                Expanded(child: _yesNo('Yes', true)),
                const SizedBox(width: 10),
                Expanded(child: _yesNo('No', false)),
              ]),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                alignment: Alignment.topCenter,
                child: _isVssc
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Field(Icons.badge_rounded, 'VSSC ID / Employee no.', controller: _vssc, hint: 'Enter VSSC ID'),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 14),
              Text('Fields marked * are required.', style: ts(11.5, color: C.mute)),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + mq.padding.bottom),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.line))),
          child: Btn('Register patient', icon: Icons.check_rounded, onTap: _valid ? _submit : null),
        ),
      ]),
    );
  }

  Widget _chips(List<String> items, int sel, ValueChanged<int> on) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < items.length; i++)
          GestureDetector(
            onTap: () => on(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: i == sel ? C.p : Colors.white,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: i == sel ? C.p : C.line, width: 1.5),
              ),
              child: Text(items[i], style: ts(13, w: FontWeight.w600, color: i == sel ? Colors.white : const Color(0xFF41595D))),
            ),
          ),
      ]);

  Widget _yesNo(String t, bool v) {
    final on = _isVssc == v;
    return GestureDetector(
      onTap: () => setState(() => _isVssc = v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? C.pL : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: on ? C.p : C.line, width: 1.5),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: on ? C.p : C.mute),
          const SizedBox(width: 8),
          Text(t, style: ts(14.5, w: FontWeight.w700, color: on ? C.pD : C.ink)),
        ]),
      ),
    );
  }
}
