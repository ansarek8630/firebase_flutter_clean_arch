import 'package:flutter_test/flutter_test.dart';

import 'package:firebase_flutter_clean_arch/features/profile/data/models/profile_model.dart';

void main() {
  test('reads saved mobile number from profile data', () {
    final profile = ProfileModel.fromMap('user-1', {
      'name': 'Staff Member',
      'email': 'staff@example.com',
      'mobileNumber': '+971 50 123 4567',
    });

    expect(profile.mobileNumber, '+971 50 123 4567');
  });

  test('supports existing profiles without a mobile number', () {
    final profile = ProfileModel.fromMap('user-1', {
      'name': 'Staff Member',
      'email': 'staff@example.com',
    });

    expect(profile.mobileNumber, isEmpty);
  });

  test('reads the mobile field used by account registration', () {
    final profile = ProfileModel.fromMap('user-1', {
      'name': 'Staff Member',
      'email': 'staff@example.com',
      'mobile': '+971 50 123 4567',
    });

    expect(profile.mobileNumber, '+971 50 123 4567');
  });
}
