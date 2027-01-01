import 'package:material_ui/material_ui.dart';
import 'entity_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _userId = TextEditingController();
  final _password = TextEditingController();
  bool _isLogin = true;
  bool _userIdEdited = false;

  void _suggestUserId(String name) {
    if (_userIdEdited) return;
    var id = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^a-z0-9_]'), '')
        .replaceFirst(RegExp(r'^[^a-z]+'), '');
    if (id.length > 30) id = id.substring(0, 30);
    if (id.isNotEmpty && id.length < 4) id = '${id}_01';
    _userId.text = id;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const EntityScreen()),
    );
  }

  String? _checkUserId(String? value) {
    final id = (value?.trim() ?? '').toLowerCase();
    final valid = RegExp(r'^[a-z][a-z0-9_]{3,29}$').hasMatch(id);
    return valid ? null : '4-30 letters, numbers or _ (start with a letter)';
  }

  String? _checkEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return valid ? null : 'Enter a valid email';
  }

  String? _checkPassword(String? value) {
    final length = value?.length ?? 0;
    return length >= 8 && length <= 128 ? null : 'Use 8-128 characters';
  }

  @override
  void dispose() {
    _name.dispose();
    _userId.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text(
                  _isLogin ? 'Login' : 'Create Account',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (!_isLogin)
                  TextFormField(
                    key: const ValueKey('name'),
                    controller: _name,
                    onChanged: _suggestUserId,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                TextFormField(
                  key: const ValueKey('userId'),
                  controller: _userId,
                  onChanged: (v) => _userIdEdited = v.isNotEmpty,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'User ID',
                    hintText: 'e.g. rahul_01',
                  ),
                  validator: _checkUserId,
                ),
                if (!_isLogin)
                  TextFormField(
                    key: const ValueKey('email'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Email (optional)',
                      helperText: 'Needed to reset a forgotten password',
                    ),
                    validator: _checkEmail,
                  ),
                TextFormField(
                  key: const ValueKey('password'),
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                  validator: _checkPassword,
                ),
                if (!_isLogin)
                  TextFormField(
                    key: const ValueKey('confirm'),
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirm Password',
                    ),
                    validator: (v) => v != _password.text
                        ? 'Passwords do not match'
                        : null,
                  ),
                if (_isLogin)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgotPasswordScreen(),
                        ),
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  child: Text(_isLogin ? 'Login' : 'Register'),
                ),
                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin
                        ? 'Create new account'
                        : 'Already have an account? Login',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}