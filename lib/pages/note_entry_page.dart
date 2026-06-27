import 'dart:ui'; // Required for BackdropFilter and ImageFilter
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:unified_space/provider/theme_provider.dart';
import '/util/database_helper.dart';

// Helper enum to track exactly what the user wants to do from the dialog
enum _ExitAction { save, discard, cancel }

class NoteEntryPage extends StatefulWidget {
  final int? id;
  const NoteEntryPage({super.key, this.id});

  @override
  State<NoteEntryPage> createState() => _NoteEntryPageState();
}

class _NoteEntryPageState extends State<NoteEntryPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  bool _isLoading = false;

  // --- TRACKING CURRENT & ORIGINAL STATE ---
  String _currentMood = "😐";

  String _originalTitle = "";
  String _originalContent = "";
  String _originalTags = "";
  String _originalMood = "😐";

  // --- ANIMATION & TRACKING STATE ---
  bool _isSaving = false;
  bool _showSavedSuccess = false;
  int? _currentEntryId;

  // Helper to check if anything actually changed (including the mood!)
  bool get _hasUnsavedChanges {
    return _titleController.text != _originalTitle ||
        _contentController.text != _originalContent ||
        _tagsController.text != _originalTags ||
        _currentMood != _originalMood;
  }

  @override
  void initState() {
    super.initState();
    _currentEntryId = widget.id;

    if (_currentEntryId != null) {
      _loadEntry();
    }
  }

  Future<void> _loadEntry() async {
    setState(() => _isLoading = true);

    final entry = await DatabaseHelper.instance.readJournalEntry(
      _currentEntryId!,
    );

    if (entry != null) {
      _titleController.text = entry['title'];
      _contentController.text = entry['content'];
      _tagsController.text = entry['tags'] ?? '';
      _currentMood = entry['mood'] ?? '😐';

      // Set the original state baseline
      _originalTitle = _titleController.text;
      _originalContent = _contentController.text;
      _originalTags = _tagsController.text;
      _originalMood = _currentMood;
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagsController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // --- THE WARNING DIALOG (Now with Glass effect) ---
  Future<_ExitAction> _showDiscardWarning(ThemeProvider theme) async {
    final isDark = theme.isDarkMode;
    return await showDialog<_ExitAction>(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.3),
          builder: (context) => BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
            child: AlertDialog(
              backgroundColor: isDark
                  ? const Color(0xFF1E1E1E).withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(
                  color: isDark
                      ? Colors.white12
                      : Colors.black.withValues(alpha: 0.1),
                  width: 1.5,
                ),
              ),
              title: Text(
                "Discard unsaved changes?",
                style: TextStyle(
                  fontFamily: theme.fontFamily,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              content: Text(
                "You have made changes to this entry. If you leave now, your recent edits will be lost.",
                style: TextStyle(
                  fontFamily: theme.fontFamily,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              actions: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green[400],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    // Pass the "save" action back to the handler
                    Navigator.pop(context, _ExitAction.save);
                  },
                  child: Text(
                    "Save",
                    style: TextStyle(
                      fontFamily: theme.fontFamily,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, _ExitAction.cancel),
                  child: Text(
                    "Keep Editing",
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey[700],
                      fontFamily: theme.fontFamily,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, _ExitAction.discard),
                  child: Text(
                    "Discard",
                    style: TextStyle(
                      fontFamily: theme.fontFamily,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ) ??
        _ExitAction.cancel; // Default to cancel if they tap outside the box
  }

  // Unified Back Navigation Handler
  void _handleBackNavigation(ThemeProvider theme) async {
    // Hide keyboard if it's open
    FocusScope.of(context).unfocus();

    if (_hasUnsavedChanges) {
      final action = await _showDiscardWarning(theme);
      if (!mounted) return;

      if (action == _ExitAction.save) {
        await _saveEntry(); // Wait for the database operation to finish
        if (mounted) Navigator.pop(context); // Then pop the page
      } else if (action == _ExitAction.discard) {
        Navigator.pop(context); // Discard changes, pop immediately
      }
      // If it's cancel, do nothing (stays on page)
    } else {
      Navigator.pop(context); // No changes, exit immediately
    }
  }

  Future<void> _saveEntry() async {
    if ((_titleController.text.isEmpty && _contentController.text.isEmpty) ||
        _isSaving) {
      return;
    }

    setState(() {
      _isSaving = true;
      _showSavedSuccess = false;
    });

    await Future.delayed(const Duration(milliseconds: 600));

    final String now = DateFormat.yMMMMd().add_jm().format(DateTime.now());

    final Map<String, dynamic> entryData = {
      'title': _titleController.text.isNotEmpty
          ? _titleController.text
          : 'Untitled',
      'content': _contentController.text,
      'mood': _currentMood, // Save the updated mood
      'tags': _tagsController.text,
      'updated_at': now,
    };

    if (_currentEntryId == null) {
      entryData['created_at'] = now;
      _currentEntryId = await DatabaseHelper.instance.insertJournalEntry(
        entryData,
      );
    } else {
      entryData['id'] = _currentEntryId;
      await DatabaseHelper.instance.updateJournalEntry(entryData);
    }

    if (mounted) {
      setState(() {
        _isSaving = false;
        _showSavedSuccess = true;

        // UPDATE THE BASELINE AFTER SAVING
        _originalTitle = _titleController.text;
        _originalContent = _contentController.text;
        _originalTags = _tagsController.text;
        _originalMood = _currentMood;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => _showSavedSuccess = false);
        }
      });
    }
  }

  // --- MOOD PICKER MODAL (Glassy upgrade) ---
  void _showMoodPicker(ThemeProvider theme) {
    // Hide keyboard before showing bottom sheet
    FocusScope.of(context).unfocus();
    final isDark = theme.isDarkMode;

    final List<String> moods = [
      '😀',
      '🙂',
      '😐',
      '😔',
      '😢',
      '😡',
      '😰',
      '😴',
      '✨',
      '❤️',
      '💡',
      '🚀',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Transparent for Glassy effect
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
            child: Container(
              color: isDark
                  ? const Color(0xFF1E1E1E).withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.85),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "How are you feeling?",
                        style: TextStyle(
                          fontFamily: theme.fontFamily,
                          fontSize: 20 * theme.textScale,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Colors.black87,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: moods.map((mood) {
                          final isSelected = mood == _currentMood;
                          return InkWell(
                            onTap: () {
                              setState(() => _currentMood = mood);
                              Navigator.pop(context);
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? (isDark ? Colors.white24 : Colors.black12)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(
                                        color: isDark
                                            ? Colors.white30
                                            : Colors.black26,
                                      )
                                    : null,
                              ),
                              child: Text(
                                mood,
                                style: const TextStyle(fontSize: 32),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDarkMode;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final action = await _showDiscardWarning(theme);
        if (!context.mounted) return;

        if (action == _ExitAction.save) {
          await _saveEntry(); // Wait for the DB
          if (context.mounted) {
            Navigator.pop(context, result); // Pop the page after saving
          }
        } else if (action == _ExitAction.discard) {
          Navigator.pop(context, result); // Discard changes, pop immediately
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true, // Crucial for glassy background
        backgroundColor: isDark
            ? const Color(0xFF0D0D12)
            : const Color(0xFFF3F4F8),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            onPressed: () => _handleBackNavigation(theme),
          ),
          actions: [
            // Dynamic Save Status
            if (_isSaving)
              const Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_showSavedSuccess)
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "Saved",
                      style: TextStyle(
                        fontFamily: theme.fontFamily,
                        fontSize: 12 * theme.textScale,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            // Clean Text Save Button
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextButton(
                onPressed: _isSaving ? null : _saveEntry,
                style: TextButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : Colors.black87,
                ),
                child: Text(
                  "Save",
                  style: TextStyle(
                    fontFamily: theme.fontFamily,
                    fontSize: 16 * theme.textScale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),

        body: Stack(
          children: [
            // --- BACKGROUND GLOW MESH ---
            // Top right glowing orb
            Positioned(
              top: -100,
              right: -50,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      (isDark ? Colors.deepPurpleAccent : Colors.indigoAccent)
                          .withValues(alpha: 0.25),
                ),
              ),
            ),
            // Bottom left glowing orb
            Positioned(
              bottom: 100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark ? Colors.orangeAccent : Colors.pinkAccent)
                      .withValues(alpha: 0.15),
                ),
              ),
            ),

            // Full Screen Blur covering the orbs
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 60.0, sigmaY: 60.0),
                child: Container(color: Colors.transparent),
              ),
            ),

            // --- MAIN EDITOR CONTENT ---
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- TITLE & MOOD INPUT ---
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _titleController,
                            style: TextStyle(
                              fontFamily: theme.fontFamily,
                              fontSize: 32 * theme.textScale,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Colors.black87,
                              letterSpacing: -0.5,
                            ),
                            decoration: InputDecoration(
                              hintText: "Title",
                              hintStyle: TextStyle(
                                color: isDark ? Colors.white30 : Colors.black26,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.only(
                                top: 8,
                                bottom: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Glassy Mood Picker Tail Button
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: InkWell(
                            onTap: () => _showMoodPicker(theme),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.white.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isDark ? Colors.white12 : Colors.white,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.05),
                                    blurRadius: 10,
                                    spreadRadius: -2,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _currentMood,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.expand_more_rounded,
                                    size: 18,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black54,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // --- METADATA ROW (Glassy Pill) ---
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.03)
                            : Colors.black.withValues(alpha: 0.02),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? Colors.white10
                              : Colors.black.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Date
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat.yMMMMd().format(DateTime.now()),
                            style: TextStyle(
                              fontFamily: theme.fontFamily,
                              fontSize: 13 * theme.textScale,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white54 : Colors.black54,
                            ),
                          ),

                          const SizedBox(width: 24),

                          // Tags
                          Icon(
                            Icons.local_offer_outlined,
                            size: 16,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _tagsController,
                              style: TextStyle(
                                fontFamily: theme.fontFamily,
                                fontSize: 13 * theme.textScale,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                              decoration: InputDecoration(
                                hintText: "Add tags...",
                                hintStyle: TextStyle(
                                  color: isDark
                                      ? Colors.white24
                                      : Colors.black26,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- BODY TEXTAREA ---
                    Expanded(
                      child: TextField(
                        controller: _contentController,
                        maxLines: null,
                        expands: true,
                        keyboardType: TextInputType.multiline,
                        style: TextStyle(
                          fontSize: 17 * theme.textScale,
                          fontFamily: theme.fontFamily,
                          height: 1.6,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.9)
                              : Colors.grey[800],
                        ),
                        decoration: InputDecoration(
                          hintText: "Start writing...",
                          hintStyle: TextStyle(
                            color: isDark ? Colors.white30 : Colors.grey[400],
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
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
}
