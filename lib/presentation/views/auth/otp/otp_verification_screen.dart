import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

import '../../home/home_screen.dart';
import '../recover_password_screen.dart';

import 'package:voice_journaling/core/enums/phone_verification_type.dart';



class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final PhoneVerificationType verificationType;

  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
    this.verificationType = PhoneVerificationType.registration,
  });

  @override
  OtpVerificationScreenState createState() => OtpVerificationScreenState();
}

class OtpVerificationScreenState extends State<OtpVerificationScreen> with TickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _shakeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _shakeAnimation;

  bool _isLoading = false;
  bool _isError = false;
  Timer? _timer;
  int _remainingTime = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startTimer();
  }

  void _initAnimations() {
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

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      _fadeController.forward();
      _slideController.forward();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        setState(() => _remainingTime--);
      } else {
        setState(() => _canResend = true);
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _shakeController.dispose();
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  // Méthodes pour obtenir les textes selon le type
  String get _getTitle {
    switch (widget.verificationType) {
      case PhoneVerificationType.registration:
        return 'Verify Phone Number';
      case PhoneVerificationType.forgotPassword:
        return 'Reset Password';
    }
  }

  String get _getSubtitle {
    switch (widget.verificationType) {
      case PhoneVerificationType.registration:
        return 'Enter the 6-digit code';
      case PhoneVerificationType.forgotPassword:
        return 'Enter the reset code';
    }
  }

  String get _getButtonText {
    switch (widget.verificationType) {
      case PhoneVerificationType.registration:
        return 'Verify Code';
      case PhoneVerificationType.forgotPassword:
        return 'Reset Password';
    }
  }

  String get _getSuccessMessage {
    switch (widget.verificationType) {
      case PhoneVerificationType.registration:
        return 'Phone number verified successfully!';
      case PhoneVerificationType.forgotPassword:
        return 'Code verified! You can now reset your password.';
    }
  }

  String get _getResendMessage {
    switch (widget.verificationType) {
      case PhoneVerificationType.registration:
        return 'Verification code sent!';
      case PhoneVerificationType.forgotPassword:
        return 'Reset code sent!';
    }
  }

  IconData get _getIcon {
    switch (widget.verificationType) {
      case PhoneVerificationType.registration:
        return Icons.security_rounded;
      case PhoneVerificationType.forgotPassword:
        return Icons.lock_reset_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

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
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: _buildHeader(),
                  ),

                  // Contenu principal
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildMainContent(),
                    ),
                  ),

                  // Footer
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF7CA498)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D3748),
                    fontFamily: 'DM Sans',
                  ),
                ),
                Text(
                  _getSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: 'DM Sans',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      children: [
        const SizedBox(height: 40),

        // Illustration
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFF7CA498).withOpacity(0.1),
            borderRadius: BorderRadius.circular(60),
          ),
          child: Icon(
            _getIcon,
            size: 60,
            color: const Color(0xFF7CA498),
          ),
        ),

        const SizedBox(height: 32),

        // Formulaire OTP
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
              Text(
                'Code sent to',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'DM Sans',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.phoneNumber,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                  fontFamily: 'DM Sans',
                ),
              ),

              const SizedBox(height: 32),

              // OTP Input
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_isError ? (sin(_shakeAnimation.value * pi * 3) * 5) : 0, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(6, (index) => _buildOtpField(index)),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // Timer et Resend
              if (!_canResend)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7CA498).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 16,
                        color: Color(0xFF7CA498),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Resend code in ${_remainingTime}s',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7CA498),
                          fontWeight: FontWeight.w500,
                          fontFamily: 'DM Sans',
                        ),
                      ),
                    ],
                  ),
                )
              else
                TextButton(
                  onPressed: _resendCode,
                  child: const Text(
                    'Resend Code',
                    style: TextStyle(
                      color: Color(0xFF7CA498),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'DM Sans',
                      fontSize: 14,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Bouton Verify
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isCodeComplete() && !_isLoading ? _handleVerify : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isCodeComplete()
                        ? const Color(0xFF7CA498)
                        : Colors.grey[300],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: _isCodeComplete() ? 8 : 0,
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
                    _getButtonText,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _isCodeComplete() ? Colors.white : Colors.grey[600],
                      fontFamily: 'DM Sans',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),
      ],
    );
  }

  Widget _buildOtpField(int index) {
    return Container(
      width: 45,
      height: 55,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isError
              ? Colors.red
              : _focusNodes[index].hasFocus
              ? const Color(0xFF7CA498)
              : Colors.grey[300]!,
          width: _focusNodes[index].hasFocus ? 2 : 1,
        ),
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2D3748),
          fontFamily: 'DM Sans',
        ),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (value) {
          setState(() => _isError = false);

          if (value.isNotEmpty) {
            if (index < 5) {
              FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
            } else {
              _focusNodes[index].unfocus();
            }
          }
        },
        onTap: () {
          _controllers[index].selection = TextSelection.fromPosition(
            TextPosition(offset: _controllers[index].text.length),
          );
        },
      ),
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

  bool _isCodeComplete() {
    return _controllers.every((controller) => controller.text.isNotEmpty);
  }

  void _resendCode() {
    setState(() {
      _remainingTime = 60;
      _canResend = false;
    });
    _startTimer();

    // Logique de renvoi du code
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_getResendMessage),
        backgroundColor: const Color(0xFF7CA498),
      ),
    );
  }

  void _handleVerify() async {
    setState(() => _isLoading = true);

    // Simuler la vérification
    await Future.delayed(const Duration(seconds: 2));

    String code = _controllers.map((c) => c.text).join();

    // Simulation: code correct = "123456"
    if (code == "123456") {
      setState(() => _isLoading = false);

      // Succès - naviguer vers l'écran suivant
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getSuccessMessage),
          backgroundColor: const Color(0xFF7CA498),
        ),
      );

      // Navigation selon le type de vérification
      if (widget.verificationType == PhoneVerificationType.forgotPassword) {
        // Naviguer vers l'écran de reset de mot de passe
         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => RecoverPasswordScreen()));
      } else {

         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
      }
    } else {
      setState(() {
        _isLoading = false;
        _isError = true;
      });

      // Déclencher l'animation de shake
      _shakeController.forward().then((_) {
        _shakeController.reset();
      });

      // Effacer les champs
      for (var controller in _controllers) {
        controller.clear();
      }

      // Remettre le focus sur le premier champ
      FocusScope.of(context).requestFocus(_focusNodes[0]);

      // Message d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid verification code. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}