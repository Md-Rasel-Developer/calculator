class Converters {
  static const length = <String, double>{
    'm': 1, 'km': 1000, 'cm': 0.01, 'mm': 0.001,
    'mile': 1609.344, 'ft': 0.3048, 'inch': 0.0254,
  };

  static const weight = <String, double>{
    'kg': 1, 'g': 0.001, 'lb': 0.45359237, 'oz': 0.028349523125, 'ton': 1000,
  };

  static double convertTemp(double v, String from, String to) {
    double c;
    if (from == '°C') c = v;
    else if (from == '°F') c = (v - 32) * 5 / 9;
    else c = v - 273.15; // K -> C

    if (to == '°C') return c;
    if (to == '°F') return c * 9 / 5 + 32;
    return c + 273.15; // C -> K
  }

  static const speed = <String, double>{
    'm/s': 1, 'km/h': 1000/3600, 'mph': 0.44704, 'knots': 0.514444,
  };

  static double linearConvert(double value, Map<String, double> map, String from, String to) {
    final fromFactor = map[from]!;
    final toFactor = map[to]!;
    return value * fromFactor / toFactor;
  }
}
