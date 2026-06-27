import 'package:flutter/material.dart';
import 'package:unified_space/pages/home_page.dart'; // To access GlassyCard

class ConvertPopup extends StatefulWidget {
  const ConvertPopup({super.key});

  @override
  State<ConvertPopup> createState() => _ConvertPopupState();
}

class _ConvertPopupState extends State<ConvertPopup> {
  String _selectedCategory = 'Length';
  String _inputValue = "0";
  String _outputValue = "0";

  late String _fromUnit;
  late String _toUnit;

  // Conversion categories and units
  final Map<String, List<String>> _units = {
    'Length': [
      'Meters',
      'Kilometers',
      'Centimeters',
      'Millimeters',
      'Inches',
      'Feet',
      'Yards',
      'Miles',
    ],
    'Weight': ['Kilograms', 'Grams', 'Milligrams', 'Pounds', 'Ounces'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
  };

  // Base rates for Length (Base: Meters)
  final Map<String, double> _lengthRates = {
    'Meters': 1.0,
    'Kilometers': 1000.0,
    'Centimeters': 0.01,
    'Millimeters': 0.001,
    'Inches': 0.0254,
    'Feet': 0.3048,
    'Yards': 0.9144,
    'Miles': 1609.344,
  };

  // Base rates for Weight (Base: Kilograms)
  final Map<String, double> _weightRates = {
    'Kilograms': 1.0,
    'Grams': 0.001,
    'Milligrams': 0.000001,
    'Pounds': 0.453592,
    'Ounces': 0.0283495,
  };

  @override
  void initState() {
    super.initState();
    _setInitialUnits();
  }

  void _setInitialUnits() {
    _fromUnit = _units[_selectedCategory]![0];
    _toUnit = _units[_selectedCategory]![1];
    _calculate();
  }

  void _changeCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _setInitialUnits();
    });
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      _calculate();
    });
  }

  void _onKeypadPressed(String val) {
    setState(() {
      if (val == 'C') {
        _inputValue = "0";
      } else if (val == '⌫') {
        if (_inputValue.length > 1) {
          _inputValue = _inputValue.substring(0, _inputValue.length - 1);
          if (_inputValue == "-" || _inputValue == "-0") _inputValue = "0";
        } else {
          _inputValue = "0";
        }
      } else if (val == '±') {
        if (_inputValue != "0") {
          _inputValue = _inputValue.startsWith('-')
              ? _inputValue.substring(1)
              : '-$_inputValue';
        }
      } else if (val == '.') {
        if (!_inputValue.contains('.')) _inputValue += '.';
      } else {
        _inputValue = _inputValue == "0" ? val : _inputValue + val;
      }
      _calculate();
    });
  }

  void _calculate() {
    if (_inputValue.isEmpty || _inputValue == '.' || _inputValue == '-') {
      _outputValue = "0";
      return;
    }

    double input = double.tryParse(_inputValue) ?? 0.0;
    double result = 0.0;

    if (_selectedCategory == 'Length') {
      double baseValue = input * _lengthRates[_fromUnit]!;
      result = baseValue / _lengthRates[_toUnit]!;
    } else if (_selectedCategory == 'Weight') {
      double baseValue = input * _weightRates[_fromUnit]!;
      result = baseValue / _weightRates[_toUnit]!;
    } else if (_selectedCategory == 'Temperature') {
      double c = 0.0;
      // Convert to Celsius first
      if (_fromUnit == 'Celsius')
        c = input;
      else if (_fromUnit == 'Fahrenheit')
        c = (input - 32) * 5 / 9;
      else if (_fromUnit == 'Kelvin')
        c = input - 273.15;

      // Convert from Celsius to Target
      if (_toUnit == 'Celsius')
        result = c;
      else if (_toUnit == 'Fahrenheit')
        result = (c * 9 / 5) + 32;
      else if (_toUnit == 'Kelvin')
        result = c + 273.15;
    }

    // Format output to remove trailing zeros
    String formatted = result.toStringAsFixed(5);
    _outputValue = formatted.contains('.')
        ? formatted
              .replaceAll(RegExp(r'0*$'), '')
              .replaceAll(RegExp(r'\.$'), '')
        : formatted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      elevation: 0,
      child: GlassyCard(
        isDark: isDark,
        borderRadius: 32,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Converter",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category Selector
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _units.keys.map((cat) {
                  bool isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: InkWell(
                      onTap: () => _changeCategory(cat),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.teal.withValues(
                                  alpha: isDark ? 0.3 : 0.2,
                                )
                              : (isDark ? Colors.white10 : Colors.black12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? Colors.teal
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? (isDark
                                      ? Colors.tealAccent
                                      : Colors.teal[800])
                                : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // From Input
            _buildUnitRow(
              value: _inputValue,
              unit: _fromUnit,
              isDark: isDark,
              onUnitChanged: (newUnit) {
                if (newUnit != null) {
                  setState(() {
                    _fromUnit = newUnit;
                    _calculate();
                  });
                }
              },
            ),

            // Swap Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: IconButton(
                onPressed: _swapUnits,
                icon: const Icon(Icons.swap_vert_rounded),
                color: Colors.teal,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.teal.withValues(alpha: 0.1),
                ),
              ),
            ),

            // To Output
            _buildUnitRow(
              value: _outputValue,
              unit: _toUnit,
              isDark: isDark,
              isOutput: true,
              onUnitChanged: (newUnit) {
                if (newUnit != null) {
                  setState(() {
                    _toUnit = newUnit;
                    _calculate();
                  });
                }
              },
            ),

            const SizedBox(height: 24),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 16),

            // Number Pad
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: 16,
              itemBuilder: (context, index) {
                final buttons = [
                  '7',
                  '8',
                  '9',
                  'C',
                  '4',
                  '5',
                  '6',
                  '⌫',
                  '1',
                  '2',
                  '3',
                  '±',
                  '',
                  '0',
                  '.',
                  '',
                ];
                String btn = buttons[index];
                if (btn.isEmpty) return const SizedBox.shrink();

                bool isAction = ['C', '⌫', '±'].contains(btn);

                return InkWell(
                  onTap: () => _onKeypadPressed(btn),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isAction
                          ? (isDark ? Colors.white24 : Colors.black26)
                          : (isDark ? Colors.white10 : Colors.black12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      btn,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: isAction
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnitRow({
    required String value,
    required String unit,
    required bool isDark,
    required ValueChanged<String?> onUnitChanged,
    bool isOutput = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOutput
              ? Colors.teal.withValues(alpha: 0.3)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: isOutput ? FontWeight.bold : FontWeight.w300,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: unit,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.teal,
              ),
              dropdownColor: isDark ? const Color(0xFF1E1E24) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              alignment: Alignment.centerRight,
              items: _units[_selectedCategory]!.map((String val) {
                return DropdownMenuItem<String>(
                  value: val,
                  child: Text(
                    val,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onUnitChanged,
            ),
          ),
        ],
      ),
    );
  }
}
