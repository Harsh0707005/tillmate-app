/*
  Tenant Signup Screen - Create new store (mirrors web onboarding flow).
  Step 1: Choose username
  Step 2: Email
  Step 3: Password + Confirm
*/

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/auth.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/api/tenant_signup.dart';
import 'package:tillmate/constants/hero_tags.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/utils/get_app_logo.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/app_loader.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/custom_view_screen.dart';
import 'package:tillmate/widgets/input.dart';

class TenantSignupScreen extends StatefulWidget {
  const TenantSignupScreen({super.key});

  @override
  State<TenantSignupScreen> createState() => _TenantSignupScreenState();
}

class _TenantSignupScreenState extends State<TenantSignupScreen> {
  int _currentStep = 1;
  final int _totalSteps = 3;

  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  String? _usernameError;
  String? _emailError;
  String? _passwordError;
  bool _isCheckingUsername = false;
  bool _usernameAvailable = false;

  // Password requirements
  bool _hasMinLength = false;
  bool _hasLowercase = false;
  bool _hasUppercase = false;
  bool _hasNumber = false;
  bool _hasSpecial = false;
  bool _noSpaces = false;

  String get _landlordBaseUrl => landlordSignupBaseUrl;

  String get _domainSuffix {
    try {
      final uri = Uri.parse(_landlordBaseUrl);
      return uri.host;
    } catch (_) {
      return 'usetillmate.com';
    }
  }

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _passwordController.addListener(_validatePassword);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.removeListener(_validatePassword);
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validatePassword() {
    final p = _passwordController.text;
    setState(() {
      _hasMinLength = p.length >= 8;
      _hasLowercase = RegExp(r'[a-z]').hasMatch(p);
      _hasUppercase = RegExp(r'[A-Z]').hasMatch(p);
      _hasNumber = RegExp(r'[0-9]').hasMatch(p);
      _hasSpecial = RegExp(r'[!@#$%]').hasMatch(p);
      _noSpaces = !RegExp(r'\s').hasMatch(p);
    });
  }

  bool get _passwordValid =>
      _hasMinLength && _hasLowercase && _hasUppercase &&
      _hasNumber && _hasSpecial && _noSpaces;

  Future<void> _checkUsername() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      setState(() {
        _usernameError = 'Please enter a username';
        _usernameAvailable = false;
      });
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(username)) {
      setState(() {
        _usernameError = 'Username must contain only letters and numbers';
        _usernameAvailable = false;
      });
      return;
    }

    setState(() {
      _isCheckingUsername = true;
      _usernameError = null;
      _usernameAvailable = false;
    });

    try {
      final result = await checkUsernameAvailability(_landlordBaseUrl, username);
      setState(() {
        _isCheckingUsername = false;
        _usernameAvailable = result['available'] == true;
        _usernameError = _usernameAvailable ? null : (result['message'] ?? 'Username not available');
      });
    } catch (e) {
      setState(() {
        _isCheckingUsername = false;
        _usernameError = 'Could not check. Please try again.';
        _usernameAvailable = false;
      });
    }
  }

  void _autoGenerateUsername() {
    const adjectives = ['smart', 'quick', 'bright', 'swift', 'prime', 'elite', 'pro', 'max', 'nova'];
    const nouns = ['store', 'shop', 'mart', 'hub', 'zone', 'spot', 'base'];
    final adj = adjectives[(DateTime.now().millisecondsSinceEpoch % adjectives.length)];
    final noun = nouns[(DateTime.now().millisecondsSinceEpoch % nouns.length)];
    final num = (DateTime.now().millisecond % 9) + 1;
    final generated = '$adj$noun$num';
    _usernameController.text = generated;
    setState(() {
      _usernameError = null;
      _usernameAvailable = false;
    });
  }

  void _nextStep() {
    if (_currentStep == 1) {
      _checkUsername().then((_) {
        if (_usernameAvailable) {
          setState(() => _currentStep = 2);
        }
      });
    } else if (_currentStep == 2) {
      final email = _emailController.text.trim();
      if (email.isEmpty || !email.contains('@')) {
        setState(() => _emailError = 'Please enter a valid email address');
        return;
      }
      setState(() {
        _emailError = null;
        _currentStep = 3;
      });
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
        _usernameError = null;
        _emailError = null;
        _passwordError = null;
      });
    }
  }

  Future<void> _submit() async {
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (password != confirm) {
      setState(() => _passwordError = 'Passwords do not match');
      return;
    }
    if (!_passwordValid) {
      setState(() => _passwordError = 'Please meet all password requirements');
      return;
    }

    await Loading.start(context);

    try {
      final result = await createTenant(
        _landlordBaseUrl,
        tenant: _usernameController.text.trim(),
        name: _emailController.text.trim().split('@').first,
        email: _emailController.text.trim(),
        password: password,
        companyName: _usernameController.text.trim(),
      );

      if (result['success'] == true) {
        final tenantUrl = result['tenant_url'] ?? result['redirect_url'] ?? 'https://${_usernameController.text.trim()}.$_domainSuffix';
        final installUrl = tenantUrl.endsWith('/') ? tenantUrl.substring(0, tenantUrl.length - 1) : tenantUrl;

        // Setup: get mobile token for the new tenant (install_url is base URL, setup adds /api)
        final setupMsg = await setup({
          'install_url': installUrl,
          'app_key': '000000',
        });

        if (setupMsg.success == true) {
          // Login with the credentials we just used
          final loginMsg = await login({
            'name': _emailController.text.trim(),
            'password': password,
          });

          if (loginMsg.success == true) {
            await OneSignal.login(loginMsg.data!['user']['id'].toString());
            await context.read<CommonDataProvider>().getData();

            if (mounted) {
              await Loading.stop(context);
              showSnackBar(result['message'] ?? 'Account created!', context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (ctx) => const CustomViewScreen(
                    apiUrl: '/dashboard',
                    title: 'Dashboard',
                  ),
                ),
                (route) => false,
              );
            }
          } else {
            if (mounted) {
              await Loading.stop(context);
              showSnackBar('Account created! Please log in.', context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (ctx) => const LoginScreen()),
                (route) => false,
              );
            }
          }
        } else {
          if (mounted) {
            await Loading.stop(context);
            showSnackBar('Account created! Please connect and log in.', context);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (ctx) => const LoginScreen()),
              (route) => false,
            );
          }
        }
      } else {
        await Loading.stop(context);
        if (mounted) {
          showSnackBar(
            result['message'] ?? 'Something went wrong. Please try again.',
            context,
            type: 'error',
          );
          setState(() => _passwordError = result['message']?.toString());
        }
      }
    } catch (e) {
      await Loading.stop(context);
      if (mounted) {
        showSnackBar('Network error. Please try again.', context, type: 'error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepTitles = {
      1: "Choose your identity",
      2: "How can we reach you?",
      3: "Secure your account",
    };
    final stepDescriptions = {
      1: "Pick a username and subdomain for your store",
      2: "We'll send important updates to this email",
      3: "Create a strong password to protect your account",
    };

    return Scaffold(
      body: AppLoader(
        child: Container(
          color: Colors.white,
          width: double.infinity,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  Center(
                    child: Hero(
                      tag: AppHeroTags.appLogo,
                      child: Image.asset(
                        getAppLogo(context)!,
                        height: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    stepTitles[_currentStep]!,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF030712),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    stepDescriptions[_currentStep]!,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontFamily: getThemeFont(context),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Progress
                  Row(
                    children: List.generate(_totalSteps, (i) {
                      final isActive = i + 1 == _currentStep;
                      final isCompleted = i + 1 < _currentStep;
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i < _totalSteps - 1 ? 8 : 0),
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? const Color(0xFF10B981)
                                : isActive
                                    ? const Color(0xFF2D71F8)
                                    : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 32),

                  // Step 1
                  if (_currentStep == 1) ...[
                    Text('Choose a username', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade800)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppInput(
                            controller: _usernameController,
                            hintText: 'username',
                            icon: HeroIcons.user,
                            fancy: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('.$_domainSuffix', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                      ],
                    ),
                    if (_usernameError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(_usernameError!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
                      ),
                    if (_usernameAvailable)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('✓ Available', style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _isCheckingUsername ? null : _autoGenerateUsername,
                      child: Text(_isCheckingUsername ? 'Checking...' : 'Auto Generate'),
                    ),
                  ],

                  // Step 2
                  if (_currentStep == 2) ...[
                    Text('Email Address', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade800)),
                    const SizedBox(height: 8),
                    AppInput(
                      controller: _emailController,
                      hintText: 'your@email.com',
                      icon: HeroIcons.envelope,
                      keyboardType: TextInputType.emailAddress,
                      fancy: true,
                    ),
                    if (_emailError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(_emailError!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
                      ),
                  ],

                  // Step 3
                  if (_currentStep == 3) ...[
                    Text('Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade800)),
                    const SizedBox(height: 8),
                    AppInput(
                      controller: _passwordController,
                      hintText: 'Create a strong password',
                      icon: HeroIcons.key,
                      password: true,
                      fancy: true,
                    ),
                    const SizedBox(height: 12),
                    _buildPasswordRequirements(),
                    const SizedBox(height: 16),
                    Text('Confirm Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade800)),
                    const SizedBox(height: 8),
                    AppInput(
                      controller: _confirmPasswordController,
                      hintText: 'Confirm your password',
                      icon: HeroIcons.shieldCheck,
                      password: true,
                      fancy: true,
                    ),
                    if (_passwordError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(_passwordError!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
                      ),
                  ],

                  const SizedBox(height: 32),

                  if (_currentStep > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: _prevStep,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentStep < _totalSteps)
                    AppButton(
                      onPressed: _currentStep == 1 && _isCheckingUsername ? null : _nextStep,
                      title: 'Continue',
                      bgColor: const Color(0xFF2D71F8),
                      textColor: Colors.white,
                    )
                  else
                    AppButton(
                      onPressed: _submit,
                      title: 'Start Free Trial',
                      bgColor: const Color(0xFF2D71F8),
                      textColor: Colors.white,
                    ),

                  const SizedBox(height: 24),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Center(
                      child: Text(
                        'Already have an account? Log in',
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    final items = [
      (_hasMinLength, 'At least 8 characters'),
      (_hasLowercase, 'Lowercase letter'),
      (_hasUppercase, 'Uppercase letter'),
      (_hasNumber, 'Number'),
      (_hasSpecial, 'Special character (! @ # \$ %)'),
      (_noSpaces, 'No spaces allowed'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Must Include:', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: items.map((e) {
              final met = e.$1;
              return Text(
                e.$2,
                style: TextStyle(
                  fontSize: 12,
                  color: met ? const Color(0xFF049228) : const Color(0xFF030712),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
