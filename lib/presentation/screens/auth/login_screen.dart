import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/router/role_routes.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/gradient_background.dart';
import 'package:edu_connect/core/widgets/responsive_layout.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  UserRole _selectedRole = UserRole.admin;
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _showDemoCreds = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _listenAuth(AuthState? prev, AuthState next) {
    if (next is AuthAuthenticated) {
      context.go(homeRouteForRole(next.user.role));
    } else if (next is AuthError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(next.message)));
      ref.read(authProvider.notifier).clearError();
    }
  }

  Future<void> _loginEmail() async {
    await ref
        .read(authProvider.notifier)
        .loginEmail(_emailController.text, _passwordController.text);
  }

  Future<void> _loginDemo() async {
    await ref.read(authProvider.notifier).loginDemo(_selectedRole);
  }

  Future<void> _loginBiometric() async {
    await ref.read(authProvider.notifier).loginBiometric();
  }

  void _fillDemoForRole() {
    final creds = switch (_selectedRole) {
      UserRole.superAdmin => (
        DemoCredentials.superAdminEmail,
        DemoCredentials.superAdminPassword,
      ),
      UserRole.admin || UserRole.principal => (
        DemoCredentials.adminEmail,
        DemoCredentials.adminPassword,
      ),
      UserRole.teacher => (
        DemoCredentials.teacherEmail,
        DemoCredentials.teacherPassword,
      ),
      UserRole.student => (
        DemoCredentials.studentEmail,
        DemoCredentials.studentPassword,
      ),
      UserRole.parent => (
        DemoCredentials.parentEmail,
        DemoCredentials.parentPassword,
      ),
      UserRole.accountant => (
        DemoCredentials.accountantEmail,
        DemoCredentials.accountantPassword,
      ),
      UserRole.librarian => (
        DemoCredentials.librarianEmail,
        DemoCredentials.librarianPassword,
      ),
      UserRole.transportManager => (
        DemoCredentials.transportEmail,
        DemoCredentials.transportPassword,
      ),
    };
    _emailController.text = creds.$1;
    _passwordController.text = creds.$2;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, _listenAuth);
    final auth = ref.watch(authProvider);
    final isLoading = auth is AuthLoading;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= Breakpoints.tablet;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 28),
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Welcome back',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sign in to manage your school',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 20),
                          _buildRoleChips(),
                          const SizedBox(height: 20),
                          TabBar(
                            controller: _tabController,
                            tabs: const [
                              Tab(text: 'Email'),
                              Tab(text: 'OTP'),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 220,
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildEmailForm(isLoading),
                                _buildOtpForm(isLoading),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Checkbox(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                value: _rememberMe,
                                onChanged: (v) =>
                                    setState(() => _rememberMe = v ?? false),
                              ),
                              const Flexible(
                                child: Text(
                                  'Remember me',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () =>
                                    context.push('/forgot-password'),
                                child: const Text('Forgot password?'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: isLoading ? null : _loginBiometric,
                            icon: const Icon(Icons.fingerprint),
                            label: const Text('Sign in with biometrics'),
                          ),
                          // Demo quick-login and the credentials panel below
                          // sign straight into real, seeded Firebase Auth
                          // accounts (including Admin/Super Admin) with no
                          // password check from the UI. They must never
                          // render in a release build served to the public
                          // — kDebugMode-gated so production users can't see
                          // or use them.
                          if (kDebugMode) ...[
                            const SizedBox(height: 12),
                            FilledButton.tonal(
                              onPressed: isLoading ? null : _loginDemo,
                              child: Text(
                                'Continue as ${_selectedRole.displayName}',
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildDemoHelper(),
                          ],
                        ],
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

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: Colors.white,
            size: 36,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppConstants.appName,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleChips() {
    final roles = [
      UserRole.admin,
      UserRole.teacher,
      UserRole.student,
      UserRole.parent,
      UserRole.accountant,
      UserRole.librarian,
      UserRole.transportManager,
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: roles.map((role) {
        final selected = _selectedRole == role;
        return FilterChip(
          label: Text(role.displayName),
          selected: selected,
          onSelected: (_) {
            setState(() => _selectedRole = role);
            _fillDemoForRole();
          },
          selectedColor: AppColors.primary.withValues(alpha: 0.15),
          checkmarkColor: AppColors.primary,
        );
      }).toList(),
    );
  }

  Widget _buildEmailForm(bool isLoading) {
    return Column(
      children: [
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
        const Spacer(),
        FilledButton(
          onPressed: isLoading ? null : _loginEmail,
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Sign In'),
        ),
      ],
    );
  }

  Widget _buildOtpForm(bool isLoading) {
    return Column(
      children: [
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Mobile number',
            prefixIcon: Icon(Icons.phone_outlined),
            prefixText: '+91 ',
          ),
        ),
        const Spacer(),
        FilledButton(
          onPressed: isLoading
              ? null
              : () => context.push('/otp?phone=${_phoneController.text}'),
          child: const Text('Send OTP'),
        ),
      ],
    );
  }

  Widget _buildDemoHelper() {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _showDemoCreds = !_showDemoCreds),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _showDemoCreds ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Demo credentials',
                  style: TextStyle(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
        if (_showDemoCreds) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _credRow(
                  'Admin',
                  DemoCredentials.adminEmail,
                  DemoCredentials.adminPassword,
                ),
                _credRow(
                  'Teacher',
                  DemoCredentials.teacherEmail,
                  DemoCredentials.teacherPassword,
                ),
                _credRow(
                  'Student',
                  DemoCredentials.studentEmail,
                  DemoCredentials.studentPassword,
                ),
                _credRow(
                  'Parent',
                  DemoCredentials.parentEmail,
                  DemoCredentials.parentPassword,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _fillDemoForRole,
                  child: const Text('Fill selected role'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _credRow(String role, String email, String password) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        '$role: $email / $password',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
