import 'package:flutter/material.dart';
import 'package:shock_alarm_app/components/constrained_container.dart';
import 'package:shock_alarm_app/components/desktop_mobile_refresh_indicator.dart';
import 'package:shock_alarm_app/components/padded_card.dart';
import 'package:shock_alarm_app/components/predefined_spacing.dart';
import 'package:shock_alarm_app/services/alarm_list_manager.dart';

/// A home/overview tab mirroring the web dashboard's "Welcome back" screen:
/// shocker/hub counts, hub online status, and quick links into the other tabs.
class HomeScreen extends StatefulWidget {
  final AlarmListManager manager;

  const HomeScreen({Key? key, required this.manager}) : super(key: key);

  @override
  State<StatefulWidget> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  bool loading = false;

  Future<void> refresh() async {
    setState(() => loading = true);
    await widget.manager.updateShockerStore();
    if (mounted) setState(() => loading = false);
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final manager = widget.manager;
    final t = Theme.of(context);
    final token = manager.getAnyUserToken(true);
    final hubCount = manager.hubs.length;
    final onlineHubCount =
        manager.hubs.where((h) => manager.onlineHubs.contains(h.id)).length;
    final shockerCount = manager.shockers.length;
    final allOnline = hubCount > 0 && onlineHubCount == hubCount;

    return DesktopMobileRefreshIndicator(
      onRefresh: refresh,
      child: ConstrainedContainer(
        child: ListView(
          padding: PredefinedSpacing.paddingMedium(),
          children: [
            Text(
              token != null ? "Welcome back, ${token.name}" : "Welcome",
              style: t.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Here's an overview of your OpenShock setup.",
              style: t.textTheme.bodyMedium
                  ?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            _StatCard(
              icon: Icons.flash_on,
              label: "Shockers",
              value: "$shockerCount",
              onTap: () => manager.jumpToTabByLabel?.call('Devices'),
            ),
            const SizedBox(height: 12),
            _StatCard(
              icon: Icons.router,
              label: "Hubs",
              value: "$hubCount",
              subtitle: hubCount == 0 ? null : "$onlineHubCount online",
              onTap: () => manager.jumpToTabByLabel?.call('Devices'),
            ),
            const SizedBox(height: 12),
            _StatCard(
              icon: Icons.circle,
              iconColor:
                  hubCount == 0 ? t.disabledColor : (allOnline ? Color(0xFF14F014) : Color(0xFFF01414)),
              label: "Hub Status",
              value: hubCount == 0
                  ? "No hubs"
                  : (allOnline
                      ? "All online"
                      : "${hubCount - onlineHubCount} offline"),
            ),
            const SizedBox(height: 24),
            Text(
              "Quick Links",
              style: t.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _QuickLink(
              icon: Icons.flash_on,
              title: "My Shockers",
              subtitle: "Control your shockers",
              onTap: () => manager.jumpToTabByLabel?.call('Devices'),
            ),
            _QuickLink(
              icon: Icons.router,
              title: "Hubs",
              subtitle: "Manage your devices",
              onTap: () => manager.jumpToTabByLabel?.call('Devices'),
            ),
            _QuickLink(
              icon: Icons.share,
              title: "Shared Shockers",
              subtitle: "Shockers shared with you or by you",
              onTap: () => manager.jumpToTabByLabel?.call('Shares'),
            ),
            if (manager.settings.useAlarmServer ||
                widget.manager.hasAccountWithShockers())
              _QuickLink(
                icon: Icons.alarm,
                title: "Alarms",
                subtitle: "Manage your alarms",
                onTap: () => manager.jumpToTabByLabel?.call('Alarms'),
              ),
            _QuickLink(
              icon: Icons.settings,
              title: "Settings",
              subtitle: "Account and app settings",
              onTap: () => manager.jumpToTabByLabel?.call('Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: PaddedCard(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: t.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: t.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (subtitle != null)
                  Text(subtitle!,
                      style: t.textTheme.bodySmall
                          ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ],
            ),
            Icon(icon, color: iconColor ?? t.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _QuickLink({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: PaddedCard(
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
