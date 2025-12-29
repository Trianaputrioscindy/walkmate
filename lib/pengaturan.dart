import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/laporan.dart';
import 'package:myapp/navigation_provider.dart';
import 'package:myapp/notification_service.dart';
import 'package:myapp/tambah_widget.dart';
import 'package:myapp/user_profile_provider.dart';
import 'package:provider/provider.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  PengaturanPageState createState() => PengaturanPageState();
}

class PengaturanPageState extends State<PengaturanPage> {
  @override
  Widget build(BuildContext context) {
    final navigationProvider =
        Provider.of<NavigationProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: const Color(0xFF2196F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // By setting the index to 1, we navigate back to the Beranda page.
            navigationProvider.setIndex(1);
          },
        ),
        title: const Text('Pengaturan', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        children: [
          SettingsItem(Icons.widgets, 'Tambah Widget', onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TambahWidgetPage()),
            );
          }),
          const TargetSettingItem(),
          const NotificationSettingItem(),
          SettingsItem(Icons.notifications_active, 'Kirim Notifikasi Tes', onTap: () {
            NotificationService.showNotification(
              id: 0,
              title: 'Tes Notifikasi',
              body: 'Ini adalah notifikasi tes dari WalkMate.',
            );
          }),
          SettingsItem(Icons.history, 'Laporan aktivitas', onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const LaporanPage(steps: '0')),
            );
          }),
          const SizedBox(height: 150),
          const LogoutButton(),
        ],
      ),
    );
  }
}

class TargetSettingItem extends StatefulWidget {
  const TargetSettingItem({super.key});

  @override
  TargetSettingItemState createState() => TargetSettingItemState();
}

class TargetSettingItemState extends State<TargetSettingItem> {
  int _selectedTarget = 2000;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.track_changes, color: Colors.white),
      title:
          const Text('Tambahkan target', style: TextStyle(color: Colors.white)),
      trailing: DropdownButton<int>(
        value: _selectedTarget,
        dropdownColor: const Color(0xFF2196F3),
        style: const TextStyle(color: Colors.white),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
        onChanged: (int? newValue) {
          setState(() {
            _selectedTarget = newValue!;
          });
        },
        items: <int>[2000, 3000, 4000, 5000, 10000]
            .map<DropdownMenuItem<int>>((int value) {
          return DropdownMenuItem<int>(
            value: value,
            child: Text(value.toString()),
          );
        }).toList(),
      ),
    );
  }
}

class NotificationSettingItem extends StatefulWidget {
  const NotificationSettingItem({super.key});

  @override
  NotificationSettingItemState createState() => NotificationSettingItemState();
}

class NotificationSettingItemState extends State<NotificationSettingItem> {
  bool _isNotificationEnabled = true;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.notifications, color: Colors.white),
      title: const Text('Notifikasi', style: TextStyle(color: Colors.white)),
      trailing: Switch(
        value: _isNotificationEnabled,
        onChanged: (bool value) {
          setState(() {
            _isNotificationEnabled = value;
          });
        },
        activeThumbColor: Colors.white,
        activeTrackColor: Colors.lightBlueAccent,
      ),
    );
  }
}

class SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const SettingsItem(this.icon, this.title, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }
}

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextButton(
        onPressed: () {
          Provider.of<UserProfileProvider>(context, listen: false).logout();
          context.go('/login');
        },
        child: const Text(
          'Logout',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }
}
