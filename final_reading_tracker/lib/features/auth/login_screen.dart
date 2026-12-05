import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/busy_button.dart';
import 'auth_model.dart';

// Вход: валидация рядом с полями, кнопка заблокирована на время запроса, ошибка «сервера» под формой.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<AuthModel>().login(
      _email.text,
      _password.text,
    );
    // Успех пересоздаст навигатор (auth gate), поэтому проверяем mounted.
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(
                labelText: 'KBTU email',
                hintText: 'name@kbtu.kz',
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v ?? '').contains('@') ? null : 'Enter a valid email',
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  (v ?? '').length >= 6 ? null : 'At least 6 characters',
              onFieldSubmitted: (_) => _busy ? null : _submit(),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 24),
            BusyButton(busy: _busy, label: 'Sign in', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
