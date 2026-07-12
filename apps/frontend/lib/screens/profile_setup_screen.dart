import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nickname = TextEditingController();
  final _age = TextEditingController(text: '20');
  String _gender = 'other';
  String _country = 'KR';
  String _language = 'ko';
  bool _busy = false;

  static const _genders = [
    ('male', '남성'),
    ('female', '여성'),
    ('other', '기타'),
  ];

  static const _countries = [
    ('KR', '한국'),
    ('US', '미국'),
    ('JP', '일본'),
    ('OTHER', '기타'),
  ];

  static const _languages = [
    ('ko', '한국어'),
    ('en', 'English'),
    ('ja', '日本語'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null && _nickname.text.isEmpty) {
      _nickname.text = user.nickname;
      if (user.age != null) _age.text = user.age.toString();
      if (user.gender != null) _gender = user.gender!;
      if (user.country != null) _country = user.country!;
      if (user.language != null) _language = user.language!;
    }
  }

  @override
  void dispose() {
    _nickname.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: AppTheme.arcadePattern,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('프로필 설정', style: AppTheme.brandTitle(size: 32)),
                const SizedBox(height: 8),
                const Text(
                  '매칭을 위해 기본 정보를 입력해 주세요',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _nickname,
                  decoration: const InputDecoration(labelText: '닉네임 *'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: '나이 *'),
                ),
                const SizedBox(height: 14),
                _dropdown('성별 *', _gender, _genders, (v) => _gender = v),
                const SizedBox(height: 14),
                _dropdown('국가 *', _country, _countries, (v) => _country = v),
                const SizedBox(height: 14),
                _dropdown('언어 *', _language, _languages, (v) => _language = v),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _busy ? null : () => _submit(auth),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.charcoal,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          '완료',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                ),
                if (auth.error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    auth.error!,
                    style: const TextStyle(color: AppColors.error),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<(String, String)> items,
    void Function(String) onChanged,
  ) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.any((e) => e.$1 == value) ? value : items.first.$1,
          isExpanded: true,
          dropdownColor: AppColors.ink,
          items: items
              .map((e) => DropdownMenuItem(value: e.$1, child: Text(e.$2)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => onChanged(v));
          },
        ),
      ),
    );
  }

  Future<void> _submit(AuthProvider auth) async {
    final nick = _nickname.text.trim();
    final age = int.tryParse(_age.text.trim());
    if (nick.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('닉네임은 2자 이상이어야 합니다')),
      );
      return;
    }
    if (age == null || age < 13 || age > 99) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('나이는 13~99 사이여야 합니다')),
      );
      return;
    }

    setState(() => _busy = true);
    auth.clearError();
    await auth.completeProfile(
      nickname: nick,
      age: age,
      gender: _gender,
      country: _country,
      language: _language,
    );
    setState(() => _busy = false);
  }
}
