String normalizeExpression(String input) {
  // Replace × ÷ √ etc. Keep parentheses and functions intact.
  var s = input
      .replaceAll('×', '*')
      .replaceAll('÷', '/')
      .replaceAll('√', 'sqrt')
      .replaceAll('π', '3.141592653589793')
      .replaceAll('e', '2.718281828459045');

  // Convert % that follows a number or closing paren into (/100)
  s = s.replaceAllMapped(RegExp(r'(\d+(\.\d+)?|\))%'), (m) {
    final m0 = m[1]!;
    return '($m0/100)';
  });

  return s;
}
