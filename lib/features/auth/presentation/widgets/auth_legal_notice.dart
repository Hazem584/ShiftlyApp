import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:url_launcher/link.dart';

class AuthLegalNotice extends StatelessWidget {
  const AuthLegalNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final linkStyle = muted?.copyWith(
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
        _buildLink(
          const Key('auth-terms-link'),
          'https://shiftlyapp-ecru.vercel.app/terms',
          context.tr('Terms of service'),
          linkStyle,
        ),
        Text(context.tr('and'), style: muted),
        _buildLink(
          const Key('auth-privacy-link'),
          'https://shiftlyapp-ecru.vercel.app/privacy',
          context.tr('Privacy policy'),
          linkStyle,
        ),
      ],
    );
  }

  Widget _buildLink(Key key, String url, String label, TextStyle? style) =>
      Link(
        uri: Uri.parse(url),
        target: LinkTarget.blank,
        builder: (context, followLink) => MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: key,
            onTap: followLink,
            child: Text(label, style: style),
          ),
        ),
      );
}
