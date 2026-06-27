import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/pages/role_selection_page.dart';
import 'package:unified_space/provider/theme_provider.dart';

class OnBoardingPage extends StatefulWidget {
  const OnBoardingPage({super.key});

  @override
  State<OnBoardingPage> createState() => _OnBoardingPageState();
}

class _OnBoardingPageState extends State<OnBoardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;

    // --- SMART THEME ADAPTATION ---

    // 1. Background Gradient:
    // In Light mode: Vibrant primary colors.
    // In Dark mode: Deep, dark shades that fade cleanly into the dark scaffold background.
    final bgTop = isDark
        ? primaryColor.withValues(alpha: 0.4)
        : primaryColor.withValues(red: 0.75, green: 0.75, blue: 0.75);

    final bgMid = isDark
        ? primaryColor.withValues(alpha: 0.15)
        : primaryColor.withValues(alpha: 0.7);

    final bgBottom = isDark
        ? Theme.of(context)
              .scaffoldBackgroundColor // Blends seamlessly into dark mode apps
        : primaryColor;

    // 2. Knockout Button Color:
    // Must remain highly contrasting so the text "hole" is legible against the dark bottom background.
    final buttonSurfaceColor = isDark ? Colors.grey[200]! : Colors.white;

    // 3. Decorator Opacity: Softer in dark mode to avoid glaring circles.
    final decoratorOpacity = isDark ? 0.05 : 0.15;

    return Scaffold(
      backgroundColor: bgBottom, // Failsafe fallback
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [bgTop, bgMid, bgBottom],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Decorative Blurs
          Positioned(
            top: -100,
            right: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: decoratorOpacity),
                ),
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.5),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: decoratorOpacity),
                ),
              ),
            ),
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 32.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Image.asset(
                                'assets/images/uni_space_logo.png', // Replace with your image path
                                color: Colors
                                    .white, // This tints the image to match your theme!
                                width: 48,
                                height: 48,
                                fit: BoxFit
                                    .contain, // Ensures the image scales correctly inside the 48x48 box
                              ),
                            ),
                            const SizedBox(height: 40),

                            Text(
                              'UNIFIED\nSPACE',
                              style: TextStyle(
                                fontFamily: themeProvider.fontFamily,
                                fontWeight: FontWeight.w900,
                                fontSize: themeProvider.textScale * 56.0,
                                color: Colors.white,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 24),

                            Text(
                              'Bring all your essential\ntools together in one\npowerful space.',
                              style: TextStyle(
                                fontFamily: themeProvider.fontFamily,
                                fontWeight: FontWeight.w400,
                                fontSize: 20.0,
                                color: Colors.white.withValues(alpha: 0.85),
                                height: themeProvider.textScale * 1.5,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16.0),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    buttonSurfaceColor, // Adapts slightly for dark mode
                                    BlendMode.srcOut,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        height: 64.0,
                                        width: double.infinity,
                                        color: Colors.transparent,
                                      ),
                                      Text(
                                        "Get Started",
                                        style: TextStyle(
                                          fontFamily: themeProvider.fontFamily,
                                          fontSize:
                                              themeProvider.textScale * 24.0,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                          color: Colors
                                              .black, // Must be black to punch the hole
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned.fill(
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      splashColor: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      highlightColor: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      onTap: () {
                                        // if (context.mounted) {
                                        //   Navigator.of(
                                        //     context,
                                        //   ).pushAndRemoveUntil(
                                        //     MaterialPageRoute(
                                        //       builder: (context) =>
                                        //           const HomePage(),
                                        //     ),
                                        //     (Route<dynamic> route) => false,
                                        //   );
                                        // }

                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const RoleSelectionPage(),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
