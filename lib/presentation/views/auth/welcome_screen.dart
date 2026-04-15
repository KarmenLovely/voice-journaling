import 'package:flutter/material.dart';
import 'package:voice_journaling/presentation/views/auth/sign_up_screen.dart';
import 'dart:math';

import 'login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _inertiaController;
  late AnimationController _gradientController;
  late AnimationController _glowController;
  late Animation<double> _inertiaAnimation;
  late Animation<double> _gradientAnimation;
  late Animation<double> _glowAnimation;

  // Configuration des positions optimisées avec plus d'espace
  final List<ImagePosition> _positions = [
    ImagePosition(left: 30, top: 80, width: 160, height: 160, angle: 12, depth: 1),
    ImagePosition(left: 200, top: 120, width: 180, height: 180, angle: -8, depth: 2),
    ImagePosition(left: 50, top: 280, width: 200, height: 200, angle: 6, depth: 3),
    ImagePosition(left: 260, top: 240, width: 170, height: 170, angle: -12, depth: 4),
  ];

  // Emojis avec backgrounds magnifiques
  final List<EmojiData> _emotions = [
    EmojiData(
      emoji: '😊',
      emotion: 'Joy',
      primaryColor: const Color(0xFFFFB74D),
      secondaryColor: const Color(0xFFFFA726),
      accentColor: const Color(0xFFFF9800),
      gradient: [const Color(0xFFFFE082), const Color(0xFFFFB74D), const Color(0xFFFF9800)],
    ),
    EmojiData(
      emoji: '😌',
      emotion: 'Calm',
      primaryColor: const Color(0xFF64B5F6),
      secondaryColor: const Color(0xFF42A5F5),
      accentColor: const Color(0xFF1E88E5),
      gradient: [const Color(0xFFBBDEFB), const Color(0xFF64B5F6), const Color(0xFF1E88E5)],
    ),
    EmojiData(
      emoji: '😢',
      emotion: 'Sad',
      primaryColor: const Color(0xFF81C784),
      secondaryColor: const Color(0xFF66BB6A),
      accentColor: const Color(0xFF4CAF50),
      gradient: [const Color(0xFFC8E6C9), const Color(0xFF81C784), const Color(0xFF4CAF50)],
    ),
    EmojiData(
      emoji: '😠',
      emotion: 'Angry',
      primaryColor: const Color(0xFFBA68C8),
      secondaryColor: const Color(0xFFAB47BC),
      accentColor: const Color(0xFF9C27B0),
      gradient: [const Color(0xFFE1BEE7), const Color(0xFFBA68C8), const Color(0xFF9C27B0)],
    ),
  ];

  double _rotation = 0.0;
  double _velocity = 0.0;
  bool _isInteracting = false;

  @override
  void initState() {
    super.initState();

    // Animation d'inertie
    _inertiaController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _inertiaAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _inertiaController, curve: Curves.decelerate),
    );

    // Animation du gradient de fond
    _gradientController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
    _gradientAnimation = Tween<double>(begin: 0, end: 1).animate(_gradientController);

    // Animation de glow pour le bouton
    _glowController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _inertiaAnimation.addListener(() {
      setState(() {
        _rotation += _velocity * (1 - _inertiaAnimation.value) * 0.02;
      });
    });

    // Démarrer les animations continues
    _gradientController.repeat(reverse: true);
    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _inertiaController.dispose();
    _gradientController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    _inertiaController.stop();
    _velocity = 0;
    setState(() {
      _isInteracting = true;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      double sensitivity = 0.004;
      double deltaX = details.delta.dx;
      _rotation += deltaX * sensitivity;
      _velocity = deltaX * sensitivity;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _isInteracting = false;
    });

    if (_velocity.abs() > 0.001) {
      _inertiaController.reset();
      _inertiaController.forward();
    }
  }

  ImagePosition _getInterpolatedPosition(int imageIndex) {
    double imagePosition = imageIndex - _rotation;

    while (imagePosition < 0) imagePosition += _positions.length;
    while (imagePosition >= _positions.length) imagePosition -= _positions.length;

    int currentIndex = imagePosition.floor();
    int nextIndex = (currentIndex + 1) % _positions.length;
    double fraction = imagePosition - currentIndex;

    ImagePosition current = _positions[currentIndex];
    ImagePosition next = _positions[nextIndex];

    return ImagePosition(
      left: _lerpDouble(current.left, next.left, fraction),
      top: _lerpDouble(current.top, next.top, fraction),
      width: _lerpDouble(current.width, next.width, fraction),
      height: _lerpDouble(current.height, next.height, fraction),
      angle: _lerpDouble(current.angle, next.angle, fraction),
      depth: _lerpDouble(current.depth.toDouble(), next.depth.toDouble(), fraction).round(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: AnimatedBuilder(
          animation: Listenable.merge([_gradientAnimation, _glowAnimation]),
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.5, 1.0],
                  colors: [
                    Color.lerp(const Color(0xFF4A645C), const Color(0xFF5B7A6F), _gradientAnimation.value)!,
                    Color.lerp(const Color(0xFF6B8A7F), const Color(0xFF7ca498), _gradientAnimation.value)!,
                    Color.lerp(const Color(0xFF7ca498), const Color(0xFF8DB4A8), _gradientAnimation.value)!,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  // Fond avec effet de dégradé dynamique animé
                  Positioned(
                    left: -50,
                    top: -50,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: _isInteracting ? 450 : 400,
                      height: _isInteracting ? 450 : 400,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withOpacity(0.08),
                            Colors.white.withOpacity(0.02),
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.05),
                            blurRadius: 100,
                            spreadRadius: 50,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Zone de swipe élargie (invisible mais interactive)
                  Positioned(
                    top: 60,
                    left: 0,
                    right: 0,
                    height: 400,
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),

                  // Cartes d'émojis avec backgrounds magnifiques
                  ...List.generate(_emotions.length, (imageIndex) {
                    ImagePosition pos = _getInterpolatedPosition(imageIndex);
                    EmojiData emojiData = _emotions[imageIndex];

                    return Positioned(
                      left: pos.left,
                      top: pos.top,
                      child: EnhancedEmojiCard(
                        emojiData: emojiData,
                        width: pos.width,
                        height: pos.height,
                        angle: pos.angle,
                        depth: pos.depth.toDouble(),
                        rotationProgress: _rotation % 1,
                        isInteracting: _isInteracting,
                      ),
                    );
                  }),

                  // Indicateurs de swipe améliorés
                  if (!_isInteracting)
                    Positioned(
                      top: 460,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_back_ios,
                              color: Colors.white.withOpacity(0.8),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Swipe to explore emotions",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                                fontFamily: 'DMSans',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white.withOpacity(0.8),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Express What You Feel",
                          style: TextStyle(
                            fontFamily: 'DMSans',
                            fontSize: 45,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            const textSpan = TextSpan(
                              text: "Record your voice, explore your emotions\n"
                                  "and take gentle care of yourself.",
                              style: TextStyle(
                                fontFamily: 'DMSans',
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                                height: 1.4,
                              ),
                            );

                            final textPainter = TextPainter(
                              text: textSpan,
                              maxLines: 2,
                              textDirection: TextDirection.ltr,
                            )..layout(maxWidth: constraints.maxWidth);

                            double textWidth = textPainter.width;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(textSpan),
                                const SizedBox(height: 35),

                                // Bouton avec effet de glow amélioré
                                Align(
                                  alignment: Alignment.center,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.3 * _glowAnimation.value),
                                          blurRadius: 25 * _glowAnimation.value,
                                          spreadRadius: 3 * _glowAnimation.value,
                                        ),
                                        BoxShadow(
                                          color: const Color(0xFF4A645C).withOpacity(0.2 * _glowAnimation.value),
                                          blurRadius: 40 * _glowAnimation.value,
                                          spreadRadius: 1 * _glowAnimation.value,
                                        ),
                                      ],
                                    ),
                                    child: SizedBox(
                                      width: textWidth + 80,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUpScreen()));

                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Colors.black,
                                          padding: const EdgeInsets.symmetric(vertical: 20),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          elevation: 12,
                                        ),
                                        child: const Text(
                                          "Get Started",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontFamily: 'DMSans',
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),

                                Align(
                                  alignment: Alignment.center,
                                  child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 14,
                                        height: 1.3,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text: "Already have an account? ",
                                        ),
                                        WidgetSpan(
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                                            },
                                            child: Text(
                                              "Sign In",
                                              style: TextStyle(
                                                fontFamily: 'DM Sans',
                                                color: Colors.white.withOpacity(0.95),
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                decoration: TextDecoration.underline,
                                                decorationColor: Colors.white.withOpacity(0.8),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 50),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  double _lerpDouble(double a, double b, double t) {
    return a + (b - a) * t;
  }
}

class EmojiData {
  final String emoji;
  final String emotion;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final List<Color> gradient;

  EmojiData({
    required this.emoji,
    required this.emotion,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.gradient,
  });
}

class ImagePosition {
  final double left;
  final double top;
  final double width;
  final double height;
  final double angle;
  final int depth;

  ImagePosition({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.angle,
    required this.depth,
  });
}

class EnhancedEmojiCard extends StatelessWidget {
  final EmojiData emojiData;
  final double width;
  final double height;
  final double angle;
  final double depth;
  final double rotationProgress;
  final bool isInteracting;

  const EnhancedEmojiCard({
    super.key,
    required this.emojiData,
    required this.width,
    required this.height,
    required this.angle,
    required this.depth,
    required this.rotationProgress,
    required this.isInteracting,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isInteracting ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(rotationProgress * 0.12)
          ..rotateY(rotationProgress * 0.08)
          ..rotateZ(angle * pi / 180),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: emojiData.gradient,
            ),
            boxShadow: [
              // Ombre principale
              BoxShadow(
                color: Colors.black.withOpacity(0.3 + (depth * 0.05)),
                blurRadius: 25 + (depth * 6),
                spreadRadius: 3 + (depth * 1.5),
                offset: Offset(0, 10 + (depth * 3)),
              ),
              // Ombre colorée basée sur l'émotion
              BoxShadow(
                color: emojiData.primaryColor.withOpacity(0.3),
                blurRadius: 35,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              // Lueur interne
              BoxShadow(
                color: Colors.white.withOpacity(0.1),
                blurRadius: 8,
                spreadRadius: -2,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              children: [
                // Background avec motif subtil
                Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.3),
                      radius: 1.2,
                      colors: [
                        Colors.white.withOpacity(0.15),
                        Colors.transparent,
                        emojiData.accentColor.withOpacity(0.1),
                      ],
                    ),
                  ),
                ),

                // Emoji centré avec ombre
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      emojiData.emoji,
                      style: TextStyle(
                        fontSize: width * 0.35,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),

                // Label d'émotion avec style amélioré
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: emojiData.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          emojiData.emotion,
                          style: TextStyle(
                            fontSize: width > 180 ? 12 : 10,
                            fontWeight: FontWeight.w700,
                            color: emojiData.accentColor,
                            fontFamily: 'DMSans',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Effet de brillance sur le bord
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: height * 0.3,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.2),
                          Colors.transparent,
                        ],
                      ),
                    ),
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