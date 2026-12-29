import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = false;
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  late int _gradeId;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _gradeId = context.read<AppController>().profile.gradeId;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_contactCtrl.text.trim().isEmpty || _passCtrl.text.length < 6) {
      setState(() => _message = l10n.isFa
          ? 'ایمیل/شماره موبایل و رمز عبور حداقل ۶ کاراکتر وارد کنید.'
          : 'Enter email/phone and a 6+ character password.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    final ctrl = context.read<AppController>();
    final err = _isSignUp
        ? await ctrl.signUp(
            fullName: _nameCtrl.text,
            emailOrPhone: _contactCtrl.text,
            password: _passCtrl.text,
            gradeId: _gradeId,
          )
        : await ctrl.signIn(
            emailOrPhone: _contactCtrl.text,
            password: _passCtrl.text,
          );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      setState(() => _message = err);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _contactCtrl.text.trim();
    if (!email.contains('@')) {
      setState(() => _message = 'لطفاً ابتدا ایمیل معتبر وارد کنید.');
      return;
    }
    final err = await context.read<AppController>().resetPassword(email);
    if (mounted) {
      setState(() => _message = err ?? 'ایمیل بازیابی رمز عبور ارسال شد.');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ctrl = context.watch<AppController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSignUp ? l10n.t('signup') : l10n.t('login')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (!ctrl.isConnected)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ScienceCard(
                child: Text(
                  l10n.isFa
                      ? 'سرور Supabase هنوز متصل نشده است؛ حساب کاربری فعلاً به‌صورت جداگانه و آفلاین روی همین دستگاه ذخیره می‌شود.'
                      : 'Supabase is not connected yet; account data is isolated locally on this device.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.t('login'))),
                    ButtonSegment(value: true, label: Text(l10n.t('signup'))),
                  ],
                  selected: {_isSignUp},
                  onSelectionChanged: (s) =>
                      setState(() => _isSignUp = s.first),
                ),
                const SizedBox(height: 16),
                if (_isSignUp) ...[
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.isFa ? 'نام و نام خانوادگی' : 'Full Name',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _gradeId,
                    decoration: InputDecoration(
                      labelText: l10n.isFa ? 'پایه تحصیلی' : 'Grade',
                      prefixIcon: const Icon(Icons.school_outlined),
                    ),
                    items: List.generate(
                      9,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text(l10n.gradeLabel(i + 1)),
                      ),
                    ),
                    onChanged: (v) => setState(() => _gradeId = v ?? 7),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _contactCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.isFa
                        ? 'ایمیل یا شماره موبایل'
                        : 'Email or Phone',
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.isFa ? 'رمز عبور' : 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                  ),
                ),
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _message!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isSignUp ? l10n.t('signup') : l10n.t('login')),
                ),
                if (!_isSignUp)
                  TextButton(
                    onPressed: _forgotPassword,
                    child: Text(
                      l10n.isFa ? 'بازیابی رمز عبور' : 'Forgot password?',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
