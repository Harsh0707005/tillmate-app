import 'dart:math' as math;

/// A utility class for evaluating mathematical formulas with variable substitution
/// Supports:
/// - Basic arithmetic: +, -, *, /, (), %
/// - Comparison: ==, !=, >, <, >=, <=
/// - Logical: &&, ||
/// - Ternary: condition ? true_expr : false_expr
/// - Field references: {field_name}
/// - Aggregate functions: SUM({field}), AVG({field}), MIN({field}), MAX({field}), COUNT({field})
class FormulaEvaluator {
  /// Evaluate a formula with a single row of data
  static double evaluateFormula(String formula, Map<String, dynamic> data) {
    if (formula.isEmpty) return 0.0;

    try {
      String expression = formula;

      // First, find all field references {field_name} with braces and replace with values
      final fieldPattern = RegExp(r'\{([^}]+)\}');
      var matches = fieldPattern.allMatches(expression);

      // Sort matches by length descending to avoid partial replacements
      final sortedMatches = matches.toList()
        ..sort((a, b) => b.group(1)!.length.compareTo(a.group(1)!.length));

      for (final match in sortedMatches) {
        final fieldName = match.group(1);
        if (fieldName != null && data.containsKey(fieldName)) {
          final value = _convertToDouble(data[fieldName]);
          expression = expression.replaceAll('{$fieldName}', value.toString());
        } else {
          expression = expression.replaceAll('{$fieldName}', '0');
        }
      }

      // Second, find all word-based field references (without braces) and replace
      final List<String> sortedKeys = data.keys.toList()
        ..sort((a, b) => b.length.compareTo(a.length));

      for (final fieldName in sortedKeys) {
        final wordPattern = RegExp('\\b$fieldName\\b');
        if (wordPattern.hasMatch(expression)) {
          final value = _convertToDouble(data[fieldName]);
          expression = expression.replaceAll(wordPattern, value.toString());
        }
      }

      // Pre-process: handle boolean literals
      expression = expression.replaceAll('true', '1').replaceAll('false', '0');

      return _evaluate(expression);
    } catch (e) {
      return 0.0;
    }
  }

  /// Evaluate a formula with aggregate functions
  static double evaluateAggregateFormula(
      String formula, List<Map<String, dynamic>> rows) {
    if (formula.isEmpty || rows.isEmpty) return 0.0;

    try {
      String expression = formula;

      // Handle aggregate functions
      final aggregatePattern = RegExp(r'(SUM|AVG|MIN|MAX|COUNT)\(([^)]+)\)',
          caseSensitive: false);
      var matches = aggregatePattern.allMatches(expression);

      for (final match in matches) {
        final function = match.group(1)!.toUpperCase();
        var fieldName = match.group(2)!.trim();
        
        // Remove braces if present: {field} -> field
        if (fieldName.startsWith('{') && fieldName.endsWith('}')) {
          fieldName = fieldName.substring(1, fieldName.length - 1);
        }

        double result = 0.0;
        if (function == 'COUNT' && fieldName == '*') {
          result = rows.length.toDouble();
        } else {
          final values =
              rows.map((row) => _convertToDouble(row[fieldName])).toList();

          switch (function) {
            case 'SUM':
              result = values.fold(0.0, (sum, val) => sum + val);
              break;
            case 'AVG':
              result = values.isEmpty
                  ? 0.0
                  : values.fold(0.0, (sum, val) => sum + val) / values.length;
              break;
            case 'MIN':
              result = values.isEmpty ? 0.0 : values.reduce(math.min);
              break;
            case 'MAX':
              result = values.isEmpty ? 0.0 : values.reduce(math.max);
              break;
            case 'COUNT':
              result = values.length.toDouble();
              break;
          }
        }
        expression = expression.replaceAll(match.group(0)!, result.toString());
      }

      return _evaluate(expression);
    } catch (e) {
      return 0.0;
    }
  }

  static double _convertToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is bool) return value ? 1.0 : 0.0;
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? 0.0;
    }
    return 0.0;
  }

  static double _evaluate(String expression) {
    expression = expression.replaceAll(' ', '');
    if (expression.isEmpty) return 0.0;
    return _parseTernary(expression);
  }

  static double _parseTernary(String expr) {
    int level = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0 && expr[i] == '?') {
        // Find corresponding colon
        int colonLevel = 0;
        int colonIndex = -1;
        for (int j = i + 1; j < expr.length; j++) {
          if (expr[j] == '(') colonLevel++;
          if (expr[j] == ')') colonLevel--;
          if (colonLevel == 0 && expr[j] == ':') {
            colonIndex = j;
            break;
          }
        }
        if (colonIndex != -1) {
          final condition = _parseLogical(expr.substring(0, i));
          return condition > 0
              ? _parseTernary(expr.substring(i + 1, colonIndex))
              : _parseTernary(expr.substring(colonIndex + 1));
        }
      }
    }
    return _parseLogical(expr);
  }

  static double _parseLogical(String expr) {
    int level = 0;
    // ||
    for (int i = expr.length - 2; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0 && expr[i] == '|' && expr[i + 1] == '|') {
        return (_parseLogical(expr.substring(0, i)) > 0 ||
                _parseLogical(expr.substring(i + 2)) > 0)
            ? 1.0
            : 0.0;
      }
    }
    // &&
    level = 0;
    for (int i = expr.length - 2; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0 && expr[i] == '&' && expr[i + 1] == '&') {
        return (_parseLogical(expr.substring(0, i)) > 0 &&
                _parseLogical(expr.substring(i + 2)) > 0)
            ? 1.0
            : 0.0;
      }
    }
    return _parseComparison(expr);
  }

  static double _parseComparison(String expr) {
    int level = 0;
    const ops = ['==', '!=', '>=', '<=', '>', '<'];
    for (final op in ops) {
      for (int i = expr.length - op.length; i >= 0; i--) {
        if (expr[i] == ')') level++;
        if (expr[i] == '(') level--;
        if (level == 0 && expr.substring(i, i + op.length) == op) {
          final left = _parseComparison(expr.substring(0, i));
          final right = _parseComparison(expr.substring(i + op.length));
          switch (op) {
            case '==': return left == right ? 1.0 : 0.0;
            case '!=': return left != right ? 1.0 : 0.0;
            case '>=': return left >= right ? 1.0 : 0.0;
            case '<=': return left <= right ? 1.0 : 0.0;
            case '>': return left > right ? 1.0 : 0.0;
            case '<': return left < right ? 1.0 : 0.0;
          }
        }
      }
    }
    return _parseAdditive(expr);
  }

  static double _parseAdditive(String expr) {
    int level = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0 && (expr[i] == '+' || expr[i] == '-')) {
        if (i > 0 && !'+-*/%&|><='.contains(expr[i - 1])) {
          final left = _parseAdditive(expr.substring(0, i));
          final right = _parseMultiplicative(expr.substring(i + 1));
          return expr[i] == '+' ? left + right : left - right;
        }
      }
    }
    return _parseMultiplicative(expr);
  }

  static double _parseMultiplicative(String expr) {
    int level = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') level++;
      if (expr[i] == '(') level--;
      if (level == 0 && (expr[i] == '*' || expr[i] == '/' || expr[i] == '%')) {
        final left = _parseMultiplicative(expr.substring(0, i));
        final right = _parseUnary(expr.substring(i + 1));
        if (expr[i] == '*') return left * right;
        if (expr[i] == '/') return left / right;
        return left % right;
      }
    }
    return _parseUnary(expr);
  }

  static double _parseUnary(String expr) {
    if (expr.startsWith('-')) {
      return -_parseUnary(expr.substring(1));
    }
    if (expr.startsWith('!')) {
      return _parseUnary(expr.substring(1)) > 0 ? 0.0 : 1.0;
    }
    if (expr.startsWith('(') && expr.endsWith(')')) {
      return _parseTernary(expr.substring(1, expr.length - 1));
    }
    return double.tryParse(expr) ?? 0.0;
  }

  static List<String> getFieldReferences(String formula) {
    final fieldPattern = RegExp(r'\{([^}]+)\}');
    final matches = fieldPattern.allMatches(formula);
    return matches.map((m) => m.group(1)!).toList();
  }

  static bool hasAggregateFunction(String formula) {
    final aggregatePattern =
        RegExp(r'(SUM|AVG|MIN|MAX|COUNT)\(', caseSensitive: false);
    return aggregatePattern.hasMatch(formula);
  }
}
