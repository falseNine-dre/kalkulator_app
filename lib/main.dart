import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: CalculatorPage(
        isDarkMode: isDarkMode,
        onThemeChanged: () {
          setState(() {
            isDarkMode = !isDarkMode;
          });
        },
      ),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  const CalculatorPage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String input = '';
  String result = '0';
  String lastHistory = '';

  void buttonPressed(String value) {
    setState(() {
      if (value == 'C') {
        input = '';
        result = '0';
      } else if (value == '⌫') {
        if (input.isNotEmpty) {
          input = input.substring(0, input.length - 1);
        }
      } else if (value == '=') {
        calculateResult();
      } else {
        input += value;
      }
    });
  }

  void calculateResult() {
    try {
      String expression = input
          .replaceAll('×', '*')
          .replaceAll('÷', '/');

      double calcResult = evaluateExpression(expression);

      if (calcResult.isInfinite || calcResult.isNaN) {
        result = 'Error';
      } else {
        result = calcResult.toString();
        lastHistory = '$input = $result';
      }
    } catch (e) {
      result = 'Error';
    }
  }

  double evaluateExpression(String expression) {
    List<String> tokens = [];
    String number = '';

    for (int i = 0; i < expression.length; i++) {
      String char = expression[i];

      if ('0123456789.'.contains(char)) {
        number += char;
      } else {
        if (number.isNotEmpty) {
          tokens.add(number);
          number = '';
        }

        tokens.add(char);
      }
    }

    if (number.isNotEmpty) {
      tokens.add(number);
    }

    double result = double.parse(tokens[0]);

    for (int i = 1; i < tokens.length; i += 2) {
      String op = tokens[i];
      double nextNum = double.parse(tokens[i + 1]);

      switch (op) {
        case '+':
          result += nextNum;
          break;

        case '-':
          result -= nextNum;
          break;

        case '*':
          result *= nextNum;
          break;

        case '/':
          if (nextNum == 0) {
            throw Exception('Division by zero');
          }

          result /= nextNum;
          break;
      }
    }

    return result;
  }

  Widget buildButton(
    String text, {
    Color? color,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => buttonPressed(text),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildButtonRow(List<Widget> buttons) {
    return Row(children: buttons);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator Flutter'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: widget.onThemeChanged,
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                // ================= HISTORY =================

                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    lastHistory,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ================= DISPLAY =================

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: widget.isDarkMode
                        ? Colors.grey[900]
                        : Colors.grey[200],

                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,

                        child: Text(
                          input,
                          style: const TextStyle(
                            fontSize: 28,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,

                        child: Text(
                          result,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // ================= BUTTONS =================

                buildButtonRow([
                  buildButton('1'),
                  buildButton('2'),
                  buildButton('3'),
                  buildButton(
                    '÷',
                    color: Colors.orange,
                  ),
                ]),

                buildButtonRow([
                  buildButton('4'),
                  buildButton('5'),
                  buildButton('6'),
                  buildButton(
                    '×',
                    color: Colors.orange,
                  ),
                ]),

                buildButtonRow([
                  buildButton('7'),
                  buildButton('8'),
                  buildButton('9'),
                  buildButton(
                    '-',
                    color: Colors.orange,
                  ),
                ]),

                buildButtonRow([
                  buildButton('0'),
                  buildButton('.'),
                  buildButton(
                    '+',
                    color: Colors.orange,
                  ),
                  buildButton(
                    '=',
                    color: Colors.green,
                  ),
                ]),

                buildButtonRow([
                  buildButton(
                    'C',
                    color: Colors.red,
                  ),
                  buildButton(
                    '⌫',
                    color: Colors.blueGrey,
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}