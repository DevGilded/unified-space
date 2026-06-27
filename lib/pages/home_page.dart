import 'dart:ui'; // Required for BackdropFilter and ImageFilter
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/models/profile_model.dart';
import 'package:unified_space/pages/notes_page.dart';
import 'package:unified_space/pages/setting_page.dart';
import 'package:unified_space/provider/theme_provider.dart';
import 'package:unified_space/provider/timer_provider.dart';
import 'package:unified_space/widgets/calculator_popup.dart';
import 'package:unified_space/widgets/convert_popup.dart';
import 'package:unified_space/widgets/timer_popup.dart';

class ToolItem {
  final String name;
  final IconData icon;
  final Color color;
  final Function(BuildContext context)? onTap;

  ToolItem(this.name, this.icon, this.color, {this.onTap});
}

class HomePage extends StatefulWidget {
  final ProfileModel? profile;
  const HomePage({super.key, this.profile});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  // Mock data based on wireframe
  late final String userName = widget.profile?.username ?? "User";
  late final String currentMode = widget.profile?.role ?? "Student";

  final List<ToolItem> favoriteTools = [
    ToolItem(
      "Calculator",
      Icons.calculate_rounded,
      Colors.blue,
      onTap: (context) {
        showDialog(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.5),
          builder: (context) => const CalculatorPopup(),
        );
      },
    ),
    ToolItem(
      "Notes",
      Icons.book_rounded,
      Colors.purple,
      onTap: (context) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const NotesPage()));
      },
    ),
    // ToolItem("GPA Calc", Icons.school_rounded, Colors.orange),
  ];

  // Inside _HomePageState
  final List<ToolItem> allTools = [
    ToolItem(
      "Calc",
      Icons.calculate_rounded,
      Colors.blue,
      onTap: (context) {
        showDialog(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.5),
          builder: (context) => const CalculatorPopup(),
        );
      },
    ),
    ToolItem(
      "Notes",
      Icons.book_rounded,
      Colors.purple,
      onTap: (context) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => const NotesPage()));
      },
    ),
    ToolItem(
      "Convert",
      Icons.straighten_rounded,
      Colors.teal,
      onTap: (context) {
        showDialog(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.5),
          builder: (context) => const ConvertPopup(), // Hooked up here!
        );
      },
    ),
    ToolItem(
      "Timer",
      Icons.timer_rounded,
      Colors.redAccent,
      onTap: (context) {
        showDialog(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.5),
          builder: (context) => const TimerPopup(), // Call your new widget
        );
      },
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // We extend body behind AppBar so the glassy effect naturally blurs the scrolling content
      extendBodyBehindAppBar: true,
      backgroundColor: isDark
          ? const Color(0xFF0D0D12)
          : const Color(0xFFF3F4F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/uni_space_logo.png', // Replace with your image path
                color: colorScheme
                    .primary, // This tints the image to match your theme!
                width: 20,
                height: 20,
                fit: BoxFit
                    .contain, // Ensures the image scales correctly inside the 20x20 box
              ),
            ),
            const SizedBox(width: 12),
            Text(
              "Unified Space",
              style: TextStyle(
                fontFamily: themeProvider.fontFamily,
                fontWeight: FontWeight.w800,
                fontSize: themeProvider.textScale * 20,
                color: theme.textTheme.titleLarge?.color,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          // Watch the timer provider for notifications
          // Consumer<TimerProvider>(
          //   builder: (context, timerProvider, child) {
          //     return Stack(
          //       alignment: Alignment.center,
          //       children: [
          //         IconButton(
          //           icon: Icon(
          //             timerProvider.hasFinished
          //                 ? Icons
          //                       .notifications_active_rounded // Active icon
          //                 : Icons.notifications_outlined, // Normal icon
          //             color: timerProvider.hasFinished
          //                 ? Colors.redAccent
          //                 : null,
          //             size: themeProvider.textScale * 24,
          //           ),
          //           onPressed: () {
          //             if (timerProvider.hasFinished) {
          //               // Clear the notification state
          //               timerProvider.clearNotification();

          //               // Optional: Show a snackbar
          //               ScaffoldMessenger.of(context).showSnackBar(
          //                 SnackBar(
          //                   content: const Text("Focus Timer completed!"),
          //                   backgroundColor: isDark
          //                       ? Colors.grey[900]
          //                       : Colors.grey[800],
          //                   behavior: SnackBarBehavior.floating,
          //                   shape: RoundedRectangleBorder(
          //                     borderRadius: BorderRadius.circular(12),
          //                   ),
          //                 ),
          //               );
          //             } else {
          //               // Handle normal notifications tap here
          //             }
          //           },
          //         ),

          //         // Notification Indicator Dot
          //         if (timerProvider.hasFinished)
          //           Positioned(
          //             top: 12,
          //             right: 12,
          //             child: Container(
          //               width: 10,
          //               height: 10,
          //               decoration: BoxDecoration(
          //                 color: Colors.redAccent,
          //                 shape: BoxShape.circle,
          //                 border: Border.all(
          //                   color: isDark
          //                       ? const Color(0xFF0D0D12)
          //                       : const Color(0xFFF3F4F8),
          //                   width: 2,
          //                 ),
          //               ),
          //             ),
          //           ),
          //       ],
          //     );
          //   },
          // ),
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              size: themeProvider.textScale * 24,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SettingPage(profile: widget.profile),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // --- BACKGROUND GLOW MESH ---
          // Top right glowing orb
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? Colors.purpleAccent : Colors.blueAccent)
                    .withValues(alpha: 0.3),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80.0, sigmaY: 80.0),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          // Bottom left glowing orb
          Positioned(
            bottom: 50,
            left: -150,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? Colors.blueAccent : Colors.purpleAccent)
                    .withValues(alpha: 0.25),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80.0, sigmaY: 80.0),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          // --- MAIN SCROLLABLE CONTENT ---
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return Wrap(
                        children: [
                          Text(
                            "${_getGreeting()}, ",
                            style: TextStyle(
                              fontFamily: themeProvider.fontFamily,
                              fontSize: themeProvider.textScale * 28,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.5,
                            ),
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: themeProvider.fontFamily,
                                      fontSize: themeProvider.textScale * 28,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                                const Text(
                                  " 👋",
                                  style: TextStyle(fontSize: 28),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Glassy "Mode Active" Pill
                  GlassyCard(
                    isDark: isDark,
                    borderRadius: 30,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$currentMode Mode Active",
                          style: TextStyle(
                            fontFamily: themeProvider.fontFamily,
                            fontSize: themeProvider.textScale * 12,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Glassy Search Bar
                  // GlassyCard(
                  //   isDark: isDark,
                  //   padding: EdgeInsets.zero,
                  //   child: TextField(
                  //     controller: _searchController,
                  //     style: TextStyle(fontFamily: themeProvider.fontFamily),
                  //     decoration: InputDecoration(
                  //       hintText: 'Search tools...',
                  //       hintStyle: TextStyle(
                  //         fontFamily: themeProvider.fontFamily,
                  //         color: isDark ? Colors.white54 : Colors.black45,
                  //       ),
                  //       prefixIcon: Icon(
                  //         Icons.search,
                  //         color: isDark ? Colors.white54 : Colors.black45,
                  //       ),
                  //       border: InputBorder.none,
                  //       contentPadding: const EdgeInsets.symmetric(
                  //         vertical: 16,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // const SizedBox(height: 36),
                  _buildSectionTitle(context, "FAVORITES"),
                  const SizedBox(height: 16),

                  // Horizontal Favorites
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: favoriteTools.map((tool) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => tool.onTap?.call(context),
                            child: GlassyCard(
                              isDark: isDark,
                              borderRadius: 16,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: 14.0,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    tool.icon,
                                    size: themeProvider.textScale * 22,
                                    color: tool.color,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    tool.name,
                                    style: TextStyle(
                                      fontFamily: themeProvider.fontFamily,
                                      fontWeight: FontWeight.w600,
                                      fontSize: themeProvider.textScale * 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildSectionTitle(context, "ALL TOOLS"),
                  const SizedBox(height: 16),

                  // Grid View Tools
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.05,
                        ),
                    itemCount: allTools.length + 1, // +1 for "Add Tool"
                    itemBuilder: (context, index) {
                      if (index == allTools.length) {
                        return _buildAddToolCard(context, isDark);
                      }
                      return _buildToolCard(context, allTools[index], isDark);
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final themeProvider = context.watch<ThemeProvider>();

    return Text(
      title,
      style: TextStyle(
        fontFamily: themeProvider.fontFamily,
        fontSize: themeProvider.textScale * 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white54
            : Colors.black54,
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, ToolItem tool, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    final timerProvider = context
        .watch<TimerProvider>(); // Watch the timer state

    // Check if this card is the timer AND if it's currently running
    final bool isRunningTimer = tool.name == "Timer" && timerProvider.isRunning;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => tool.onTap?.call(context),
      child: GlassyCard(
        isDark: isDark,
        borderRadius: 24,
        child: Stack(
          // Wrap contents in a Stack to allow absolute positioning of the dot
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(themeProvider.textScale * 18),
                    decoration: BoxDecoration(
                      color: tool.color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: tool.color.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: -5,
                        ),
                      ],
                    ),
                    child: Icon(
                      tool.icon,
                      size: themeProvider.textScale * 32,
                      color: tool.color,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tool.name,
                    style: TextStyle(
                      fontFamily: themeProvider.fontFamily,
                      fontSize: themeProvider.textScale * 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Notification Indicator Dot
            if (isRunningTimer)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF1E1E24)
                          : Colors.white, // Match background slightly
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.redAccent.withValues(alpha: 0.5),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddToolCard(BuildContext context, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {}, // Navigate to Customization Page
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: isDark
              ? Colors.white.withValues(alpha: 0.02)
              : Colors.black.withValues(alpha: 0.02),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(themeProvider.textScale * 12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.05),
              ),
              child: Icon(
                Icons.add_rounded,
                size: themeProvider.textScale * 32,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Add Tool",
              style: TextStyle(
                fontFamily: themeProvider.fontFamily,
                fontSize: themeProvider.textScale * 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A Reusable Glassmorphism Card Widget
class GlassyCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const GlassyCard({
    super.key,
    required this.child,
    required this.isDark,
    this.borderRadius = 24.0,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              // Adds a crisp highlight on the border to simulate glass edges
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.8),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 24,
                spreadRadius: -5,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
