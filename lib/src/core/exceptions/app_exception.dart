import 'package:flutter/widgets.dart';
import '../localization/app_localizations.dart';

enum AppErrorCode { networkTimeout, duplicateItem, serverError, unauthorized, unknown }

class AppException implements Exception {
  final AppErrorCode code;
  const AppException(this.code);

  @override
  String toString() => 'AppException(code: $code)';
}

extension AppErrorCodeX on AppErrorCode {
  String localize(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (this) {
      AppErrorCode.networkTimeout => l10n.errorNetworkTimeout,
      AppErrorCode.duplicateItem => l10n.errorDuplicate,
      AppErrorCode.serverError => l10n.errorServer,
      AppErrorCode.unauthorized => l10n.errorUnauthorized,
      AppErrorCode.unknown => l10n.errorUnknown,
    };
  }
}
