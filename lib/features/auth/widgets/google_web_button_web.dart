import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

Widget renderGoogleWebButton() {
  return web.renderButton(
    configuration: web.GSIButtonConfiguration(
      size: web.GSIButtonSize.large,
      text: web.GSIButtonText.continueWith,
      theme: web.GSIButtonTheme.outline,
    ),
  );
}
