import 'package:flutter/material.dart';

class InfoItem {
  const InfoItem(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
}

/// A titled card with one row per item, used on the details screen.
class InfoSection extends StatelessWidget {
  const InfoSection({super.key, required this.title, required this.items});

  final String title;
  final List<InfoItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final item in items)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.value.isEmpty ? 'Not available' : item.value),
              subtitle: Text(item.label),
            ),
        ],
      ),
    );
  }
}
