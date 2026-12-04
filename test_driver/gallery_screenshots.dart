import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

/// Host-side screenshot sink for the iOS showcase integration run.
Future<void> main() async => integrationDriver(
  onScreenshot: (name, image, [args]) async {
    final directory = Directory(
      Platform.environment['GALLERY_SCREENSHOTS'] ??
          'build/showcase-screenshots',
    );
    await directory.create(recursive: true);
    await File('${directory.path}/$name.png').writeAsBytes(image);
    return true;
  },
);
