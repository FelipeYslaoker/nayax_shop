import 'dart:io';

String fixture(String path) {
  return File('test/fixtures/$path').readAsStringSync();
}
