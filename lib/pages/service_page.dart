import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'home_page.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final DatabaseReference _servicesRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://flutter-app-669f8-default-rtdb.firebaseio.com',
  ).ref('services');

  final Map<String, ({IconData icon, String label})> _availableIcons = {
    'build': (icon: Icons.build_rounded, label: 'Repair'),
    'cleaning': (icon: Icons.cleaning_services_rounded, label: 'Cleaning'),
    'electrical': (icon: Icons.electrical_services_rounded, label: 'Electrical'),
    'plumbing': (icon: Icons.plumbing_rounded, label: 'Plumbing'),
    'delivery': (icon: Icons.local_shipping_rounded, label: 'Delivery'),
    'design': (icon: Icons.design_services_rounded, label: 'Design'),
    'support': (icon: Icons.support_agent_rounded, label: 'Support'),
    'security': (icon: Icons.security_rounded, label: 'Security'),
  };

  // CREATE & UPDATE
  void _showServiceFormDialog({
    String? itemKey,
    Map<String, dynamic>? existingData,
  }) {
    final isEditing = itemKey != null;

    final titleController =
    TextEditingController(text: existingData?['title']?.toString() ?? '');
    final descController = TextEditingController(
        text: existingData?['description']?.toString() ?? '');
    String selectedIconKey = existingData?['icon']?.toString() ?? 'build';
    if (!_availableIcons.containsKey(selectedIconKey)) {
      selectedIconKey = 'build';
    }

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final primaryColor = Theme.of(context).colorScheme.primary;

            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text(
                isEditing ? 'Edit Service' : 'Add New Service',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Service Title',
                          hintText: 'e.g., Network Setup',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Title is required'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: descController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Describe what this service includes...',
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Description is required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Select Service Icon:',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availableIcons.entries.map((entry) {
                          final isSelected = selectedIconKey == entry.key;
                          return ChoiceChip(
                            selected: isSelected,
                            selectedColor: primaryColor,
                            backgroundColor: Colors.grey.shade100,
                            label: Text(
                              entry.value.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color:
                                isSelected ? Colors.white : Colors.black87,
                              ),
                            ),
                            avatar: Icon(
                              entry.value.icon,
                              size: 18,
                              color: isSelected ? Colors.white : primaryColor,
                            ),
                            onSelected: (_) {
                              setDialogState(() => selectedIconKey = entry.key);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(dialogContext);
                    final nowMs = DateTime.now().millisecondsSinceEpoch;
                    final payload = <String, dynamic>{
                      'title': titleController.text.trim(),
                      'description': descController.text.trim(),
                      'icon': selectedIconKey,
                      'updatedAt': nowMs,
                    };

                    navigator.pop();

                    try {
                      if (isEditing) {
                        // UPDATE
                        await _servicesRef.child(itemKey).update(payload);
                        if (!mounted) return;
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Service updated successfully!'),
                            backgroundColor: Color(0xFF0F766E),
                          ),
                        );
                      } else {
                        // CREATE
                        payload['createdAt'] = nowMs;
                        await _servicesRef.push().set(payload);
                        if (!mounted) return;
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('New service added!'),
                            backgroundColor: Color(0xFF0F766E),
                          ),
                        );
                      }
                    } catch (e) {
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Operation failed: $e'),
                          backgroundColor: Colors.red.shade700,
                        ),
                      );
                    }
                  },
                  child: Text(isEditing ? 'Update' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      descController.dispose();
    });
  }

  // DELETE
  void _confirmDeleteService(String itemKey, String title) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Service'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(dialogContext);
              try {
                await _servicesRef.child(itemKey).remove();
                if (!mounted) return;
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Service deleted.'),
                    backgroundColor: Colors.black87,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Delete failed: $e'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // LOGOUT
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail =
        FirebaseAuth.instance.currentUser?.email ?? 'Authenticated User';
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ServiceVault',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: colorScheme.primary.withValues(alpha: 0.08),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: colorScheme.primary,
                  child: const Icon(Icons.person, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Signed in as: $userEmail',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF334155),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          // READ: Realtime Database
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: _servicesRef.onValue,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error loading services: ${snapshot.error}'),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final rawValue = snapshot.data?.snapshot.value;
                if (rawValue == null || rawValue is! Map) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No services available yet',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap + Add Service below to create one.',
                          style: TextStyle(color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  );
                }

                final entries = rawValue.entries.map((e) {
                  final map = e.value is Map
                      ? Map<String, dynamic>.from(e.value as Map)
                      : <String, dynamic>{};
                  return MapEntry(e.key.toString(), map);
                }).toList();

                entries.sort((a, b) {
                  final aTime = (a.value['createdAt'] as num?) ?? 0;
                  final bTime = (b.value['createdAt'] as num?) ?? 0;
                  return bTime.compareTo(aTime);
                });

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final itemKey = entries[index].key;
                    final data = entries[index].value;
                    final title =
                        data['title']?.toString() ?? 'Untitled Service';
                    final description = data['description']?.toString() ?? '';
                    final iconKey = data['icon']?.toString() ?? 'build';
                    final iconMeta = _availableIcons[iconKey] ??
                        (icon: Icons.miscellaneous_services, label: '其他 / Other');

                    return Card(
                      elevation: 1.5,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                iconMeta.icon,
                                color: colorScheme.primary,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    description,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  tooltip: 'Edit',
                                  icon: Icon(
                                    Icons.edit_outlined,
                                    color: colorScheme.primary,
                                  ),
                                  onPressed: () => _showServiceFormDialog(
                                    itemKey: itemKey,
                                    existingData: data,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red.shade600,
                                  ),
                                  onPressed: () =>
                                      _confirmDeleteService(itemKey, title),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showServiceFormDialog(),
        backgroundColor: colorScheme.secondary,
        foregroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Service',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}