import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class AuthLegalNotice extends StatelessWidget {
  const AuthLegalNotice({super.key});

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final link = muted?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        Text(context.tr('By continuing, you agree to our'), style: muted),
        InkWell(
          key: const Key('auth-terms-link'),
          onTap: () => _open('https://shiftlyapp-ecru.vercel.app/terms'),
          child: Text(context.tr('Terms of service'), style: link),
        ),
        Text(context.tr('and'), style: muted),
        InkWell(
          key: const Key('auth-privacy-link'),
          onTap: () => _open('https://shiftlyapp-ecru.vercel.app/privacy'),
          child: Text(context.tr('Privacy policy'), style: link),
        ),
      ],
    );
  }
}
