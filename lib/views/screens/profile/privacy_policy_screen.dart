import 'package:flutter/material.dart';

/// Plain-language privacy information for the marketplace operator to review
/// and localize. It intentionally does not claim features that are not present.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Your privacy',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              'This summary explains the data used by Afghan Bazar. The '
              'marketplace operator should review and localize it before '
              'publishing the app.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            _section(
              context,
              'Information we process',
              'Supabase Auth stores your account email and credentials. Your '
              'profile may contain a display name, phone number, bio, and '
              'avatar. Advertisements, reports, conversations, messages, and '
              'notifications are stored for marketplace operation and safety.',
            ),
            _section(
              context,
              'How information is used',
              'We use this information to authenticate you, display public '
              'listings, enable conversations, prevent abuse, and moderate '
              'advertisements. Passwords and private message bodies are not '
              'written to application logs or the public catalog cache.',
            ),
            _section(
              context,
              'Who can see your information',
              'Approved advertisement content is public. Private profile '
              'information is available only to its owner. Conversations and '
              'messages are available only to their participants. Reports are '
              'available only to administrators. Notifications are available '
              'only to their recipient.',
            ),
            _section(
              context,
              'Storage and local data',
              'Private images use private Storage buckets with server-side '
              'policies. The auth session and PKCE values use secure storage. '
              'SharedPreferences is used for UI/location preferences and '
              'public catalog caching, not passwords or private messages. '
              'Public searches cache approved results only, hash the search '
              'text, and omit signed image URLs and moderation notes. Cache '
              'entries are best-effort and may remain on other devices until '
              'refreshed; private profiles and messages are not cached.',
            ),
            _section(
              context,
              'Your choices',
              'You can edit your profile, sign out, or permanently delete '
              'your account from Profile → Settings → Delete account. '
              'Deletion requires typing DELETE MY ACCOUNT and cannot be '
              'undone. The backend flow removes the account profile, '
              'advertisements, conversations, and app-owned private images, '
              'and revokes available Auth sessions. This device’s public '
              'catalog cache is cleared after successful deletion. Operator '
              'logs and backups may have separate retention policies.',
            ),
            _section(
              context,
              'Security',
              'The app uses the publishable/anon key only. Authorization is '
              'enforced by PostgreSQL RLS, Storage policies, and checked '
              'server-side functions rather than Flutter visibility alone.',
            ),
            const SizedBox(height: 12),
            Text(
              'For privacy questions, contact the marketplace operator through '
              'its official support channel.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
