import 'package:accountee/core/services/share_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

final shareServicesProvider = Provider<ShareServices>((ref) {
  return ShareServices(SharePlus.instance);
});

final appPackageInfoProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});
