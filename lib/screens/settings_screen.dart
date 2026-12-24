import 'package:material_ui/material_ui.dart';

import 'garage_screen.dart';
import 'maintenance_type_screen.dart';

/// 設定分頁：整合車庫管理與保養項目週期設定
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.directions_car_outlined),
                  title: const Text('車庫管理'),
                  subtitle: const Text('新增、編輯車輛資料與設定預設愛車'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GarageScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_outlined),
                  title: const Text('保養項目與週期管理'),
                  subtitle: const Text('自訂汽機車保養系統分類、建議里程與月數'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MaintenanceTypeScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}