import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        children: [
          _buildListTile(context, Icons.medical_services, 'Medicine & Vaccines'),
          _buildListTile(context, Icons.people, 'Workers'),
          _buildListTile(context, Icons.assignment, 'Work Assignments'),
          _buildListTile(context, Icons.work, 'Daily Work'),
          _buildListTile(context, Icons.attach_money, 'Salary'),
          _buildListTile(context, Icons.bar_chart, 'Reports'),
          _buildListTile(context, Icons.settings, 'Settings'),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Navigate to respective feature
        },
      ),
    );
  }
}
