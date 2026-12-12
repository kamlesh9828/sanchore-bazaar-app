import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/worker_api.dart';

/// Inline registration OTP UI. Pending state is kept in memory so navigating
/// away from and back to a registration screen does not restart the cooldown.
class RegistrationOtpSection extends StatefulWidget {
  final String email;

  const RegistrationOtpSection({super.key, required this.email});

  static final Map<String, DateTime> _resendAt = {};
  static final Map<String, DateTime> _verifiedUntil = {};
  static final Map<String, DateTime> _otpExpiresAt = {};
  static final Set<String> _sent = {};

  static bool isVerified(String email) {
    final key = email.trim().toLowerCase();
    final until = _verifiedUntil[key];
    if (until == null || !until.isAfter(DateTime.now())) {
      _verifiedUntil.remove(key);
      return false;
    }
    return true;
  }

  @override
  State<RegistrationOtpSection> createState() => _RegistrationOtpSectionState();
}

class _RegistrationOtpSectionState extends State<RegistrationOtpSection> {
  final _otp = TextEditingController();
  Timer? _timer;
  Timer? _restoreDebounce;
  int _restoreGeneration = 0;
  bool _sending = false;
  bool _verifying = false;
  bool _restoring = true;
  String? _error;
  int _secondsLeft = 0;

  String get _email => widget.email.trim().toLowerCase();
  bool get _hasSent => RegistrationOtpSection._sent.contains(_email);
  bool get _verified => RegistrationOtpSection.isVerified(_email);

  @override
  void initState() {
    super.initState();
    _refreshCountdown();
    _restorePendingState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _refreshCountdown());
  }

  @override
  void didUpdateWidget(covariant RegistrationOtpSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.email.trim().toLowerCase() != _email) {
      _otp.clear();
      _error = null;
      _restoreDebounce?.cancel();
      final generation = ++_restoreGeneration;
      _restoring = true;
      _restoreDebounce = Timer(const Duration(milliseconds: 350), () {
        if (mounted && generation == _restoreGeneration) {
          _restorePendingState(generation: generation);
        }
      });
      _refreshCountdown();
    }
  }

  Future<void> _restorePendingState({int? generation}) async {
    final activeGeneration = generation ?? ++_restoreGeneration;
    if (_email.isEmpty || !RegExp(r"^[A-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+$", caseSensitive: false).hasMatch(_email)) {
      if (mounted) setState(() => _restoring = false);
      return;
    }
    try {
      final data = await WorkerApi.postPublic('/api/registrationOtpStatus', {'email': _email});
      if (!mounted || activeGeneration != _restoreGeneration) return;
      if (data['sent'] == true) {
        final now = DateTime.now();
        final expiresAt = now.add(Duration(seconds: (data['expiresIn'] as num? ?? 0).toInt()));
        RegistrationOtpSection._sent.add(_email);
        RegistrationOtpSection._otpExpiresAt[_email] = expiresAt;
        RegistrationOtpSection._resendAt[_email] = now.add(Duration(seconds: (data['resendAfter'] as num? ?? 0).toInt()));
        if (data['verified'] == true) {
          RegistrationOtpSection._verifiedUntil[_email] = expiresAt;
        }
      } else {
        RegistrationOtpSection._sent.remove(_email);
        RegistrationOtpSection._verifiedUntil.remove(_email);
        RegistrationOtpSection._otpExpiresAt.remove(_email);
      }
    } catch (_) {
      // The user can still request OTP; the Worker enforces the real cooldown.
    } finally {
      if (mounted && activeGeneration == _restoreGeneration) {
        setState(() => _restoring = false);
        _refreshCountdown();
      }
    }
  }

  void _refreshCountdown() {
    final until = RegistrationOtpSection._resendAt[_email];
    final left = until == null ? 0 : (until.difference(DateTime.now()).inMilliseconds / 1000).ceil();
    if (mounted) {
      setState(() => _secondsLeft = left > 0 ? left : 0);
    }
  }

  Future<void> _sendOtp() async {
    if (_email.isEmpty || !RegExp(r"^[A-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+$", caseSensitive: false).hasMatch(_email)) {
      setState(() => _error = 'पहले सही ईमेल पता भरें।');
      return;
    }
    if (_secondsLeft > 0 || _sending || _verifying) return;
    setState(() { _sending = true; _error = null; });
    try {
      await WorkerApi.postPublic('/api/sendRegistrationOtp', {'email': _email});
      RegistrationOtpSection._sent.add(_email);
      RegistrationOtpSection._verifiedUntil.remove(_email);
      RegistrationOtpSection._otpExpiresAt[_email] = DateTime.now().add(const Duration(minutes: 5));
      RegistrationOtpSection._resendAt[_email] = DateTime.now().add(const Duration(seconds: 60));
      _otp.clear();
      _refreshCountdown();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_verifying || _sending || !_hasSent) return;
    final code = _otp.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _error = '6 अंकों का OTP डालें।');
      return;
    }
    setState(() { _verifying = true; _error = null; });
    try {
      final result = await WorkerApi.postPublic('/api/verifyRegistrationOtp', {'email': _email, 'otp': code});
      if (result['verified'] != true) {
        throw Exception('सर्वर ने OTP सत्यापन की पुष्टि नहीं की। कृपया दोबारा प्रयास करें।');
      }
      RegistrationOtpSection._verifiedUntil[_email] = RegistrationOtpSection._otpExpiresAt[_email] ?? DateTime.now().add(const Duration(minutes: 5));
      if (mounted) setState(() => _error = null);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _restoreDebounce?.cancel();
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_email.isEmpty) return const SizedBox.shrink();
    if (_restoring) return const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator());
    if (_verified) {
      return const Padding(
        padding: EdgeInsets.only(top: 10),
        child: Row(children: [Icon(Icons.verified, color: Colors.green), SizedBox(width: 8), Text('ईमेल OTP सत्यापित है। अब नीचे दिया गया बटन दबाकर पंजीकरण पूरा करें।', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600))]),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!_hasSent)
          OutlinedButton.icon(
            onPressed: _sending ? null : _sendOtp,
            icon: _sending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.mark_email_read_outlined),
            label: Text(_sending ? 'OTP भेजा जा रहा है…' : 'Send OTP'),
          )
        else ...[
          TextField(
            controller: _otp,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'ईमेल OTP (6 अंक)',
              hintText: 'यहाँ 6 अंकों का कोड डालें',
              helperText: 'अपने ईमेल में आया 6 अंकों का कोड लिखें।',
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: FilledButton(onPressed: (_verifying || _sending) ? null : _verifyOtp, child: Text(_verifying ? 'जाँच हो रही है…' : 'OTP Verify करें'))),
            if (_secondsLeft > 0) ...[
              const SizedBox(width: 8),
              Text('Resend OTP ${_secondsLeft}s', style: const TextStyle(color: Colors.black54)),
            ] else ...[
              const SizedBox(width: 8),
              TextButton(onPressed: (_sending || _verifying) ? null : _sendOtp, child: const Text('Resend OTP')),
            ],
          ]),
        ],
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12))),
        if (_hasSent && !_verified) const Text('OTP 5 मिनट तक मान्य है। पेज बदलकर वापस आने पर भी OTP चरण उपलब्ध रहेगा।', style: TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );
  }
}
