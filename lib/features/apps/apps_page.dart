import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class AppsPage extends StatefulWidget {
  const AppsPage({super.key, required this.controller});
  final WellbeingController controller;
  @override
  State<AppsPage> createState() => _AppsPageState();
}

class _AppsPageState extends State<AppsPage> {
  late final selected = {...widget.controller.profile.blockedApps};
  String query = '';
  bool loading = true, saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await widget.controller.loadApps();
    } catch (_) {
      error = 'Could not load your apps. Please try again.';
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final apps = c.installedApps
        .where((a) => a.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your distractions')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keep the useful apps. Add a little space around the rest.',
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: const InputDecoration(
                          labelText: 'Search apps',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (text) => setState(() => query = text),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${selected.length} apps selected · phone and system settings stay available',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : error != null
                      ? Center(
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                loading = true;
                                error = null;
                              });
                              _load();
                            },
                            child: Text(error!),
                          ),
                        )
                      : apps.isEmpty
                      ? const Center(child: Text('No matching apps'))
                      : ListView.builder(
                          itemCount: apps.length,
                          itemBuilder: (context, index) {
                            final app = apps[index];
                            return CheckboxListTile(
                              value: selected.contains(app.packageName),
                              title: Text(app.name),
                              secondary: CircleAvatar(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainer,
                                child: Text(
                                  app.name.isEmpty
                                      ? '?'
                                      : app.name.substring(0, 1),
                                ),
                              ),
                              onChanged: (value) => setState(() {
                                if (value == true) {
                                  selected.add(app.packageName);
                                } else {
                                  selected.remove(app.packageName);
                                }
                              }),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: saving
                          ? null
                          : () async {
                              setState(() => saving = true);
                              try {
                                await c.update(
                                  c.profile.copyWith(blockedApps: selected),
                                );
                                if (context.mounted) Navigator.pop(context);
                              } catch (_) {
                                if (context.mounted) {
                                  setState(() => saving = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not save the app selection.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                      child: Text(
                        saving ? 'Saving…' : 'Save ${selected.length} apps',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
