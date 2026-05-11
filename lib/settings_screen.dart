import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool voiceEnabled = true; // 👈 Add this to fix the error

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Enable voice responses"),
            value: voiceEnabled,
            onChanged: (bool value) {
              setState(() {
                voiceEnabled = value;
              });

              // TODO: Save this to persistent storage (Hive/SharedPrefs) if needed
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Export Data"),
            onTap: () {
              // TODO: Hook into export service
            },
          ),
          ListTile(
            title: const Text("Delete All Data"),
            onTap: () {
              // TODO: Hook into delete confirmation
            },
          ),
        ],
      ),
    );
  }
}
