import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'choose_patient.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _otpC = TextEditingController();
  final _otpF = FocusNode();
  bool _sent = false;
  String get _otp => _otpC.text;
  int _secs = 42;
  Timer? _tick;
  static const _len = 6;

  bool get _phoneOk => _phone.text.length == 10;

  void _send() {
    FocusScope.of(context).unfocus();
    setState(() {
      _sent = true;
      _otpC.clear();
      _secs = 42;
    });
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_secs > 0) setState(() => _secs--);
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _otpF.requestFocus();
    });
  }

  void _verify() {
    AppState.i.phone = _phone.text.trim();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ChoosePatientScreen()));
  }

  @override
  void dispose() {
    _tick?.cancel();
    _phone.dispose();
    _otpC.dispose();
    _otpF.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Column(children: [
        // hero
        SizedBox(
          height: 250 + mq.padding.top - 20,
          child: Stack(fit: StackFit.expand, children: [
            const Positioned.fill(child: HeaderPaint()),
            Padding(
              padding: EdgeInsets.fromLTRB(28, mq.padding.top + 20, 28, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 24, offset: const Offset(0, 10)),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Image.asset('assets/icon/logo.png', fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Welcome to', style: ts(15, color: Colors.white.withValues(alpha: .85))),
                Text('Santhwana Hospital', style: ts(27, w: FontWeight.w800, color: Colors.white, ls: -.6, h: 1.15)),
                const SizedBox(height: 6),
                Text('Sign in with your mobile number', style: ts(13.5, color: Colors.white.withValues(alpha: .8))),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _sent ? _otpStage() : _phoneStage(),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _phoneStage() => Column(key: const ValueKey('phone'), crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Mobile number', style: ts(19, w: FontWeight.w800)),
        const SizedBox(height: 6),
        Text("We'll send a 6-digit OTP to verify it's you.", style: ts(13.5, color: C.mute, h: 1.5)),
        const SizedBox(height: 22),
        Field(
          Icons.phone_iphone_rounded,
          'Phone number',
          controller: _phone,
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          hint: 'Enter 10-digit number',
          focused: true,
          onChanged: (_) => setState(() {}),
          prefix: Padding(
            padding: const EdgeInsets.only(right: 8, top: 10),
            child: Text('+91', style: ts(15.5, w: FontWeight.w700, color: C.mute)),
          ),
        ),
        const SizedBox(height: 18),
        Btn('Send OTP', icon: Icons.chevron_right_rounded, trailing: true, onTap: _phoneOk ? _send : null),
        const SizedBox(height: 22),
        Center(
          child: Text.rich(
            TextSpan(style: ts(11.5, color: C.mute, h: 1.5), children: [
              const TextSpan(text: 'By continuing you agree to our '),
              TextSpan(text: 'Terms', style: ts(11.5, w: FontWeight.w700, color: C.p)),
              const TextSpan(text: ' & '),
              TextSpan(text: 'Privacy Policy', style: ts(11.5, w: FontWeight.w700, color: C.p)),
            ]),
            textAlign: TextAlign.center,
          ),
        ),
      ]);

  Widget _otpStage() {
    final done = _otp.length == _len;
    return Column(key: const ValueKey('otp'), crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Verify OTP', style: ts(19, w: FontWeight.w800)),
      const SizedBox(height: 6),
      Text.rich(TextSpan(style: ts(13.5, color: C.mute, h: 1.5), children: [
        const TextSpan(text: 'Enter the code sent to '),
        TextSpan(text: '+91 ${_phone.text.trim()}', style: ts(13.5, w: FontWeight.w700)),
      ])),
      const SizedBox(height: 22),
      GestureDetector(
        onTap: () => _otpF.requestFocus(),
        behavior: HitTestBehavior.opaque,
        child: Stack(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var i = 0; i < _len; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 48,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i < _otp.length ? C.pXL : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: i <= _otp.length && (i < _otp.length || _otpF.hasFocus) ? C.p : C.line, width: 1.5),
                ),
                child: Text(i < _otp.length ? _otp[i] : '', style: ts(22, w: FontWeight.w800, color: C.pD)),
              ),
          ]),
          // invisible field that captures typing / SMS autofill
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _otpC,
                focusNode: _otpF,
                keyboardType: TextInputType.number,
                maxLength: _len,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                showCursor: false,
                enableInteractiveSelection: false,
                decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (_otp.length == _len) _verify();
                },
              ),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        GestureDetector(
          onTap: () => setState(() {
            _sent = false;
            _tick?.cancel();
          }),
          child: Text('Change number', style: ts(12.5, w: FontWeight.w700, color: C.p)),
        ),
        _secs > 0
            ? Text('Resend in 00:${_secs.toString().padLeft(2, '0')}', style: ts(12.5, w: FontWeight.w600, color: C.mute))
            : GestureDetector(onTap: _send, child: Text('Resend OTP', style: ts(12.5, w: FontWeight.w700, color: C.p))),
      ]),
      const SizedBox(height: 22),
      Btn('Verify & continue', icon: Icons.check_rounded, onTap: done ? _verify : null),
    ]);
  }
}
