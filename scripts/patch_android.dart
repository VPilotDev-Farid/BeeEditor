import 'dart:io';

void main() {
  final gradleFile = File('android/app/build.gradle');
  final gradleKtsFile = File('android/app/build.gradle.kts');

  if (gradleFile.existsSync()) {
    var content = gradleFile.readAsStringSync();
    if (!content.contains('arm64-v8a')) {
      content = content.replaceFirstMapped(
        RegExp(r'''versionName\s+["'][^"']*["']'''),
        (m) => '${m.group(0)}\n        ndk { abiFilters "arm64-v8a" }',
      );
      gradleFile.writeAsStringSync(content);
    }
  } else if (gradleKtsFile.existsSync()) {
    var content = gradleKtsFile.readAsStringSync();
    if (!content.contains('arm64-v8a')) {
      content = content.replaceFirstMapped(
        RegExp(r'versionName\s*=\s*"[^"]*"'),
        (m) => '${m.group(0)}\n        ndk { abiFilters += listOf("arm64-v8a") }',
      );
      gradleKtsFile.writeAsStringSync(content);
    }
  }

  final manifestFile = File('android/app/src/main/AndroidManifest.xml');
  if (manifestFile.existsSync()) {
    var xml = manifestFile.readAsStringSync();
    if (!xml.contains('screenOrientation')) {
      xml = xml.replaceFirst(
        '<activity',
        '<activity android:screenOrientation="sensorLandscape"',
      );
    }
    if (!xml.contains('RECORD_AUDIO')) {
      xml = xml.replaceFirst(
        '</manifest>',
        '    <uses-permission android:name="android.permission.RECORD_AUDIO" />\n'
        '    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />\n'
        '</manifest>',
      );
    }
    manifestFile.writeAsStringSync(xml);
  }

  stdout.writeln('Android berhasil di-patch via Dart: arm64-v8a + landscape + mikrofon');
}
