import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/support/presentation/support_tile.dart';
import 'package:url_launcher/url_launcher.dart';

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
        Card(
          child: ListTile(
            key: const Key('privacy-policy-tile'),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(context.tr('Privacy policy')),
            subtitle: Text(context.tr('How Shiftly handles your data')),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => launchUrl(
              Uri.parse('https://shiftlyapp-ecru.vercel.app/privacy'),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            key: const Key('terms-of-service-tile'),
            leading: const Icon(Icons.gavel_outlined),
            title: Text(context.tr('Terms of service')),
            subtitle: Text(context.tr('Rules for using Shiftly')),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => launchUrl(
              Uri.parse('https://shiftlyapp-ecru.vercel.app/terms'),
              mode: LaunchMode.externalApplication,
            ),
          ),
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
}
