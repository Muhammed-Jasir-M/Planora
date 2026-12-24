import 'package:flutter_test/flutter_test.dart';
import 'package:planora/core/services/app_update_service.dart';

void main() {
  group('AppUpdateService', () {
    test('compareVersions compares semantic versions accurately', () {
      expect(
        AppUpdateService.compareVersions('1.1.0', '1.0.0'),
        greaterThan(0),
      );
      expect(
        AppUpdateService.compareVersions('v1.0.1', '1.0.0'),
        greaterThan(0),
      );
      expect(AppUpdateService.compareVersions('1.0.0', '1.0.0'), equals(0));
      expect(AppUpdateService.compareVersions('0.9.9', '1.0.0'), lessThan(0));
      expect(AppUpdateService.compareVersions('1.2', '1.1.9'), greaterThan(0));
    });

    test(
      'parseReleasePayload prefers arm64 APK asset over universal and html_url',
      () {
        final info = AppUpdateService.parseReleasePayload({
          'tag_name': 'v1.2.0',
          'body': 'Added quick list grouping and app updates.',
          'html_url':
              'https://github.com/Muhammed-Jasir-M/Planora/releases/tag/v1.2.0',
          'assets': [
            {
              'name': 'Planora-v1.2.0-universal.apk',
              'size': 69940019,
              'browser_download_url': 'https://github.com/Muhammed-Jasir-M/Planora/releases/download/v1.2.0/Planora-v1.2.0-universal.apk',
            },
            {
              'name': 'Planora-v1.2.0-arm64-v8a.apk',
              'size': 27472691,
              'browser_download_url': 'https://github.com/Muhammed-Jasir-M/Planora/releases/download/v1.2.0/Planora-v1.2.0-arm64-v8a.apk',
            },
          ],
        }, currentVersion: '1.0.0');

        expect(info.hasUpdate, isTrue);
        expect(info.latestVersion, '1.2.0');
        expect(info.currentVersion, '1.0.0');
        expect(info.releaseNotes, 'Added quick list grouping and app updates.');
        expect(
          info.downloadUrl,
          'https://github.com/Muhammed-Jasir-M/Planora/releases/download/v1.2.0/Planora-v1.2.0-arm64-v8a.apk',
        );
        expect(info.formattedSize, '26.2 MB');
      },
    );

    test('buildInfoFromTag marks equal tag as up to date', () {
      final info = AppUpdateService.buildInfoFromTag(
        tagName: 'v1.0.0',
        currentVersion: '1.0.0',
      );

      expect(info.hasUpdate, isFalse);
      expect(info.latestVersion, '1.0.0');
      expect(info.downloadUrl, AppUpdateService.releasesPageUrl);
    });
  });
}
