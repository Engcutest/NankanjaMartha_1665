import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});
  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  String _businessType = 'Retail Store';
  int _themeIndex = 0;
  late final TextEditingController _nameController;
  final _themes = [
    Colors.purple,
    Colors.blue,
    Colors.green,
    Colors.amber,
    Colors.orange,
    Colors.pink,
  ];

  @override
  void initState() {
    super.initState();
    final store = Store.instance;
    _businessType = store.businessType;
    _nameController = TextEditingController(text: store.businessName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Business Name'),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(hintText: 'Enter business name'),
          ),
          const SizedBox(height: 16),
          const Text('Business Type'),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _businessType,
            decoration: const InputDecoration(),
            items: [
              'Retail Store',
              'Restaurant',
              'Pharmacy',
              'Supermarket',
            ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) {
              if (v != null) setState(() => _businessType = v);
            },
          ),
          const SizedBox(height: 16),
          const Text('Logo'),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: const Icon(Icons.add_photo_alternate_outlined),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Change',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Theme Color'),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_themes.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => setState(() => _themeIndex = i),
                  child: CircleAvatar(
                    radius: _themeIndex == i ? 18 : 14,
                    backgroundColor: _themes[i],
                    child: _themeIndex == i
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              final name = _nameController.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Business name is required')),
                );
                return;
              }
              Store.instance.updateBusinessProfile(
                name: name,
                type: _businessType,
              );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
