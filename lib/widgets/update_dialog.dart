import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../services/app_update_service.dart';

class AppUpdateDialog extends StatefulWidget {
  final AppReleaseInfo release;
  final String currentVersion;
  final AppUpdateService service;

  const AppUpdateDialog({
    super.key,
    required this.release,
    required this.currentVersion,
    required this.service,
  });

  static Future<void> checkAndPrompt(
    BuildContext context, {
    bool showNoUpdateMessage = false,
  }) async {
    if (!showNoUpdateMessage &&
        (kIsWeb || defaultTargetPlatform != TargetPlatform.android)) {
      return;
    }

    final service = AppUpdateService();
    try {
      final current = await service.getCurrentVersion();
      final release = await service.checkForUpdate(
        currentVersionOverride: current,
      );
      if (!context.mounted) return;

      if (release != null) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AppUpdateDialog(
            release: release,
            currentVersion: current,
            service: service,
          ),
        );
      } else if (showNoUpdateMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('أنت تستخدم أحدث إصدار ($current)')),
        );
      }
    } catch (_) {
      if (showNoUpdateMessage && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذّر التحقق من التحديثات. تحقق من اتصالك بالإنترنت.'),
          ),
        );
      }
    }
  }

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool _downloading = false;
  bool _cancelled = false;
  bool _needsPermission = false;
  double _progress = 0.0;
  int _received = 0;
  int _total = 0;
  String? _downloadedPath;
  String? _error;

  String _formatMb(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  Future<void> _startDownloadAndInstall() async {
    setState(() {
      _downloading = true;
      _cancelled = false;
      _needsPermission = false;
      _error = null;
      _progress = 0.0;
      _received = 0;
      _total = widget.release.sizeBytes;
    });

    try {
      final path = await widget.service.downloadApk(
        widget.release,
        isCancelled: () => _cancelled,
        onProgress: (progress, received, total) {
          if (!mounted) return;
          setState(() {
            _progress = progress;
            _received = received;
            _total = total;
          });
        },
      );
      if (!mounted) return;
      _downloadedPath = path;
      await _launchInstaller(path);
    } catch (e) {
      if (!mounted) return;
      if (_cancelled) {
        Navigator.of(context).pop();
        return;
      }
      setState(() {
        _downloading = false;
        _error = 'تعذّر تحميل التحديث. تحقق من الإنترنت وحاول مجدداً.';
      });
    }
  }

  Future<void> _launchInstaller(String path) async {
    final result = await widget.service.installApk(path);
    if (!mounted) return;

    if (result == ApkInstallResult.permissionRequired) {
      setState(() {
        _downloading = false;
        _needsPermission = true;
      });
      return;
    }

    if (result == ApkInstallResult.failed) {
      setState(() {
        _downloading = false;
        _error = 'تعذّر فتح مثبت التطبيقات. حاول مجدداً.';
      });
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_progress * 100).round();

    return PopScope(
      canPop: !_downloading,
      child: AlertDialog(
        title: const Text('يوجد تحديث جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'الإصدار الجديد: ${widget.release.version} (الحالي: ${widget.currentVersion})',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (!_downloading &&
                !_needsPermission &&
                widget.release.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: SingleChildScrollView(
                  child: Text(
                    widget.release.releaseNotes,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ],
            if (_downloading) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: _total > 0 ? _progress : null),
              const SizedBox(height: 8),
              Text(
                _total > 0
                    ? 'جارٍ التحميل... $percent% (${_formatMb(_received)} / ${_formatMb(_total)})'
                    : 'جارٍ التحميل... ${_formatMb(_received)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (_needsPermission) ...[
              const SizedBox(height: 12),
              Text(
                'تم تحميل التحديث بنجاح. يرجى تفعيل إذن تثبيت التطبيقات من هذا المصدر ثم الضغط على «تثبيت الآن».',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
        actions: _downloading
            ? [
                TextButton(
                  onPressed: () => setState(() => _cancelled = true),
                  child: const Text('إلغاء'),
                ),
              ]
            : _needsPermission && _downloadedPath != null
                ? [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('لاحقاً'),
                    ),
                    FilledButton(
                      onPressed: () => _launchInstaller(_downloadedPath!),
                      child: const Text('تثبيت الآن'),
                    ),
                  ]
                : [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('لاحقاً'),
                    ),
                    FilledButton(
                      onPressed: _startDownloadAndInstall,
                      child: const Text('تحديث الآن'),
                    ),
                  ],
      ),
    );
  }
}
