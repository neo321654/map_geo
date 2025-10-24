import 'lib/services/coordinate_parser.dart';

void main() {
  print('Testing Coordinate Parser...\n');
  
  // Test decimal degrees
  testDecimalDegrees();
  
  // Test DMS format
  testDMS();
  
  // Test DDM format
  testDDM();
  
  // Test coordinate validation
  testValidation();
  
  print('\nAll tests completed!');
}

void testDecimalDegrees() {
  print('=== Testing Decimal Degrees ===');
  
  final testCases = [
    '55.7558, 37.6173',
    '55.7558° N, 37.6173° E',
    '-34.6037, -58.3816',
    '40.7128, -74.0060',
  ];
  
  for (final testCase in testCases) {
    final result = CoordinateParser.parseCoordinates(testCase);
    print('Input: "$testCase"');
    if (result != null) {
      print('Result: ${result.latitude}, ${result.longitude}');
      print('Format: ${CoordinateParser.detectFormat(testCase)}');
    } else {
      print('Result: null (failed to parse)');
    }
    print('');
  }
}

void testDMS() {
  print('=== Testing DMS Format ===');
  
  final testCases = [
    '55°45\'21"N, 37°37\'02"E',
    '34°36\'13"S, 58°22\'54"W',
    '40°42\'46"N, 74°00\'22"W',
  ];
  
  for (final testCase in testCases) {
    final result = CoordinateParser.parseCoordinates(testCase);
    print('Input: "$testCase"');
    if (result != null) {
      print('Result: ${result.latitude}, ${result.longitude}');
      print('Format: ${CoordinateParser.detectFormat(testCase)}');
    } else {
      print('Result: null (failed to parse)');
    }
    print('');
  }
}

void testDDM() {
  print('=== Testing DDM Format ===');
  
  final testCases = [
    '55°45.35\'N, 37°37.04\'E',
    '34°36.22\'S, 58°22.90\'W',
    '40°42.77\'N, 74°00.37\'W',
  ];
  
  for (final testCase in testCases) {
    final result = CoordinateParser.parseCoordinates(testCase);
    print('Input: "$testCase"');
    if (result != null) {
      print('Result: ${result.latitude}, ${result.longitude}');
      print('Format: ${CoordinateParser.detectFormat(testCase)}');
    } else {
      print('Result: null (failed to parse)');
    }
    print('');
  }
}

void testValidation() {
  print('=== Testing Coordinate Validation ===');
  
  final testCases = [
    '55.7558, 37.6173',  // Valid
    '91.0, 0.0',         // Invalid latitude
    '0.0, 181.0',        // Invalid longitude
    'invalid input',     // Invalid format
    '',                  // Empty string
  ];
  
  for (final testCase in testCases) {
    final result = CoordinateValidator.validateCoordinates(testCase);
    print('Input: "$testCase"');
    print('Valid: ${result.isValid}');
    if (result.isValid) {
      print('Coordinates: ${result.coordinates}');
      print('Format: ${result.detectedFormat}');
    } else {
      print('Error: ${result.errorMessage}');
    }
    print('');
  }
}