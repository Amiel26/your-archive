import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models.dart';
import '../theme.dart';

/// Log in / Create account, using the same Supabase accounts as the website.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _create = false, _show = false, _busy = false;
  String? _error, _info;
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _email = TextEditingController(),
      _pw = TextEditingController(),
      _pw2 = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _pw, _pw2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim(), pw = _pw.text;
    setState(() { _error = null; _info = null; });
    if (!email.contains('@')) return setState(() => _error = 'Enter a valid email.');
    if (_create) {
      if (_name.text.trim().isEmpty) return setState(() => _error = 'Enter your full name.');
      if (_phone.text.trim().isEmpty) return setState(() => _error = 'Enter your mobile number.');
      if (pw.length < 8) return setState(() => _error = 'Password needs at least 8 characters.');
      if (pw != _pw2.text) return setState(() => _error = 'Passwords do not match.');
    } else if (pw.isEmpty) {
      return setState(() => _error = 'Enter your password.');
    }
    setState(() => _busy = true);
    try {
      if (_create) {
        final res = await sb.auth.signUp(
            email: email,
            password: pw,
            data: {'full_name': _name.text.trim(), 'phone': _phone.text.trim()});
        if (res.session == null) {
          setState(() => _info = 'Check your email ($email) and tap the confirm link, then log in here.');
          return;
        }
      } else {
        await sb.auth.signInWithPassword(email: email, password: pw);
      }
      if (mounted) Navigator.pop(context, true);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration dec(String l) => InputDecoration(labelText: l);
    return Scaffold(
      appBar: AppBar(title: Text(_create ? 'Create account' : 'Log in')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Log in')),
            ButtonSegment(value: true, label: Text('Create account')),
          ],
          selected: {_create},
          onSelectionChanged: (s) => setState(() { _create = s.first; _error = null; _info = null; }),
        ),
        const SizedBox(height: 20),
        if (_create) ...[
          TextField(controller: _name, decoration: dec('Full name'), textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name]),
          const SizedBox(height: 12),
          TextField(controller: _phone, decoration: dec('Mobile number'), keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber]),
          const SizedBox(height: 12),
        ],
        TextField(controller: _email, decoration: dec('Email'), keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email]),
        const SizedBox(height: 12),
        TextField(controller: _pw, decoration: dec('Password'), obscureText: !_show,
            autofillHints: [_create ? AutofillHints.newPassword : AutofillHints.password]),
        if (_create) ...[
          const SizedBox(height: 12),
          TextField(controller: _pw2, decoration: dec('Confirm password'), obscureText: !_show,
              onChanged: (_) => setState(() {})),
          if (_pw2.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_pw.text == _pw2.text ? 'Passwords match' : 'Passwords do not match',
                  style: TextStyle(fontSize: 12, color: _pw.text == _pw2.text ? Colors.green[700] : Colors.red[700])),
            ),
        ],
        CheckboxListTile(
          value: _show,
          onChanged: (v) => setState(() => _show = v ?? false),
          title: const Text('Show password', style: TextStyle(fontSize: 14)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (_error != null) Text(_error!, style: TextStyle(color: Colors.red[700])),
        if (_info != null) Text(_info!, style: const TextStyle(color: AppColors.maroon)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: _busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_create ? 'Create account' : 'Log in'),
          ),
        ),
      ]),
    );
  }
}
