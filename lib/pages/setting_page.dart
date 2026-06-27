import 'dart:ui'; // Required for BackdropFilter and ImageFilter
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/models/profile_model.dart';
import 'package:unified_space/pages/on_boarding_page.dart';

// In your actual app, you would uncomment the import below and delete the local themeProvider.
import 'package:unified_space/provider/theme_provider.dart';
import 'package:unified_space/services/storage_service.dart';

class SettingPage extends StatelessWidget {
  final ProfileModel? profile;

  const SettingPage({super.key, this.profile});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: isDark
          ? const Color(0xFF0D0D12)
          : const Color(0xFFF3F4F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        title: Text(
          "Settings",
          style: TextStyle(
            fontFamily: themeProvider.fontFamily,
            fontWeight: FontWeight.w800,
            fontSize: 22 * themeProvider.textScale,
            color: isDark ? Colors.white : Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // --- BACKGROUND GLOW MESH ---
          // Top left glowing orb
          Positioned(
            top: -50,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? Colors.blueAccent : Colors.tealAccent)
                    .withValues(alpha: 0.25),
              ),
            ),
          ),
          // Bottom right glowing orb
          Positioned(
            bottom: 100,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isDark ? Colors.purpleAccent : Colors.pinkAccent)
                    .withValues(alpha: 0.2),
              ),
            ),
          ),

          // Full Screen Blur covering the orbs
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80.0, sigmaY: 80.0),
              child: Container(color: Colors.transparent),
            ),
          ),

          // --- MAIN SETTINGS CONTENT ---
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                // --- PROFILE SECTION ---
                _buildProfileCard(context, isDark),
                const SizedBox(height: 36),

                // --- APPEARANCE SECTION ---
                _buildSectionTitle(context, "APPEARANCE", isDark),
                const SizedBox(height: 12),
                _buildThemeToggle(context, isDark),
                const SizedBox(height: 24),
                _buildAccentColorSection(context, isDark),
                const SizedBox(height: 24),
                _buildTypographySection(context, isDark),
                const SizedBox(height: 24),
                _buildPreviewSection(context, isDark),
                const SizedBox(height: 36),

                // --- DASHBOARD SECTION ---
                _buildSectionTitle(context, "DASHBOARD", isDark),
                const SizedBox(height: 12),
                _buildSettingsGroup(
                  context,
                  isDark: isDark,
                  children: [
                    _buildSettingsTile(
                      context,
                      isDark: isDark,
                      icon: Icons.dashboard_customize_rounded,
                      title: "Customize Tools",
                      onTap: () {
                        // TODO: Navigate to Tool Customization Page
                      },
                      showTrailing: true,
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // --- DATA SECTION ---
                _buildSectionTitle(context, "DATA", isDark),
                const SizedBox(height: 12),
                _buildSettingsGroup(
                  context,
                  isDark: isDark,
                  children: [
                    _buildSettingsTile(
                      context,
                      isDark: isDark,
                      icon: Icons.download_rounded,
                      title: "Export JSON",
                      onTap: () {},
                    ),
                    _buildDivider(isDark),
                    _buildSettingsTile(
                      context,
                      isDark: isDark,
                      icon: Icons.cloud_upload_rounded,
                      title: "Backup Data",
                      onTap: () {},
                    ),
                    _buildDivider(isDark),
                    _buildSettingsTile(
                      context,
                      isDark: isDark,
                      icon: Icons.delete_forever_rounded,
                      title: "Reset Profile",
                      textColor: Colors.redAccent,
                      iconColor: Colors.redAccent,
                      onTap: () {
                        final storage = StorageService();
                        storage.deleteProfile();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const OnBoardingPage(),
                            ),
                            (Route<dynamic> route) => false,
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // --- ABOUT SECTION ---
                _buildSectionTitle(context, "ABOUT", isDark),
                const SizedBox(height: 12),
                _buildSettingsGroup(
                  context,
                  isDark: isDark,
                  children: [
                    _buildSettingsTile(
                      context,
                      isDark: isDark,
                      icon: Icons.info_outline_rounded,
                      title: "App Version",
                      trailingText: "1.0.0",
                      showTrailing: false,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    final primary = Theme.of(context).colorScheme.primary;

    return GlassyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: primary.withValues(alpha: 0.2),
            child: Icon(
              Icons.face_retouching_natural,
              size: 40,
              color: primary,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile?.username ?? "User",
                  style: TextStyle(
                    fontFamily: themeProvider.fontFamily,
                    fontSize: themeProvider.textScale * 24,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    profile?.role ?? "General User",
                    style: TextStyle(
                      fontFamily: themeProvider.fontFamily,
                      fontSize: themeProvider.textScale * 12,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            color: isDark ? Colors.white54 : Colors.grey[600],
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: themeProvider.fontFamily,
          fontSize: themeProvider.textScale * 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          color: isDark ? Colors.white54 : Colors.black54,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(
    BuildContext context, {
    required List<Widget> children,
    required bool isDark,
  }) {
    return GlassyCard(
      isDark: isDark,
      padding: EdgeInsets.zero,
      borderRadius: 24,
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required bool isDark,
    Color? iconColor,
    Color? textColor,
    bool showTrailing = false,
    String? trailingText,
  }) {
    final themeProvider = context.watch<ThemeProvider>();
    final defaultIconColor = isDark ? Colors.white70 : Colors.grey[700];
    final defaultTextColor = isDark
        ? Colors.white.withValues(alpha: 0.9)
        : Colors.black87;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: (iconColor ?? defaultIconColor)!.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 22, color: iconColor ?? defaultIconColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: themeProvider.fontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 16 * themeProvider.textScale,
          color: textColor ?? defaultTextColor,
        ),
      ),
      trailing: trailingText != null
          ? Text(
              trailingText,
              style: TextStyle(
                fontFamily: themeProvider.fontFamily,
                fontSize: themeProvider.textScale * 14,
                color: isDark ? Colors.white54 : Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            )
          : (showTrailing
                ? Icon(
                    Icons.chevron_right_rounded,
                    color: isDark ? Colors.white30 : Colors.grey[400],
                  )
                : null),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      indent: 72, // Aligns with the text
      color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.05),
    );
  }

  Widget _buildThemeToggle(BuildContext context, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    return _buildSettingsGroup(
      context,
      isDark: isDark,
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.brightness_6_rounded,
              size: 22,
              color: Colors.amber,
            ),
          ),
          title: Text(
            "Dark Mode",
            style: TextStyle(
              fontFamily: themeProvider.fontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 16 * themeProvider.textScale,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.9)
                  : Colors.black87,
            ),
          ),
          trailing: Switch(
            value: isDark,
            activeColor: Theme.of(context).colorScheme.primary,
            activeTrackColor: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.3),
            onChanged: (value) {
              context.read<ThemeProvider>().toggleThemeMode(value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAccentColorSection(BuildContext context, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Accent Color",
          style: TextStyle(
            fontFamily: themeProvider.fontFamily,
            fontSize: themeProvider.textScale * 16,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildColorCard(
                      context,
                      "Terracotta",
                      "Warm clay",
                      const Color(0xFFCC5933),
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildColorCard(
                      context,
                      "Ocean",
                      "Cool blue",
                      const Color(0xFF2680D9),
                      isDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildColorCard(
                      context,
                      "Forest",
                      "Deep green",
                      const Color(0xFF358D5A),
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildColorCard(
                      context,
                      "Lavender",
                      "Soft purple",
                      const Color(0xFF8C69D3),
                      isDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTypographySection(BuildContext context, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Typography",
          style: TextStyle(
            fontFamily: themeProvider.fontFamily,
            fontSize: themeProvider.textScale * 16,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildFontCard(context, "Modern", "Roboto", isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFontCard(context, "Classic", "Georgia", isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFontCard(context, "Mono", "Courier", isDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildSizeCard(context, "Small", 0.85, 14, isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSizeCard(context, "Medium", 1.0, 18, isDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSizeCard(context, "Large", 1.2, 22, isDark),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewSection(BuildContext context, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    return GlassyCard(
      isDark: isDark,
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.visibility_outlined,
                size: 18,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
              const SizedBox(width: 8),
              Text(
                "LIVE PREVIEW",
                style: TextStyle(
                  fontFamily: themeProvider.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "Study Session — Thursday",
            style: TextStyle(
              fontFamily: themeProvider.fontFamily,
              fontSize: 18 * themeProvider.textScale,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Finished reviewing all flashcard decks for the midterm. Feeling confident about algorithms — the BST problems clicked today.",
            style: TextStyle(
              fontFamily: themeProvider.fontFamily,
              fontSize: 14 * themeProvider.textScale,
              color: isDark ? Colors.white70 : Colors.black87,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildTag(context, "study", isDark),
              _buildTag(context, "midterm", isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorCard(
    BuildContext context,
    String title,
    String subtitle,
    Color color,
    bool isDark,
  ) {
    final themeProvider = context.watch<ThemeProvider>();
    final bool isActive = themeProvider.seedColor == color;

    return GestureDetector(
      onTap: () => context.read<ThemeProvider>().setThemeColor(color),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.15)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? color : (isDark ? Colors.white12 : Colors.white),
            width: isActive ? 2 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 2,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              child: isActive
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: themeProvider.fontFamily,
                      fontSize: themeProvider.textScale * 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: themeProvider.fontFamily,
                      fontSize: themeProvider.textScale * 11,
                      color: isDark ? Colors.white54 : Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFontCard(
    BuildContext context,
    String title,
    String fontFamily,
    bool isDark,
  ) {
    final themeProvider = context.watch<ThemeProvider>();
    final bool isActive = themeProvider.fontFamily == fontFamily;
    final activeColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => context.read<ThemeProvider>().changeFont(fontFamily),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.15)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? activeColor
                : (isDark ? Colors.white12 : Colors.white),
            width: isActive ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Aa",
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: themeProvider.textScale * 26,
                height: 1,
                color: isActive
                    ? activeColor
                    : (isDark ? Colors.white : Colors.black87),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontFamily: themeProvider.fontFamily,
                fontSize: themeProvider.textScale * 13,
                fontWeight: FontWeight.bold,
                color: isActive
                    ? activeColor
                    : (isDark ? Colors.white54 : Colors.grey[600]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSizeCard(
    BuildContext context,
    String title,
    double scale,
    double previewSize,
    bool isDark,
  ) {
    final themeProvider = context.watch<ThemeProvider>();
    final bool isActive = themeProvider.textScale == scale;
    final activeColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () => context.read<ThemeProvider>().changeTextScale(scale),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.15)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive
                ? activeColor
                : (isDark ? Colors.white12 : Colors.white),
            width: isActive ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 32,
              child: Center(
                child: Text(
                  "T",
                  style: TextStyle(
                    fontSize: themeProvider.textScale * previewSize,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    color: isActive
                        ? activeColor
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontFamily: themeProvider.fontFamily,
                fontSize: themeProvider.textScale * 12,
                fontWeight: FontWeight.bold,
                color: isActive
                    ? activeColor
                    : (isDark ? Colors.white54 : Colors.grey[600]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text, bool isDark) {
    final themeProvider = context.watch<ThemeProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primary.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12 * themeProvider.textScale,
          fontWeight: FontWeight.w700,
          color: primary,
        ),
      ),
    );
  }
}

/// Reusable Glassmorphism Card Widget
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
