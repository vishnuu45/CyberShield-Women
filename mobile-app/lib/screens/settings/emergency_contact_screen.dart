import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EmergencyContact {
  final String name;
  final String phone;

  EmergencyContact({required this.name, required this.phone});

  Map<String, String> toJson() => {'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(name: json['name'] ?? '', phone: json['phone'] ?? '');
}

class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});
  @override
  State<EmergencyContactScreen> createState() => _EmergencyContactScreenState();
}

class _EmergencyContactScreenState extends State<EmergencyContactScreen> {
  final _storage = const FlutterSecureStorage();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  static const _contactsKey = 'emergency_contacts_list';

  List<EmergencyContact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final raw = await _storage.read(key: _contactsKey);
    if (raw != null && raw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(raw);
      setState(() {
        _contacts = decoded.map((e) => EmergencyContact.fromJson(e)).toList();
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveContactsList() async {
    final encoded = jsonEncode(_contacts.map((c) => c.toJson()).toList());
    await _storage.write(key: _contactsKey, value: encoded);

    // Keep the first contact mirrored to the simple key SOS reads from,
    // so the existing SOS-sharing feature keeps working unchanged.
    if (_contacts.isNotEmpty) {
      await _storage.write(
        key: 'emergency_contact_phone',
        value: _contacts.first.phone,
      );
      await _storage.write(
        key: 'emergency_contact_name',
        value: _contacts.first.name,
      );
    } else {
      await _storage.delete(key: 'emergency_contact_phone');
      await _storage.delete(key: 'emergency_contact_name');
    }
  }

  Future<void> _addContact() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both name and phone number.'),
        ),
      );
      return;
    }

    setState(() {
      _contacts.add(EmergencyContact(name: name, phone: phone));
      _nameController.clear();
      _phoneController.clear();
    });

    await _saveContactsList();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name added as emergency contact.')),
      );
    }
  }

  Future<void> _deleteContact(int index) async {
    final removed = _contacts[index];
    setState(() {
      _contacts.removeAt(index);
    });
    await _saveContactsList();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${removed.name} removed.')));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'When SOS is activated, your phone\'s SMS app will open with your '
                      'live location pre-filled, addressed to your first saved contact.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Contact Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      hintText: 'e.g. 9876543210',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: _addContact,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Contact'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Saved Contacts (${_contacts.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _contacts.isEmpty
                        ? const Center(
                            child: Text(
                              'No emergency contacts saved yet.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _contacts.length,
                            itemBuilder: (context, index) {
                              final contact = _contacts[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: index == 0
                                        ? Colors.red.withValues(alpha: 0.15)
                                        : Colors.grey.withValues(alpha: 0.15),
                                    child: Icon(
                                      Icons.person,
                                      color: index == 0
                                          ? Colors.red
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                  title: Text(contact.name),
                                  subtitle: Text(contact.phone),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (index == 0)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 8),
                                          child: Chip(
                                            label: Text(
                                              'Primary',
                                              style: TextStyle(fontSize: 10),
                                            ),
                                            padding: EdgeInsets.zero,
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () => _deleteContact(index),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
