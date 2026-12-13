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
  final searchController = TextEditingController();
  String query = '';
  bool loading = true, saving = false;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      await widget.controller.loadApps();
    } catch (_) {
      error = 'Could not load your apps. Please try again.';
    }
    if (mounted) setState(() => loading = false);
  }

  String _initialFor(String name) {
    final trimmed = name.trimLeft();
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final normalizedQuery = query.trim().toLowerCase();
    final apps = normalizedQuery.isEmpty
        ? c.installedApps
        : c.installedApps
              .where((a) => a.name.toLowerCase().contains(normalizedQuery))
              .toList();
    final scheme = Theme.of(context).colorScheme;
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
                        controller: searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          labelText: 'Search apps',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    searchController.clear();
                                    setState(() => query = '');
                                  },
                                  icon: const Icon(Icons.clear),
                                ),
                        ),
                        onChanged: (text) => setState(() => query = text),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${selected.length} ${selected.length == 1 ? 'app' : 'apps'} selected · phone and system settings stay available',
                            ),
                          ),
                          if (selected.isNotEmpty && !saving)
                            TextButton(
                              onPressed: () => setState(selected.clear),
                              child: const Text('Clear all'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(error!, textAlign: TextAlign.center),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      loading = true;
                                      error = null;
                                    });
                                    _load();
                                  },
                                  child: const Text('Try again'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : apps.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              c.installedApps.isEmpty
                                  ? 'No apps found on this device.'
                                  : 'No apps match "${query.trim()}".',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: apps.length,
                          itemBuilder: (context, index) {
                            final app = apps[index];
                            return CheckboxListTile(
                              value: selected.contains(app.packageName),
                              title: Text(app.name),
                              secondary: CircleAvatar(
                                backgroundColor: scheme.surfaceContainer,
                                foregroundColor: scheme.onSurface,
                                child: Text(_initialFor(app.name)),
                              ),
                              onChanged: saving
                                  ? null
                                  : (value) => setState(() {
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
                      onPressed: saving || c.saving || loading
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
                        saving
                            ? 'Saving…'
                            : 'Save ${selected.length} ${selected.length == 1 ? 'app' : 'apps'}',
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
