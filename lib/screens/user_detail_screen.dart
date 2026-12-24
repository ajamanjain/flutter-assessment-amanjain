import 'package:flutter/material.dart';

import '../models/user.dart';
import '../widgets/info_section.dart';
import '../widgets/user_avatar.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('User Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  UserAvatar(user: user, radius: 44),
                  const SizedBox(height: 12),
                  Text(
                    user.name,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '@${user.username}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  InfoSection(
                    title: 'Contact',
                    items: [
                      InfoItem(Icons.email_outlined, 'Email', user.email),
                      InfoItem(Icons.phone_outlined, 'Phone', user.phone),
                      InfoItem(Icons.language, 'Website', user.website),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InfoSection(
                    title: 'Address',
                    items: [
                      InfoItem(
                        Icons.location_on_outlined,
                        'Address',
                        user.address.formatted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InfoSection(
                    title: 'Company',
                    items: [
                      InfoItem(
                        Icons.business_outlined,
                        'Name',
                        user.company.name,
                      ),
                      InfoItem(
                        Icons.format_quote,
                        'Tagline',
                        user.company.catchPhrase,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
