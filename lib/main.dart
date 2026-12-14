import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const BeeEditorApp());
}

class BeeEditorApp extends StatelessWidget {
  const BeeEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BeeEditor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF16181C),
      ),
      home: const BeeEditorScreen(),
    );
  }
}

class BeeEditorScreen extends StatefulWidget {
  const BeeEditorScreen({super.key});

  @override
  State<BeeEditorScreen> createState() => _BeeEditorScreenState();
}

class _BeeEditorScreenState extends State<BeeEditorScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  Future<void> _initController() async {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is AndroidWebViewPlatform) {
      params = AndroidWebViewControllerCreationParams();
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params);
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setBackgroundColor(const Color(0xFF16181C));

    await controller.addJavaScriptChannel(
      'BeeNative',
      onMessageReceived: (JavaScriptMessage message) async {
        await _handleJsMessage(message.message);
      },
    );

    if (controller.platform is AndroidWebViewController) {
      final androidCtrl = controller.platform as AndroidWebViewController;
      await AndroidWebViewController.enableDebugging(false);
      await androidCtrl.setMediaPlaybackRequiresUserGesture(false);

      await androidCtrl.setOnPlatformPermissionRequest(
        (PlatformWebViewPermissionRequest request) async {
          if (request.types.contains(WebViewPermissionResourceType.microphone)) {
            final status = await Permission.microphone.request();
            if (status.isGranted) {
              await request.grant();
            } else {
              await request.deny();
            }
          } else {
            await request.grant();
          }
        },
      );

      await androidCtrl.setOnShowFileSelector(
        (FileSelectorParams params) async {
          final allowMultiple = params.mode == FileSelectorMode.openMultiple;
          final result = await FilePicker.platform.pickFiles(
            allowMultiple: allowMultiple,
            type: FileType.any,
          );
          if (result == null || result.files.isEmpty) {
            return <String>[];
          }
          return result.files
              .where((f) => f.path != null)
              .map((f) => Uri.file(f.path!).toString())
              .toList();
        },
      );
    }

    await controller.loadFlutterAsset('web/index.html');
    _controller = controller;
    if (mounted) setState(() {});
  }

  Future<void> _handleJsMessage(String raw) async {
    try {
      final payload = jsonDecode(raw) as Map<String, dynamic>;
      if (payload['action'] != 'saveFile') return;

      final rawName = (payload['name'] as String? ?? 'BeeEditor.bin')
          .replaceAll(RegExp(r'[\/:*?"<>|]'), '_');
      final b64 = payload['data'] as String? ?? '';
      final bytes = base64Decode(b64);

      if (Platform.isAndroid) {
        final publicDocs = Directory('/storage/emulated/0/Documents/BeeEditor');
        try {
          if (!await publicDocs.exists()) {
            await publicDocs.create(recursive: true);
          }
          final outFile = File('${publicDocs.path}/$rawName');
          await outFile.writeAsBytes(bytes, flush: true);
          _notifyToast('Tersimpan: Documents/BeeEditor/$rawName');
          return;
        } catch (_) {
          // Fallback ke cache + share sheet jika scoped storage membatasi akses langsung
        }
      }

      final tempDir = await getTemporaryDirectory();
      final cacheFile = File('${tempDir.path}/$rawName');
      await cacheFile.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        [XFile(cacheFile.path)],
        subject: rawName,
        text: 'Simpan / bagikan $rawName',
      );
      _notifyToast('File siap dibagikan: $rawName');
    } catch (e) {
      _notifyToast('Gagal menyimpan file: $e');
    }
  }

  void _notifyToast(String text) {
    final escaped = jsonEncode(text);
    _controller.runJavaScript('if(typeof toast==="function")toast($escaped);');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF16181C),
      body: SafeArea(
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}
