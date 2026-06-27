import 'package:flutter/material.dart';
import 'package:unified_space/models/profile_model.dart';
import 'package:unified_space/pages/home_page.dart';
import 'package:unified_space/services/storage_service.dart';

class CreateProfilePage extends StatefulWidget {
  final String? selectedRole; // Receive the role from the previous screen

  const CreateProfilePage({super.key, this.selectedRole});

  @override
  State<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends State<CreateProfilePage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();

  DateTime? _selectedDate;
  int? _age;
  IconData? _selectedAvatar;

  final List<IconData> _availableAvatars = [
    Icons.face,
    Icons.face_3,
    Icons.face_6,
    Icons.pets,
    Icons.rocket_launch,
    Icons.emoji_emotions,
  ];

  @override
  void dispose() {
    _usernameController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  void _calculateAge(DateTime birthDate) {
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    setState(() {
      _age = age;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(
        const Duration(days: 365 * 19),
      ), // Default to roughly 19 years ago
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary == Colors.blue
                  ? const Color(0xFF1E1B4B)
                  : Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _calculateAge(picked);
    }
  }

  String _formatDate(DateTime date) {
    return "${date.month.toString().padLeft(2, '0')} / ${date.day.toString().padLeft(2, '0')} / ${date.year}";
  }

  bool get _isFormValid {
    return _usernameController.text.trim().isNotEmpty &&
        _selectedDate != null &&
        _selectedAvatar != null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary == Colors.blue
        ? const Color(0xFF1E1B4B)
        : colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryColor.withAlpha(200)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Back',
          style: TextStyle(color: primaryColor.withAlpha(200), fontSize: 16),
        ),
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Create Your Profile',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 32),

                    _buildLabel('Username'),
                    TextField(
                      controller: _usernameController,
                      onChanged: (_) => setState(() {}),
                      decoration: _inputDecoration('Enter your username'),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Birthdate'),
                              GestureDetector(
                                onTap: () => _selectDate(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _selectedDate == null
                                            ? 'MM / DD / YYYY'
                                            : _formatDate(_selectedDate!),
                                        style: TextStyle(
                                          color: _selectedDate == null
                                              ? Colors.grey[500]
                                              : Colors.black87,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Icon(
                                        Icons.calendar_today,
                                        size: 20,
                                        color: Colors.grey[400],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Age'),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Text(
                                  _age != null ? '$_age' : '--',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _age != null
                                        ? Colors.black87
                                        : Colors.grey[500],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    _buildLabel('School / Workplace (Optional)'),
                    TextField(
                      controller: _schoolController,
                      decoration: _inputDecoration('Where do you study/work?'),
                    ),
                    const SizedBox(height: 24),

                    _buildLabel('Profile Avatar'),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: _availableAvatars.map((icon) {
                          final isSelected = _selectedAvatar == icon;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedAvatar = icon),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor.withValues(alpha: 0.1)
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? primaryColor
                                      : Colors.grey[300]!,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Icon(
                                icon,
                                size: 32,
                                color: isSelected
                                    ? primaryColor
                                    : Colors.grey[400],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isFormValid
                      ? () async {
                          // TODO: In your actual app, save the profile here.
                          // Example:
                          final profile = ProfileModel(
                            username: _usernameController.text,
                            birthdate: _formatDate(_selectedDate!),
                            age: _age!,
                            role: widget.selectedRole ?? 'General User',
                            organization: _schoolController.text,
                            theme: 'system',
                            favoriteTools: ['Calculator', 'Journal'],
                          );
                          final storage = StorageService();
                          await storage.saveProfile(profile);

                          print(
                            'Profile Created: ${_usernameController.text}, Age: $_age',
                          );

                          // Navigate to the main app dashboard (UniSpace)
                          // We use pushAndRemoveUntil to clear the onboarding/setup history
                          if (context.mounted) {
                            final ProfileModel? profile = await storage
                                .loadProfile();
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) =>
                                    HomePage(profile: profile),
                              ),
                              (Route<dynamic> route) => false,
                            );
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    elevation: _isFormValid ? 4 : 0,
                  ),
                  child: const Text(
                    "Finish Setup",
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
    );
  }
}
