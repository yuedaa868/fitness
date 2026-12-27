import 'package:flutter/material.dart';

import '../widgets/cart_badge.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.prefillInvalid = false});

  /// 验收截图用：自动填入不合法数据并触发校验，便于重复采集证据。
  final bool prefillInvalid;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _studentIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _studentIdController.addListener(_refresh);
    _passwordController.addListener(_refresh);
    if (widget.prefillInvalid) {
      _studentIdController.text = '2025106';
      _passwordController.text = '123';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _formKey.currentState?.validate();
      });
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _studentIdController
      ..removeListener(_refresh)
      ..dispose();
    _passwordController
      ..removeListener(_refresh)
      ..dispose();
    super.dispose();
  }

  String? _validateStudentId(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '请输入学号';
    // 课程指南示例为 10 位；本校学号为 11 位，这里同时接受 10~11 位，
    // 保留“长度”这条校验规则，不让真实学号无法登录。
    if (text.length < 10 || text.length > 11) return '学号应为 10~11 位数字';
    if (!RegExp(r'^\d{10,11}$').hasMatch(text)) return '学号只能包含数字';
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return '请输入密码';
    if (text.length < 6) return '密码不少于 6 位';
    return null;
  }

  bool get _canSubmit =>
      _validateStudentId(_studentIdController.text) == null &&
      _validatePassword(_passwordController.text) == null;

  void _fillDemoAccount() {
    _studentIdController.text = '20251060268';
    _passwordController.text = '123456';
    _formKey.currentState?.validate();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pushReplacementNamed(
      '/cart',
      arguments: _studentIdController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form & Cart · 登录'),
        actions: const <Widget>[CartBadge(), SizedBox(width: 12)],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              colors.surface,
              colors.primaryContainer.withValues(alpha: 0.55),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                elevation: 2,
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Icon(
                          Icons.lock_rounded,
                          size: 48,
                          color: colors.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '课程购物车·登录',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '作业八：手势、表单校验与 Provider 状态共享',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          key: const Key('studentIdField'),
                          controller: _studentIdController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: '学号',
                            hintText: '请输入 10~11 位数字学号',
                            prefixIcon: Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: _validateStudentId,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('passwordField'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: '密码',
                            hintText: '不少于 6 位',
                            prefixIcon: const Icon(Icons.password_rounded),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword ? '显示密码' : '隐藏密码',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: _validatePassword,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const <Widget>[
                            _RuleChip('必填'),
                            _RuleChip('长度：学号 10~11 位 / 密码 ≥ 6 位'),
                            _RuleChip('格式：学号仅数字'),
                          ],
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          key: const Key('loginButton'),
                          onPressed: _canSubmit ? _submit : null,
                          icon: const Icon(Icons.login_rounded),
                          label: const Text('登录并进入购物车'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _fillDemoAccount,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: const Text('填入演示账号：20251060268 / 123456'),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '演示数据为课程教学虚构数据；密码仅用于表单校验演示，不保存、不上传。',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.onSecondaryContainer),
      ),
    );
  }
}
