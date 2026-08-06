import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nexora_shop/firebase_options.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('FirebaseOptions platform selection test', () {
    expect(DefaultFirebaseOptions.currentPlatform, isNotNull);
  });
}
