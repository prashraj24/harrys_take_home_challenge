import 'package:flutter_test/flutter_test.dart';
import 'package:harrys_take_home_challenge/core/constants/app_strings.dart';

void main() {
  test('app strings expose title', () {
    expect(AppStrings.appTitle, isNotEmpty);
  });
}
