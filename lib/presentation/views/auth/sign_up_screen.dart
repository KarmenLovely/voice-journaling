import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:voice_journaling/presentation/views/auth/otp/enter_phone_num_screen.dart';

import '../../../core/enums/phone_verification_type.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  SignUpScreenState createState() => SignUpScreenState();
}

class SignUpScreenState extends State<SignUpScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

  bool _isChecked = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _showSocialLogin = true;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack));

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      _fadeController.forward();
      _slideController.forward();
    });

    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      body: Container(
        height: screenHeight,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8F9FA),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  // Header compact
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: _buildCompactHeader(),
                  ),

                  // Contenu principal
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _showSocialLogin ? _buildSocialSection() : _buildEmailSection(),
                    ),
                  ),

                  // Footer fixe
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D3748),
                    fontFamily: 'DM Sans',
                  ),
                ),
                Text(
                  'Join us today',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: 'DM Sans',
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Sign In',
              style: TextStyle(
                color: Color(0xFF7CA498),
                fontWeight: FontWeight.w600,
                fontFamily: 'DM Sans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialSection() {
    return Column(
      children: [
        const SizedBox(height: 40),

        // Section Google prominente
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // Icône et titre
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF7CA498).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.rocket_launch_outlined,
                  color: Color(0xFF7CA498),
                  size: 28,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                "Get started quickly",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3748),
                  fontFamily: 'DM Sans',
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "Sign up with your Google account in seconds",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'DM Sans',
                ),
              ),

              const SizedBox(height: 24),

              // Bouton Google principal
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _handleGoogleSignUp();
                  },
                  icon: Image.asset('assets/images/google_logo.png', width: 24, height: 24),
                  label: const Text(
                    'Continue with Google',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'DM Sans',
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7CA498),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 8,
                    shadowColor: const Color(0xFF7CA498).withOpacity(0.4),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Divider élégant
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.grey[300]!,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Text(
                        "or create with email",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                          fontFamily: 'DM Sans',
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.grey[300]!,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Bouton email discret
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showSocialLogin = false;
                    });
                  },
                  icon: const Icon(Icons.email_outlined, color: Color(0xFF7CA498), size: 20),
                  label: const Text(
                    'Use email instead',
                    style: TextStyle(
                      color: Color(0xFF7CA498),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'DM Sans',
                      fontSize: 14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey[300]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Terms au bas
        _buildTermsText(),
      ],
    );
  }

  Widget _buildEmailSection() {
    return Column(
      children: [
        const SizedBox(height: 16),

        // Bouton retour
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _showSocialLogin = true;
              });
            },
            icon: const Icon(Icons.arrow_back, color: Color(0xFF7CA498)),
            label: const Text(
              'Back to quick signup',
              style: TextStyle(
                color: Color(0xFF7CA498),
                fontFamily: 'DM Sans',
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Formulaire
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Champs nom/prénom sur une ligne
                  Row(
                    children: [
                      Expanded(
                        child: _buildCompactTextField(
                          label: "First Name",
                          controller: _firstNameController,
                          focusNode: _firstNameFocusNode,
                          icon: Icons.person_outline,
                          validator: (value) => value?.isEmpty == true ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCompactTextField(
                          label: "Last Name",
                          controller: _lastNameController,
                          focusNode: _lastNameFocusNode,
                          icon: Icons.person_outline,
                          validator: (value) => value?.isEmpty == true ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildCompactTextField(
                    label: "Email",
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Required';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                        return 'Invalid email';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildCompactTextField(
                    label: "Password",
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: const Color(0xFF7CA498),
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Required';
                      if (value!.length < 6) return 'Min 6 chars';
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildCompactTextField(
                    label: "Confirm Password",
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocusNode,
                    icon: Icons.lock_outline,
                    obscureText: _obscureConfirmPassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                        color: const Color(0xFF7CA498),
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                    ),
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Required';
                      if (value != _passwordController.text) return 'No match';
                      return null;
                    },
                  ),

                  const SizedBox(height: 24),


                  _buildImprovedTermsSection(),

                  const Spacer(),

                  // Bouton d'inscription
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _isChecked ? _pulseAnimation.value : 1.0,
                        child: SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: (_isChecked && !_isLoading) ? _handleSignup : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isChecked ? const Color(0xFF7CA498) : Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: _isChecked ? 8 : 0,
                              shadowColor: const Color(0xFF7CA498).withOpacity(0.4),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _isChecked ? Colors.white : Colors.grey[600],
                                fontFamily: 'DM Sans',
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImprovedTermsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isChecked ? const Color(0xFF7CA498).withOpacity(0.3) : Colors.grey[200]!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _isChecked = !_isChecked),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _isChecked ? const Color(0xFF7CA498) : Colors.grey[400]!,
                  width: 2,
                ),
                color: _isChecked ? const Color(0xFF7CA498) : Colors.white,
              ),
              child: _isChecked
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Legal Agreement',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748),
                    fontFamily: 'DM Sans',
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "By creating an account, you agree to our ",
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'DM Sans',
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                      TextSpan(
                        text: "Terms of Service",
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'DM Sans',
                          color: Color(0xFF7CA498),
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          height: 1.4,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {
                          _showTermsDialog('Terms of Service');
                        },
                      ),
                      TextSpan(
                        text: " and acknowledge our ",
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'DM Sans',
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                      TextSpan(
                        text: "Privacy Policy",
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'DM Sans',
                          color: Color(0xFF7CA498),
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          height: 1.4,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = () {
                          _showTermsDialog('Privacy Policy');
                        },
                      ),
                      TextSpan(
                        text: ".",
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'DM Sans',
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text: "By signing up, you agree to our ",
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'DM Sans',
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            TextSpan(
              text: "Terms of Service",
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'DM Sans',
                color: Color(0xFF7CA498),
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                height: 1.4,
              ),
              recognizer: TapGestureRecognizer()..onTap = () {
                _showTermsDialog('Terms of Service');
              },
            ),
            TextSpan(
              text: " and ",
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'DM Sans',
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
            TextSpan(
              text: "Privacy Policy",
              style: const TextStyle(
                fontSize: 12,
                fontFamily: 'DM Sans',
                color: Color(0xFF7CA498),
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                height: 1.4,
              ),
              recognizer: TapGestureRecognizer()..onTap = () {
                _showTermsDialog('Privacy Policy');
              },
            ),
            TextSpan(
              text: ".",
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'DM Sans',
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTermsDialog(String title) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            title == 'Terms of Service'
                ? 'Terms of Service content would be displayed here...'
                : 'Privacy Policy content would be displayed here...',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTextField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required IconData icon,
    required String? Function(String?) validator,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: focusNode.hasFocus ? const Color(0xFF7CA498) : Colors.grey[400],
          size: 18,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF7CA498), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelStyle: TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 14,
          color: Colors.grey[600],
        ),
      ),
      obscureText: obscureText,
      validator: validator,
    );
  }

  void _handleGoogleSignUp() async {
    // Logique de connexion Google
    print('Google Sign Up pressed');
  }

  void _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isLoading = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>  EnterPhoneNumberScreen(
            verificationType: PhoneVerificationType.registration,

          ),
        ),
      );


    }
  }
}