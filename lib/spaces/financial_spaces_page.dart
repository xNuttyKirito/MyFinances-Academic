import '../account/account_management.dart';
import '../settings/app_appearance.dart';
import 'space_dashboard_page.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FinancialSpacesPage extends StatefulWidget {
  final User user;

  const FinancialSpacesPage({super.key, required this.user});

  @override
  State<FinancialSpacesPage> createState() => _FinancialSpacesPageState();
}

class _FinancialSpacesPageState extends State<FinancialSpacesPage> {
  late Stream<QuerySnapshot<Map<String, dynamic>>> _spaces;

  bool _creating = false;
  bool _showDeleted = false;
  bool _showAccountSettings = false;
  bool _managing = false;

  String? _selectedSpaceId;
  String? _selectedSpaceName;

  @override
  void initState() {
    super.initState();

    _refreshSpaces();
  }

  void _refreshSpaces() {
    _spaces = _loadSpaces();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _loadSpaces() async* {
    final query = FirebaseFirestore.instance
        .collection('spaces')
        .where('memberIds', arrayContains: widget.user.uid);

    yield await query
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));

    yield* query.snapshots();
  }

  Future<void> _createSpace() async {
    if (_creating) return;

    String name = '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create financial space'),
              content: TextField(
                autofocus: true,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Space name',
                  prefixIcon: Icon(Icons.wallet_outlined),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setDialogState(() => name = value.trim());
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: name.isEmpty
                      ? null
                      : () => Navigator.pop(dialogContext, name),
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || result == null || result.trim().isEmpty) {
      return;
    }

    setState(() => _creating = true);

    try {
      await FirebaseFirestore.instance.collection('spaces').add({
        'name': result.trim(),
        'ownerId': widget.user.uid,
        'memberIds': [widget.user.uid],
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Financial space created successfully')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to create space. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  Future<void> _renameSpace(String spaceId, String currentName) async {
    final controller = TextEditingController(text: currentName);

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Rename financial space'),
              content: TextField(
                controller: controller,
                autofocus: true,
                maxLength: 20,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Space name',
                  prefixIcon: Icon(Icons.wallet_outlined),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setDialogState(() {}),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed:
                      controller.text.trim().isEmpty ||
                          controller.text.trim() == currentName
                      ? null
                      : () => Navigator.pop(
                          dialogContext,
                          controller.text.trim(),
                        ),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (!mounted || result == null) return;

    try {
      await FirebaseFirestore.instance.collection('spaces').doc(spaceId).update(
        {'name': result},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Financial space renamed successfully')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to rename space. Please try again.'),
        ),
      );
    }
  }

  Future<void> _changeDeletion({
    required String spaceId,
    required String name,
    required bool restore,
  }) async {
    if (_managing || _creating) return;

    setState(() => _managing = true);

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            restore ? 'Restore financial space?' : 'Delete financial space?',
          ),
          content: Text(
            restore
                ? 'Restore "$name" and all its financial records?'
                : '"$name" will move to Recently Deleted. '
                      'You can restore it within 30 days. '
                      'Access to this space will be disabled.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: restore
                  ? null
                  : FilledButton.styleFrom(
                      backgroundColor: Theme.of(dialogContext)
                          .colorScheme
                          .error,
                      foregroundColor: Theme.of(dialogContext)
                          .colorScheme
                          .onError,
                    ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(restore ? 'Restore' : 'Delete'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;

      final reference = FirebaseFirestore.instance
          .collection('spaces')
          .doc(spaceId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        final data = snapshot.data();

        if (data == null || data['ownerId'] != widget.user.uid) {
          throw StateError('Space unavailable');
        }

        if (restore) {
          if (data['deletedAt'] == null) {
            throw StateError('Space is not deleted');
          }

          transaction.update(reference, {
            'deletedAt': FieldValue.delete(),
            'memberIds': data['deletedMemberIds'],
            'deletedMemberIds': FieldValue.delete(),
          });
        } else {
          if (data['deletedAt'] != null) {
            throw StateError('Space already deleted');
          }

          transaction.update(reference, {
            'deletedAt': FieldValue.serverTimestamp(),
            'deletedMemberIds': data['memberIds'],
            'memberIds': [widget.user.uid],
          });
        }
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            restore
                ? 'Financial space restored successfully'
                : 'Financial space moved to Recently Deleted',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            restore
                ? 'Unable to restore space. It may have expired.'
                : 'Unable to delete space. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _managing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user.displayName?.trim();
    final displayName = name != null && name.isNotEmpty
        ? name
        : widget.user.email ?? 'User';

    if (_showAccountSettings) {
      return AccountSettingsPage(
        user: widget.user,
        onBack: () => setState(() {
          _showAccountSettings = false;
          _refreshSpaces();
        }),
      );
    }

    if (_selectedSpaceId != null) {
      return SpaceDashboardPage(
        key: ValueKey(_selectedSpaceId),
        spaceId: _selectedSpaceId!,
        spaceName: _selectedSpaceName ?? 'Financial Space',
        onExit: () {
          setState(() {
            _selectedSpaceId = null;
            _selectedSpaceName = null;
            _refreshSpaces();
          });
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_showDeleted ? 'Recently Deleted' : 'MyFinances'),
        leading: _showDeleted
            ? BackButton(
                onPressed: () => setState(() {
                  _showDeleted = false;
                  _refreshSpaces();
                }),
              )
            : null,
        actions: [
          if (!_showDeleted)
            IconButton(
              tooltip: 'Recently Deleted',
              icon: const Icon(Icons.delete_outline),
              onPressed: _managing || _creating
                  ? null
                  : () => setState(() {
                      _showDeleted = true;
                      _refreshSpaces();
                    }),
            ),
          const AppAppearanceButton(),
          IconButton(
            tooltip: 'Account Settings',
            onPressed: _creating || _managing
                ? null
                : () => setState(() => _showAccountSettings = true),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_showDeleted) ...[
                Text(
                  'Welcome, $displayName',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 32),
                Text(
                  'Your Financial Spaces',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
              ],
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _spaces,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Unable to load financial spaces.'),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final spaces =
                        snapshot.data!.docs.where((doc) {
                          final data = doc.data();
                          final deleted = data['deletedAt'];

                          if (!_showDeleted) return deleted == null;

                          return deleted is Timestamp &&
                              data['ownerId'] == widget.user.uid &&
                              DateTime.now().isBefore(
                                deleted.toDate().add(const Duration(days: 30)),
                              );
                        }).toList()..sort(
                          (a, b) => (a.data()['name'] as String).compareTo(
                            b.data()['name'] as String,
                          ),
                        );

                    if (spaces.isEmpty) {
                      return Center(
                        child: Text(
                          _showDeleted
                              ? 'No recently deleted financial spaces.'
                              : "You don't have any financial spaces yet.",
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: spaces.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final space = spaces[index];
                        final data = space.data();
                        final spaceName = data['name'] as String;
                        final isOwner = data['ownerId'] == widget.user.uid;

                        final deletedAt = data['deletedAt'] as Timestamp?;
                        final remaining = deletedAt
                            ?.toDate()
                            .add(const Duration(days: 30))
                            .difference(DateTime.now());

                        final daysLeft = remaining == null
                            ? 0
                            : (remaining.inSeconds / 86400).ceil().clamp(0, 30);

                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: CircleAvatar(
                              child: Icon(
                                isOwner
                                    ? Icons.wallet_outlined
                                    : Icons.group_outlined,
                              ),
                            ),
                            title: Text(spaceName),
                            subtitle: Text(
                              _showDeleted
                                  ? daysLeft > 0
                                        ? '$daysLeft days remaining'
                                        : 'Recovery period expired'
                                  : isOwner
                                  ? 'Owner'
                                  : 'Member',
                            ),
                            trailing: _showDeleted
                                ? TextButton(
                                    onPressed: _managing || daysLeft == 0
                                        ? null
                                        : () => _changeDeletion(
                                            spaceId: space.id,
                                            name: spaceName,
                                            restore: true,
                                          ),
                                    child: const Text('Restore'),
                                  )
                                : isOwner
                                ? PopupMenuButton<String>(
                                    tooltip: 'Manage financial space',
                                    enabled: !_managing,
                                    icon: const Icon(Icons.more_vert),
                                    onSelected: (action) {
                                      if (action == 'rename') {
                                        _renameSpace(space.id, spaceName);
                                      } else if (action == 'delete') {
                                        _changeDeletion(
                                          spaceId: space.id,
                                          name: spaceName,
                                          restore: false,
                                        );
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'rename',
                                        child: ListTile(
                                          leading: Icon(Icons.edit_outlined),
                                          title: Text('Rename'),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: ListTile(
                                          leading: Icon(Icons.delete_outline),
                                          title: Text('Delete'),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ],
                                  )
                                : null,

                            onTap: _showDeleted || _managing
                                ? null
                                : () {
                                    setState(() {
                                      _selectedSpaceId = space.id;
                                      _selectedSpaceName = spaceName;
                                    });
                                  },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (!_showDeleted)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: _creating || _managing ? null : _createSpace,
                    icon: const Icon(Icons.add),
                    label: Text(
                      _creating ? 'Creating...' : 'Create financial space',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
