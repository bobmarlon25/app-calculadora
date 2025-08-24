import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _previousNumber = '';
  String _operation = '';
  bool _waitingForOperand = false;
  bool _shouldResetDisplay = false;

  void _inputNumber(String number) {
    setState(() {
      if (_waitingForOperand || _shouldResetDisplay) {
        _display = number;
        _waitingForOperand = false;
        _shouldResetDisplay = false;
      } else {
        _display = _display == '0' ? number : _display + number;
      }
    });
  }

  void _inputDecimal() {
    setState(() {
      if (_waitingForOperand || _shouldResetDisplay) {
        _display = '0.';
        _waitingForOperand = false;
        _shouldResetDisplay = false;
      } else if (_display.indexOf('.') == -1) {
        _display = _display + '.';
      }
    });
  }

  void _clear() {
    setState(() {
      _display = '0';
      _previousNumber = '';
      _operation = '';
      _waitingForOperand = false;
      _shouldResetDisplay = false;
    });
  }

  void _clearEntry() {
    setState(() {
      _display = '0';
    });
  }

  void _backspace() {
    setState(() {
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
    });
  }

  void _performOperation(String nextOperation) {
    double inputValue = double.parse(_display);

    if (_previousNumber.isEmpty) {
      _previousNumber = inputValue.toString();
    } else if (_operation.isNotEmpty) {
      double previousValue = double.parse(_previousNumber);
      double result = _calculate(previousValue, inputValue, _operation);

      setState(() {
        _display = _formatResult(result);
        _previousNumber = result.toString();
      });
    }

    setState(() {
      _waitingForOperand = true;
      _operation = nextOperation;
    });
  }

  double _calculate(
    double firstOperand,
    double secondOperand,
    String operation,
  ) {
    switch (operation) {
      case '+':
        return firstOperand + secondOperand;
      case '-':
        return firstOperand - secondOperand;
      case '×':
        return firstOperand * secondOperand;
      case '÷':
        return secondOperand != 0 ? firstOperand / secondOperand : 0;
      case '%':
        return firstOperand % secondOperand;
      default:
        return secondOperand;
    }
  }

  String _formatResult(double result) {
    if (result == result.toInt()) {
      return result.toInt().toString();
    } else {
      return result.toString();
    }
  }

  void _equals() {
    if (_operation.isNotEmpty && _previousNumber.isNotEmpty) {
      double inputValue = double.parse(_display);
      double previousValue = double.parse(_previousNumber);
      double result = _calculate(previousValue, inputValue, _operation);

      setState(() {
        _display = _formatResult(result);
        _previousNumber = '';
        _operation = '';
        _waitingForOperand = false;
        _shouldResetDisplay = true;
      });
    }
  }

  void _toggleSign() {
    setState(() {
      if (_display != '0') {
        if (_display.startsWith('-')) {
          _display = _display.substring(1);
        } else {
          _display = '-' + _display;
        }
      }
    });
  }

  Widget _buildButton({
    required String text,
    required VoidCallback onPressed,
    Color? backgroundColor,
    Color? textColor,
    double? fontSize,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? Colors.grey[300],
            foregroundColor: textColor ?? Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(20),
            elevation: 2,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize ?? 24,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Calculadora', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Display
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_operation.isNotEmpty && _previousNumber.isNotEmpty)
                    Text(
                      '$_previousNumber $_operation',
                      style: TextStyle(color: Colors.grey[400], fontSize: 20),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    _display,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),

          // Buttons
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  // First row: C, CE, ⌫, ÷
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton(
                          text: 'C',
                          onPressed: _clear,
                          backgroundColor: Colors.red[400],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: 'CE',
                          onPressed: _clearEntry,
                          backgroundColor: Colors.red[300],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '⌫',
                          onPressed: _backspace,
                          backgroundColor: Colors.orange[300],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '÷',
                          onPressed: () => _performOperation('÷'),
                          backgroundColor: Colors.orange,
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),

                  // Second row: 7, 8, 9, ×
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton(
                          text: '7',
                          onPressed: () => _inputNumber('7'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '8',
                          onPressed: () => _inputNumber('8'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '9',
                          onPressed: () => _inputNumber('9'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '×',
                          onPressed: () => _performOperation('×'),
                          backgroundColor: Colors.orange,
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),

                  // Third row: 4, 5, 6, -
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton(
                          text: '4',
                          onPressed: () => _inputNumber('4'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '5',
                          onPressed: () => _inputNumber('5'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '6',
                          onPressed: () => _inputNumber('6'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '-',
                          onPressed: () => _performOperation('-'),
                          backgroundColor: Colors.orange,
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),

                  // Fourth row: 1, 2, 3, +
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton(
                          text: '1',
                          onPressed: () => _inputNumber('1'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '2',
                          onPressed: () => _inputNumber('2'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '3',
                          onPressed: () => _inputNumber('3'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '+',
                          onPressed: () => _performOperation('+'),
                          backgroundColor: Colors.orange,
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ),

                  // Fifth row: +/-, 0, ., =
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton(
                          text: '+/-',
                          onPressed: _toggleSign,
                          backgroundColor: Colors.grey[600],
                          textColor: Colors.white,
                          fontSize: 18,
                        ),
                        _buildButton(
                          text: '0',
                          onPressed: () => _inputNumber('0'),
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '.',
                          onPressed: _inputDecimal,
                          backgroundColor: Colors.grey[700],
                          textColor: Colors.white,
                        ),
                        _buildButton(
                          text: '=',
                          onPressed: _equals,
                          backgroundColor: Colors.orange,
                          textColor: Colors.white,
                        ),
                      ],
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
