import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/features/settings/appearance_cards.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/apps/app_selection.dart';
import 'package:stop_doom_scrolling/features/settings/permissions_card.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});
  final WellbeingController controller;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Make it yours')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final c = controller;
          final p = c.profile;
          return ContentPage(
            children: [
              PermissionsCard(controller: c),
              const SizedBox(height: 24),
              BloomCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.apps_outlined),
                      title: const Text('Your quiet zone'),
                      subtitle: Text(
                        '${c.selectedCount} selected ${c.selectedCount == 1 ? 'app' : 'apps'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: c.saving ? null : () => chooseApps(context, c),
                    ),
                    SwitchListTile.adaptive(
                      title: const Text('Always take a mindful pause'),
                      subtitle: const Text(
                        'Pause your chosen apps throughout the day. Turn off to block only during focus and routines.',
                      ),
                      value: p.mindfulMode,
                      onChanged: c.saving
                          ? null
                          : (v) => runAction(
                              context,
                              () => c.update(p.copyWith(mindfulMode: v)),
                            ),
                    ),
                    SwitchListTile.adaptive(
                      title: const Text('Strict mode'),
                      subtitle: const Text(
                        'Only an emergency unlock is offered. Settings and phone remain available.',
                      ),
                      value: p.strict,
                      onChanged: c.saving
                          ? null
                          : (v) async {
                              if (v &&
                                  !await confirm(
                                    context,
                                    title: 'A firmer boundary?',
                                    message:
                                        'Strict mode removes regular 5-minute passes. An emergency unlock remains available after a pause. You can turn strict mode off here or disable accessibility in system settings.',
                                    action: 'Enable strict mode',
                                  )) {
                                return;
                              }
                              if (context.mounted) {
                                await runAction(
                                  context,
                                  () => c.update(p.copyWith(strict: v)),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CompanionLookCard(controller: c),
              AppIconCard(controller: c),
              const SizedBox(height: 24),
              BloomCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Companion name'),
                      subtitle: Text(p.creatureName),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: c.saving
                          ? null
                          : () async {
                              final value = await showDialog<String>(
                                context: context,
                                builder: (context) =>
                                    _NameDialog(initial: p.creatureName),
                              );
                              if (value != null && context.mounted) {
                                await runAction(
                                  context,
                                  () => c.update(
                                    c.profile.copyWith(creatureName: value),
                                  ),
                                );
                              }
                            },
                    ),
                    ListTile(
                      title: const Text('Daily focus goal'),
                      subtitle: Text('${p.dailyGoal} minutes'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: c.saving
                          ? null
                          : () async {
                              final goal = await showModalBottomSheet<int>(
                                context: context,
                                useSafeArea: true,
                                isScrollControlled: true,
                                builder: (context) => SafeArea(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            24,
                                            4,
                                            24,
                                            12,
                                          ),
                                          child: Text(
                                            'Daily focus goal',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleLarge,
                                          ),
                                        ),
                                        for (final m in [15, 30, 60, 90, 120])
                                          ListTile(
                                            title: Text('$m minutes'),
                                            trailing: p.dailyGoal == m
                                                ? const Icon(Icons.check)
                                                : null,
                                            onTap: () =>
                                                Navigator.pop(context, m),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                              if (goal != null && context.mounted) {
                                await runAction(
                                  context,
                                  () => c.update(
                                    c.profile.copyWith(dailyGoal: goal),
                                  ),
                                );
                              }
                            },
                    ),
                    SwitchListTile.adaptive(
                      title: const Text('Reduced motion'),
                      subtitle: const Text(
                        'Keep your companion still. System motion preferences are also respected.',
                      ),
                      value: p.reduceMotion,
                      onChanged: c.saving
                          ? null
                          : (v) => runAction(
                              context,
                              () => c.update(p.copyWith(reduceMotion: v)),
                            ),
                    ),
                    SwitchListTile.adaptive(
                      title: const Text('Light appearance'),
                      value: p.lightTheme,
                      onChanged: c.saving
                          ? null
                          : (v) => runAction(
                              context,
                              () => c.update(p.copyWith(lightTheme: v)),
                            ),
                    ),
                  ],
                ),
              ),
              if (c.access.platform == 'android') ...[
                const SizedBox(height: 24),
                BloomCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: const Text('Focus notifications'),
                        subtitle: const Text(
                          'Optional reminders when a session finishes',
                        ),
                        onTap: () => runAction(
                          context,
                          () => c.platform.openPermission('notifications'),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.battery_saver_outlined),
                        title: const Text('Background reliability'),
                        subtitle: const Text(
                          'If your phone stops blocking, allow Unscroll to run without battery restrictions.',
                        ),
                        onTap: () => runAction(
                          context,
                          () => c.platform.openPermission('battery'),
                        ),
                      ),
                      const ListTile(
                        leading: Icon(Icons.widgets_outlined),
                        title: Text('Add the home-screen widget'),
                        subtitle: Text(
                          'Long-press your home screen, choose Widgets, then Unscroll. Widget health updates when the app syncs.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              BloomCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.ios_share_outlined),
                      title: const Text('Export my data'),
                      subtitle: const Text(
                        'Share a JSON copy of your local profile and focus history',
                      ),
                      onTap: () => runAction(context, c.export),
                    ),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy, simply'),
                      subtitle: const Text(
                        'No accounts, analytics or cloud uploads. Hive stores your preferences and focus history in app-private storage. Android usage events are read on this device only. Ads are served by Google AdMob, which follows the consent choices you made.',
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: Ads.ready,
                      builder: (context, ready, _) => ready
                          ? ListTile(
                              leading: const Icon(Icons.ads_click_outlined),
                              title: const Text('Ad privacy choices'),
                              subtitle: const Text(
                                'Review how ads may use your data',
                              ),
                              onTap: () => ConsentForm.showPrivacyOptionsForm((
                                formError,
                              ) {
                                if (formError != null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Privacy options are unavailable right now. Please try again later.',
                                      ),
                                    ),
                                  );
                                }
                              }),
                            )
                          : const SizedBox.shrink(),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: const Text('Reset my garden'),
                      subtitle: const Text(
                        'Delete history, routines and selected apps',
                      ),
                      onTap: c.saving
                          ? null
                          : () async {
                              if (await confirm(
                                    context,
                                    title: 'Start a fresh garden?',
                                    message:
                                        'Your saved focus history, routines, app choices and settings will be deleted from this device. You cannot undo this.',
                                    action: 'Reset everything',
                                  ) &&
                                  context.mounted) {
                                await runAction(context, () async {
                                  await c.reset();
                                  if (context.mounted) {
                                    Navigator.popUntil(
                                      context,
                                      (route) => route.isFirst,
                                    );
                                  }
                                });
                              }
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Unscroll · 1.0.0\nMade for a little less scrolling and a little more living.',
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});
  final String initial;
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final name = TextEditingController(text: widget.initial);
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void _submit() {
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Enter a name');
      return;
    }
    Navigator.pop(context, name.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('A name for your bloom'),
    content: TextField(
      controller: name,
      autofocus: true,
      maxLength: 24,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onChanged: (value) {
        if (error != null && value.trim().isNotEmpty) {
          setState(() => error = null);
        }
      },
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        labelText: 'Companion name',
        errorText: error,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Save')),
    ],
  );
}
