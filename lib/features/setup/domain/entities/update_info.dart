import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_info.freezed.dart';
part 'update_info.g.dart';

/// Represents information about a software update.
///
/// Parameters:
/// - `isUpdateAvailable` (bool): Whether a newer version is available.
/// - `latestVersion` (String): The release label shown to the user.
/// - `nightlyReleaseId` (String?): Full nightly version including build number,
///   or the release commit when versioned assets are unavailable.
/// - `currentVersion` (String): The current version of the application.
/// - `releaseUrl` (String): The URL to the latest release on GitHub.
/// - `releaseNotes` (String?): Optional release notes for the update.
/// - `androidApkUrl` (String?): Optional direct download URL for the matching Android APK.
/// - `androidApkSha256` (String?): Lowercase hex SHA-256 digest GitHub reports
///   for that APK, used to verify one-click downloads when present.
///
/// Example:
/// ```dart
/// final info = UpdateInfo(
///   isUpdateAvailable: true,
///   latestVersion: '1.9.0',
///   currentVersion: '1.8.1',
///   releaseUrl: 'https://github.com/Alchemist-Aloha/StashFlow/releases/tag/1.9.0',
///   androidApkUrl: 'https://github.com/.../app-arm64-v8a-release.apk',
/// );
/// ```
@freezed
abstract class UpdateInfo with _$UpdateInfo {
  const factory UpdateInfo({
    required bool isUpdateAvailable,
    required String latestVersion,
    required String currentVersion,
    required String releaseUrl,
    String? nightlyReleaseId,
    String? releaseNotes,
    String? androidApkUrl,
    String? androidApkSha256,
  }) = _UpdateInfo;

  factory UpdateInfo.fromJson(Map<String, dynamic> json) =>
      _$UpdateInfoFromJson(json);
}
