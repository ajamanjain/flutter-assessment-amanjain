import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../providers/user_provider.dart';
import '../widgets/message_view.dart';
import '../widgets/user_card.dart';
import '../widgets/user_search_bar.dart';
import 'user_detail_screen.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('User Directory')),
      body: SafeArea(
        child: switch (provider.status) {
          UserStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          UserStatus.error => MessageView(
            icon: Icons.cloud_off,
            title: 'Something went wrong',
            message: provider.errorMessage,
            actionLabel: 'Retry',
            onAction: provider.loadUsers,
          ),
          UserStatus.success => _UserListContent(
            users: provider.filteredUsers,
            query: provider.searchQuery,
          ),
        },
      ),
    );
  }
}

class _UserListContent extends StatelessWidget {
  const _UserListContent({required this.users, required this.query});

  final List<User> users;
  final String query;

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<UserProvider>().refreshUsers();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _openDetails(BuildContext context, User user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: UserSearchBar(
            initialValue: query,
            onChanged: context.read<UserProvider>().updateSearchQuery,
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? MessageView(
                  icon: Icons.person_search,
                  title: 'No users found',
                  message: query.trim().isEmpty
                      ? 'There are no users to show.'
                      : 'No name matches "${query.trim()}".',
                )
              : RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: _buildGrid(context),
                ),
        ),
      ],
    );
  }

  Widget _buildGrid(BuildContext context) {
    // One column on phones, more as the window gets wider. The card height
    // follows the system font size so larger text is not cut off.
    final cardHeight = 48 + MediaQuery.textScalerOf(context).scale(72);

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 480,
        mainAxisExtent: cardHeight,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return UserCard(
          key: ValueKey(user.id),
          user: user,
          onTap: () => _openDetails(context, user),
        );
      },
    );
  }
}
