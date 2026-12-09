import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/support/presentation/support_tile.dart';
import 'package:url_launcher/link.dart';

import 'communication_page.dart';

class ServiceInformationScreen extends StatelessWidget {
  const ServiceInformationScreen({super.key});

  @override
  Widget build(BuildContext context) => CommunicationPage(
    title: 'Service information',
    child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Card(
          child: ListTile(
            title: Text(context.tr('Need help with work?')),
            subtitle: Text(context.tr('Contact your workspace manager.')),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            title: Text(context.tr('Attendance recovery')),
            subtitle: Text(context.tr('Include your saved request reference.')),
          ),
        ),
        const SizedBox(height: 14),
        const SupportTile(),
        const SizedBox(height: 14),
        _buildLegalTile(
          const Key('privacy-policy-tile'),
          Icons.privacy_tip_outlined,
          context.tr('Privacy policy'),
          context.tr('How Shiftly handles your data'),
          'https://shiftlyapp-ecru.vercel.app/privacy',
        ),
        const SizedBox(height: 14),
        _buildLegalTile(
          const Key('terms-of-service-tile'),
          Icons.gavel_outlined,
          context.tr('Terms of service'),
          context.tr('Rules for using Shiftly'),
          'https://shiftlyapp-ecru.vercel.app/terms',
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            key: const Key('app-information'),
            title: const Text('Shiftly'),
            subtitle: Text(context.tr('App information and licenses')),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Shiftly',
              children: [
                Text(
                  context.tr(
                    'Your team, shifts, attendance and tasks in one place.',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildLegalTile(
    Key tileKey,
    IconData icon,
    String title,
    String subtitle,
    String url,
  ) => Link(
    uri: Uri.parse(url),
    target: LinkTarget.blank,
    builder: (context, followLink) => Card(
      child: ListTile(
        key: tileKey,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.open_in_new, size: 18),
        onTap: followLink,
      ),
    ),
  );
}
