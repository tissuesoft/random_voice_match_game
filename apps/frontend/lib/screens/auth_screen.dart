import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/env.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/url_opener.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();
  final _regEmail = TextEditingController();
  final _regPassword = TextEditingController();
  final _regNickname = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    _regEmail.dispose();
    _regPassword.dispose();
    _regNickname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: AppTheme.heroGradient,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    Text('Game', style: AppTheme.brandTitle(size: 48)),
                    Text('Link', style: AppTheme.brandAccent(size: 48)),
                    const SizedBox(height: 8),
                    const Text(
                      '게임 고르고 START — 10초 안에 매칭',
                      style: TextStyle(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.ink.withOpacity( 0.9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.surfaceElevated),
                      ),
                      child: Column(
                        children: [
                          TabBar(
                            controller: _tabs,
                            indicatorColor: AppColors.lime,
                            labelColor: AppColors.lime,
                            unselectedLabelColor: AppColors.textSecondary,
                            tabs: const [
                              Tab(text: '로그인'),
                              Tab(text: '회원가입'),
                            ],
                          ),
                          SizedBox(
                            height: 280,
                            child: TabBarView(
                              controller: _tabs,
                              children: [
                                _loginForm(auth),
                                _registerForm(auth),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _googleButtons(auth),
                    if (auth.error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        auth.error!,
                        style: const TextStyle(color: AppColors.error),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text(
                      '데모: demo1@gamelink.local / password123',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginForm(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: _loginEmail,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: '이메일'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _loginPassword,
            obscureText: true,
            decoration: const InputDecoration(labelText: '비밀번호'),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy ? null : () => _submitLogin(auth),
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('로그인'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _registerForm(AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: _regNickname,
            decoration: const InputDecoration(labelText: '닉네임'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _regEmail,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: '이메일'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _regPassword,
            obscureText: true,
            decoration: const InputDecoration(labelText: '비밀번호 (8자+)'),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy ? null : () => _submitRegister(auth),
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('가입하기'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _googleButtons(AuthProvider auth) {
    return Column(
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _googleDev(auth),
          icon: const Icon(Icons.g_mobiledata, size: 28),
          label: const Text('Google 로그인 (데모)'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.tealLight),
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => openExternalUrl(Env.googleOAuthUrl),
          child: const Text(
            '실제 Google OAuth로 로그인',
            style: TextStyle(color: AppColors.tealLight, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Future<void> _submitLogin(AuthProvider auth) async {
    setState(() => _busy = true);
    auth.clearError();
    await auth.login(_loginEmail.text.trim(), _loginPassword.text);
    setState(() => _busy = false);
  }

  Future<void> _submitRegister(AuthProvider auth) async {
    setState(() => _busy = true);
    auth.clearError();
    await auth.register(
      _regEmail.text.trim(),
      _regPassword.text,
      _regNickname.text.trim(),
    );
    setState(() => _busy = false);
  }

  Future<void> _googleDev(AuthProvider auth) async {
    setState(() => _busy = true);
    auth.clearError();
    await auth.googleDevLogin();
    setState(() => _busy = false);
  }
}
