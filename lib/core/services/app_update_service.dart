import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:planora/core/constants/app_branding.dart';

/// Parsed GitHub release metadata compared against the installed app version.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.checkedAt,
    this.assetName,
    this.assetSizeBytes,
  });

  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String releaseNotes;
  final String downloadUrl;
  final DateTime checkedAt;
  final String? assetName;
  final int? assetSizeBytes;

  String? get formattedSize {
    final bytes = assetSizeBytes;
    if (bytes == null || bytes <= 0) return null;
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}

/// Checks GitHub Releases (falling back to Tags) for newer Planora builds.
class AppUpdateService {
  AppUpdateService._internal();

  static final AppUpdateService _instance = AppUpdateService._internal();

  factory AppUpdateService() => _instance;

  static const String _repoOwner = 'Muhammed-Jasir-M';
  static const String _repoName = 'Planora';
  static const String releasesPageUrl =
      'https://github.com/$_repoOwner/$_repoName/releases';

  AppUpdateInfo? _cachedInfo;

  AppUpdateInfo? get cachedInfo => _cachedInfo;

  /// Checks GitHub for a newer release and caches the result in memory.
  Future<AppUpdateInfo> checkForUpdate({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedInfo != null) {
      return _cachedInfo!;
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);

    try {
      final latestUri = Uri.parse(
        'https://api.github.com/repos/$_repoOwner/$_repoName/releases/latest',
      );
      final latestResponse = await _getJson(client, latestUri);

      if (latestResponse.statusCode == HttpStatus.ok &&
          latestResponse.body is Map<String, dynamic>) {
        final info = parseReleasePayload(
          latestResponse.body as Map<String, dynamic>,
        );
        _cachedInfo = info;
        return info;
      }

      // Fall back to tags when no GitHub Release is published yet.
      final tagsUri = Uri.parse(
        'https://api.github.com/repos/$_repoOwner/$_repoName/tags?per_page=1',
      );
      final tagsResponse = await _getJson(client, tagsUri);
      if (tagsResponse.statusCode == HttpStatus.ok &&
          tagsResponse.body is List &&
          (tagsResponse.body as List).isNotEmpty) {
        final firstTag =
            (tagsResponse.body as List).first as Map<String, dynamic>;
        final tagName = (firstTag['name'] as String? ?? '').trim();
        final info = buildInfoFromTag(tagName: tagName);
        _cachedInfo = info;
        return info;
      }

      throw HttpException(
        'Unable to check updates (HTTP ${latestResponse.statusCode}).',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<_JsonResponse> _getJson(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    request.headers.set(HttpHeaders.userAgentHeader, 'Planora-App');
    final response = await request.close().timeout(const Duration(seconds: 10));
    final raw = await response.transform(utf8.decoder).join();
    dynamic decoded;
    if (raw.trim().isNotEmpty) {
      decoded = jsonDecode(raw);
    }
    return _JsonResponse(statusCode: response.statusCode, body: decoded);
  }

  /// Parses a `/releases/latest` JSON payload into [AppUpdateInfo].
  @visibleForTesting
  static AppUpdateInfo parseReleasePayload(
    Map<String, dynamic> json, {
    String? currentVersion,
    DateTime? checkedAt,
  }) {
    final current = normalizeVersion(currentVersion ?? AppBranding.version);
    final rawTag =
        (json['tag_name'] as String? ?? json['name'] as String? ?? '').trim();
    final latest = normalizeVersion(rawTag);
    final notes = (json['body'] as String? ?? '').trim();
    final htmlUrl = (json['html_url'] as String? ?? releasesPageUrl).trim();
    final assets = json['assets'];

    String downloadUrl = htmlUrl.isEmpty ? releasesPageUrl : htmlUrl;
    String? selectedAssetName;
    int? selectedAssetSize;
    if (assets is List) {
      Map<String, dynamic>? arm64Asset;
      Map<String, dynamic>? universalAsset;
      Map<String, dynamic>? anyAsset;
      for (final item in assets) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String? ?? '').toLowerCase();
        final url = (item['browser_download_url'] as String? ?? '').trim();
        if (url.isEmpty || !name.endsWith('.apk')) continue;
        anyAsset ??= item;
        if (name.contains('arm64')) {
          arm64Asset ??= item;
        } else if (name.contains('universal')) {
          universalAsset ??= item;
        }
      }
      final chosen = arm64Asset ?? universalAsset ?? anyAsset;
      if (chosen != null) {
        downloadUrl = (chosen['browser_download_url'] as String).trim();
        selectedAssetName = (chosen['name'] as String?)?.trim();
        selectedAssetSize = chosen['size'] as int?;
      }
    }

    return AppUpdateInfo(
      currentVersion: current,
      latestVersion: latest.isEmpty ? current : latest,
      hasUpdate: latest.isNotEmpty && compareVersions(latest, current) > 0,
      releaseNotes: notes,
      downloadUrl: downloadUrl,
      checkedAt: checkedAt ?? DateTime.now(),
      assetName: selectedAssetName,
      assetSizeBytes: selectedAssetSize,
    );
  }

  /// Builds [AppUpdateInfo] from a bare Git tag when no Release object exists.
  @visibleForTesting
  static AppUpdateInfo buildInfoFromTag({
    required String tagName,
    String? currentVersion,
    DateTime? checkedAt,
  }) {
    final current = normalizeVersion(currentVersion ?? AppBranding.version);
    final latest = normalizeVersion(tagName);
    return AppUpdateInfo(
      currentVersion: current,
      latestVersion: latest.isEmpty ? current : latest,
      hasUpdate: latest.isNotEmpty && compareVersions(latest, current) > 0,
      releaseNotes: '',
      downloadUrl: releasesPageUrl,
      checkedAt: checkedAt ?? DateTime.now(),
    );
  }

  /// Strips leading `v`/`V` and build metadata (`+...`) or pre-release suffix.
  @visibleForTesting
  static String normalizeVersion(String raw) {
    final trimmed = raw.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final withoutBuild = trimmed.split('+').first.split('-').first.trim();
    return withoutBuild;
  }

  /// Returns > 0 if [latest] is newer than [current], 0 if equal, < 0 if older.
  @visibleForTesting
  static int compareVersions(String latest, String current) {
    final a = _parseParts(latest);
    final b = _parseParts(current);
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av != bv) return av.compareTo(bv);
    }
    return 0;
  }

  static List<int> _parseParts(String version) {
    final clean = normalizeVersion(version);
    if (clean.isEmpty) return const [0, 0, 0];
    return clean
        .split('.')
        .map((part) => int.tryParse(part.trim()) ?? 0)
        .toList();
  }
}

class _JsonResponse {
  const _JsonResponse({required this.statusCode, required this.body});

  final int statusCode;
  final dynamic body;
}
