import 'dart:ui'; // Required for BackdropFilter and ImageFilter
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/pages/note_entry_page.dart';
import 'package:unified_space/provider/theme_provider.dart';
import '/util/database_helper.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  // State variables for managing entries and search
  List<Map<String, dynamic>> _allEntries = [];
  bool _isLoading = true;

  // Controllers and state for the search feature
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refreshEntries();

    // Listen to search input changes to trigger UI updates
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  // Fetches data from the database and updates state
  Future<void> _refreshEntries() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.readAllJournalEntries();
    if (mounted) {
      setState(() {
        _allEntries = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    // Forcefully hide any open snackbars before leaving the screen
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    // --- ADVANCED SEARCH FILTER LOGIC ---
    final filteredEntries = _allEntries.where((entry) {
      if (_searchQuery.trim().isEmpty) return true;

      final title = (entry['title'] ?? '').toString().toLowerCase();
      final content = (entry['content'] ?? '').toString().toLowerCase();
      final tags = (entry['tags'] ?? '').toString().toLowerCase();

      if (_searchQuery.startsWith('desc:')) {
        // Filter by description/content
        final query = _searchQuery.replaceFirst('desc:', '').trim();
        if (query.isEmpty) return true;
        return content.contains(query);
      } else if (_searchQuery.startsWith('tags:')) {
        // Filter by tags (handles comma separated searches like "tags: note, idea")
        final query = _searchQuery.replaceFirst('tags:', '').trim();
        if (query.isEmpty) return true;

        final searchTags = query
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        // Returns true only if the entry contains ALL searched tags
        return searchTags.every((searchTag) => tags.contains(searchTag));
      } else {
        // Plain text -> filter by title only
        return title.contains(_searchQuery.trim());
      }
    }).toList();
    // ------------------------------------

    return Scaffold(
      extendBodyBehindAppBar: true, // Crucial for the glassy effect
      backgroundColor: isDark
          ? const Color(0xFF0D0D12)
          : const Color(0xFFF3F4F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        title: Text(
          "Notes",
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
                color: (isDark ? Colors.tealAccent : Colors.purpleAccent)
                    .withValues(alpha: 0.25),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80.0, sigmaY: 80.0),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          // --- MAIN CONTENT ---
          SafeArea(
            child: Column(
              children: [
                // The Search Bar
                _buildSearchBar(themeProvider, isDark),

                // The main content area
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _allEntries.isEmpty
                      ? _buildEmptyState(
                          themeProvider,
                          isDark,
                          "No journal entries yet.\nTap + to write your first thought!",
                        )
                      : filteredEntries.isEmpty
                      ? _buildEmptyState(
                          themeProvider,
                          isDark,
                          "No entries match your search.",
                        )
                      : _buildEntriesList(
                          filteredEntries,
                          themeProvider,
                          isDark,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewEntryModal(context),
        elevation: 4,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        icon: Icon(
          Icons.edit_note,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
        label: Text(
          "New Entry",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
            fontFamily: themeProvider.fontFamily,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(ThemeProvider themeProvider, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: GlassyCard(
        isDark: isDark,
        padding: EdgeInsets.zero,
        borderRadius: 24,
        child: TextField(
          controller: _searchController,
          style: TextStyle(
            fontFamily: themeProvider.fontFamily,
            fontSize: 16 * themeProvider.textScale,
            color: isDark ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: "Search title, desc: or tags:...",
            hintStyle: TextStyle(
              color: isDark ? Colors.white54 : Colors.black45,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      size: 20,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      FocusScope.of(context).unfocus();
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    ThemeProvider themeProvider,
    bool isDark,
    String message,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: GlassyCard(
          isDark: isDark,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.black87,
                fontFamily: themeProvider.fontFamily,
                fontSize: 16 * themeProvider.textScale,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEntriesList(
    List<Map<String, dynamic>> entries,
    ThemeProvider themeProvider,
    bool isDark,
  ) {
    // Helper to safely parse both ISO formats and your custom String format
    DateTime parseDate(String? dateStr) {
      if (dateStr == null || dateStr.trim().isEmpty) return DateTime(1970);
      try {
        final isoDate = DateTime.tryParse(dateStr);
        if (isoDate != null) return isoDate;
        return DateFormat.yMMMMd().add_jm().parse(dateStr);
      } catch (e) {
        return DateTime(1970);
      }
    }

    final sortedEntries = List<Map<String, dynamic>>.from(entries)
      ..sort((a, b) {
        final dateA = parseDate(a['updated_at'] ?? a['created_at']);
        final dateB = parseDate(b['updated_at'] ?? b['created_at']);
        return dateB.compareTo(dateA); // Newest first
      });

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        20,
        10,
        20,
        100, // Extra bottom padding for FAB
      ),
      itemCount: sortedEntries.length,
      itemBuilder: (context, index) {
        final entry = sortedEntries[index];

        // --- TAG PROCESSING LOGIC ---
        final rawTags = entry['tags']?.toString().trim() ?? '';
        final allTags = rawTags.isNotEmpty
            ? rawTags
                  .split(',')
                  .map((t) => t.trim())
                  .where((t) => t.isNotEmpty)
                  .toList()
            : <String>[];

        const int maxTagsToShow = 2; // Change this to show more/less tags
        final displayTags = allTags.take(maxTagsToShow).toList();
        final extraTagsCount = allTags.length > maxTagsToShow
            ? allTags.length - maxTagsToShow
            : 0;
        // ----------------------------

        return Dismissible(
          key: Key(entry['id'].toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 16.0),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(
                24,
              ), // Match GlassyCard radius
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24.0),
            child: const Icon(
              Icons.delete_sweep,
              color: Colors.white,
              size: 32,
            ),
          ),
          onDismissed: (direction) async {
            final deletedEntry = sortedEntries[index];
            final int entryId = deletedEntry['id'];

            // Optimistically update UI
            setState(() {
              _allEntries.removeWhere((e) => e['id'] == entryId);
            });

            // Delete from DB in background
            await DatabaseHelper.instance.deleteJournalEntry(entryId);

            if (context.mounted) {
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Entry deleted",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontFamily: themeProvider.fontFamily,
                    ),
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 3),
                  margin: const EdgeInsets.only(
                    bottom: 80.0,
                    left: 16.0,
                    right: 16.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  action: SnackBarAction(
                    label: "Undo",
                    textColor: Colors.orangeAccent,
                    onPressed: () async {
                      // Restore the entry
                      await DatabaseHelper.instance.insertJournalEntry(
                        deletedEntry,
                      );
                      await _refreshEntries();
                    },
                  ),
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: NoteEntryCard(
              title: entry['title'],
              moodEmoji: entry['mood'] ?? "😐",
              excerpt: entry['content'],
              date: entry['updated_at'] ?? entry['created_at'] ?? '',
              tags: displayTags,
              additionalTagsCount: extraTagsCount,
              isDark: isDark,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NoteEntryPage(id: entry['id']),
                  ),
                );

                // Refresh data when returning from the Entry Page in case it was edited
                if (mounted) {
                  _refreshEntries();
                }
              },
            ),
          ),
        );
      },
    );
  }

  void _showNewEntryModal(BuildContext context) {
    final titleController = TextEditingController();
    final excerptController = TextEditingController();
    final themeProvider = context.read<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Transparent for Glassy effect
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
            child: Container(
              color: isDark
                  ? const Color(0xFF1E1E1E).withValues(alpha: 0.8)
                  : Colors.white.withValues(alpha: 0.9),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "New Journal Entry",
                    style: TextStyle(
                      fontSize: 24 * themeProvider.textScale,
                      fontWeight: FontWeight.w800,
                      fontFamily: themeProvider.fontFamily,
                      letterSpacing: -0.5,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title Input
                  GlassyCard(
                    isDark: isDark,
                    padding: EdgeInsets.zero,
                    borderRadius: 16,
                    child: TextField(
                      controller: titleController,
                      style: TextStyle(
                        fontFamily: themeProvider.fontFamily,
                        fontSize: 16 * themeProvider.textScale,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: "What's on your mind?",
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Excerpt Input
                  GlassyCard(
                    isDark: isDark,
                    padding: EdgeInsets.zero,
                    borderRadius: 16,
                    child: TextField(
                      controller: excerptController,
                      maxLines: 4,
                      style: TextStyle(
                        fontFamily: themeProvider.fontFamily,
                        fontSize: 16 * themeProvider.textScale,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: "Jot down your thoughts...",
                        hintStyle: TextStyle(
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                      onPressed: () async {
                        if (titleController.text.isNotEmpty &&
                            excerptController.text.isNotEmpty) {
                          final String now = DateFormat.yMMMMd()
                              .add_jm()
                              .format(DateTime.now());

                          final int newEntryId = await DatabaseHelper.instance
                              .insertJournalEntry({
                                'title': titleController.text,
                                'content': excerptController.text,
                                'mood': '😐',
                                'tags': 'note',
                                'created_at': now,
                                'updated_at': now,
                              });

                          if (context.mounted) Navigator.pop(context);

                          if (context.mounted) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    NoteEntryPage(id: newEntryId),
                              ),
                            );
                            // Refresh the list state when coming back
                            _refreshEntries();
                          }
                        }
                      },
                      child: Text(
                        "Save & Continue",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16 * themeProvider.textScale,
                          fontFamily: themeProvider.fontFamily,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class NoteEntryCard extends StatelessWidget {
  final String title;
  final String moodEmoji;
  final String excerpt;
  final String date;
  final List<String> tags;
  final int additionalTagsCount;
  final bool isDark;
  final VoidCallback onTap;

  const NoteEntryCard({
    super.key,
    required this.title,
    required this.moodEmoji,
    required this.excerpt,
    required this.date,
    required this.tags,
    this.additionalTagsCount = 0,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: GlassyCard(
        isDark: isDark,
        borderRadius: 24,
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: themeProvider.fontFamily,
                      fontSize: 22 * themeProvider.textScale,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(moodEmoji, style: const TextStyle(fontSize: 18)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              excerpt,
              style: TextStyle(
                fontFamily: themeProvider.fontFamily,
                color: isDark ? Colors.white70 : Colors.grey[700],
                fontSize: 15 * themeProvider.textScale,
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.only(top: 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.white12 : Colors.grey[300]!,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    date.toUpperCase(),
                    style: TextStyle(
                      fontFamily: themeProvider.fontFamily,
                      fontSize: 12 * themeProvider.textScale,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: isDark ? Colors.white54 : Colors.grey[600],
                    ),
                  ),
                  Flexible(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.end,
                      children: [
                        ...tags.map(
                          (tag) => _buildPrimaryTag(
                            context,
                            tag,
                            themeProvider,
                            isDark,
                          ),
                        ),
                        if (additionalTagsCount > 0)
                          _buildMutedTag(
                            context,
                            '+$additionalTagsCount',
                            themeProvider,
                            isDark,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryTag(
    BuildContext context,
    String text,
    ThemeProvider themeProvider,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 60 * themeProvider.textScale),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: themeProvider.fontFamily,
            fontSize: 11 * themeProvider.textScale,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildMutedTag(
    BuildContext context,
    String text,
    ThemeProvider themeProvider,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: themeProvider.fontFamily,
          fontSize: 11 * themeProvider.textScale,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white54 : Colors.grey[700],
        ),
      ),
    );
  }
}

/// Reusable Glassmorphism Card Widget (Same as the one in HomePage)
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
