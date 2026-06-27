import 'package:flutter/material.dart';
import 'package:unified_space/pages/home_page.dart'; // To access your GlassyCard

class CalculatorPopup extends StatefulWidget {
  const CalculatorPopup({super.key});

  @override
  State<CalculatorPopup> createState() => _CalculatorPopupState();
}

class _CalculatorPopupState extends State<CalculatorPopup> {
  String _output = "0";
  String _mathHistory = "";
  double _num1 = 0;
  String _operand = "";
  bool _isNewNum = true;

  void _buttonPressed(String val) {
    setState(() {
      if (val == "C") {
        _output = "0";
        _mathHistory = "";
        _num1 = 0;
        _operand = "";
        _isNewNum = true;
      } else if (val == "⌫") {
        if (!_isNewNum && _output.length > 1) {
          _output = _output.substring(0, _output.length - 1);
        } else {
          _output = "0";
          _isNewNum = true;
        }
      } else if (val == "±") {
        if (_output != "0" && _output != "0.0") {
          _output = _output.startsWith("-")
              ? _output.substring(1)
              : "-$_output";
        }
      } else if (val == "%") {
        _output = (double.parse(_output) / 100).toString();
        _formatOutput();
        _isNewNum = true;
      } else if (val == "+" || val == "-" || val == "×" || val == "÷") {
        _num1 = double.parse(_output);
        _operand = val;
        _mathHistory = "$_output $val";
        _isNewNum = true;
      } else if (val == "=") {
        if (_operand.isEmpty) return;
        double num2 = double.parse(_output);
        _mathHistory += " $_output =";

        if (_operand == "+") _output = (_num1 + num2).toString();
        if (_operand == "-") _output = (_num1 - num2).toString();
        if (_operand == "×") _output = (_num1 * num2).toString();
        if (_operand == "÷") _output = (_num1 / num2).toString();

        _formatOutput();
        _operand = "";
        _isNewNum = true;
      } else if (val == ".") {
        if (!_output.contains(".")) {
          _output += ".";
          _isNewNum = false;
        }
      } else {
        // Numbers
        if (_isNewNum) {
          _output = val;
          _isNewNum = false;
        } else {
          _output = _output == "0" ? val : _output + val;
        }
      }
    });
  }

  void _formatOutput() {
    if (_output.endsWith(".0")) {
      _output = _output.substring(0, _output.length - 2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    // Button Layout
    final List<String> buttons = [
      'C',
      '⌫',
      '%',
      '÷',
      '7',
      '8',
      '9',
      '×',
      '4',
      '5',
      '6',
      '-',
      '1',
      '2',
      '3',
      '+',
      '±',
      '0',
      '.',
      '=',
    ];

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
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Top Row (Close button)
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),

            // Displays
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _mathHistory,
                    style: TextStyle(
                      fontSize: 18,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true, // keeps the latest numbers visible
                    child: Text(
                      _output,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w300,
                        letterSpacing: -2,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white24, height: 24),

            // Grid of Buttons
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: buttons.length,
              itemBuilder: (context, index) {
                String btnText = buttons[index];

                // Color Logic
                bool isOperator = ['÷', '×', '-', '+', '='].contains(btnText);
                bool isAction = ['C', '⌫', '%', '±'].contains(btnText);

                Color btnColor = isDark ? Colors.white10 : Colors.black12;
                Color textColor = isDark ? Colors.white : Colors.black87;

                if (isOperator) {
                  btnColor = Colors.blueAccent;
                  textColor = Colors.white;
                } else if (isAction) {
                  btnColor = isDark ? Colors.white24 : Colors.black26;
                }

                return InkWell(
                  onTap: () => _buttonPressed(btnText),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: btnColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      btnText,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: isOperator
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: textColor,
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
}
