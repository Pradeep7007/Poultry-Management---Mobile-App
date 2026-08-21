import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_colors.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingM),
        children: [
          _buildListTile(context, Icons.medical_services, 'Medicine', customColors.medicine, customColors.medicineContainer, null),
          _buildListTile(context, Icons.vaccines, 'Vaccines', customColors.vaccine, customColors.vaccineContainer, null),
          _buildListTile(context, Icons.people, 'Workers', customColors.workers, customColors.workersContainer, null),
          _buildListTile(context, Icons.assignment, 'Work Assignments', customColors.work, customColors.workContainer, null),
          _buildListTile(context, Icons.work, 'Daily Work', customColors.work, customColors.workContainer, null),
          _buildListTile(context, Icons.attach_money, 'Salary', customColors.salary, customColors.salaryContainer, null),
          _buildListTile(context, Icons.bar_chart, 'Reports', customColors.reports, customColors.reportsContainer, () => context.go('/more/reports')),
          const Divider(height: AppTheme.spacingXl),
          _buildListTile(context, Icons.settings, 'Settings', Theme.of(context).colorScheme.onSurfaceVariant, Theme.of(context).colorScheme.surfaceContainerHighest, null),
        ],
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, Color iconColor, Color bgColor, VoidCallback? onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
