
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PRSocialApp());
}

const Color primaryBlue = Color(0xFF1677FF);
const Color darkBackground = Color(0xFF101827);

class PRSocialApp extends StatelessWidget {
  const PRSocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PR.SOCIAL Assistant',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue),
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;
  int taskCount = 0;
  double earnings = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      taskCount = prefs.getInt('taskCount') ?? 0;
      earnings = prefs.getDouble('earnings') ?? 0;
    });
  }

  Future<void> addTask() async {
    final prefs = await SharedPreferences.getInstance();
    final amountController = TextEditingController();

    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Catat Penghasilan'),
        content: TextField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            hintText: 'Masukkan nominal',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(
                amountController.text.replaceAll(',', '.'),
              );
              if (value != null && value > 0) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (result == null) return;

    taskCount++;
    earnings += result;

    await prefs.setInt('taskCount', taskCount);
    await prefs.setDouble('earnings', earnings);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        taskCount: taskCount,
        earnings: earnings,
        onAdd: addTask,
      ),
      const BrowserPage(),
      HistoryPage(taskCount: taskCount, earnings: earnings),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.language),
            label: 'Browser',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final int taskCount;
  final double earnings;
  final VoidCallback onAdd;

  const DashboardPage({
    super.key,
    required this.taskCount,
    required this.earnings,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'PR.SOCIAL',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: primaryBlue,
          ),
        ),
        const Text(
          'Assistant Dashboard',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: darkBackground,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.rocket_launch, color: Colors.white, size: 35),
              SizedBox(height: 15),
              Text(
                'Selamat Datang!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Kelola aktivitas dan catatan penghasilan PR.SOCIAL '
                'dari satu aplikasi.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: StatisticCard(
                title: 'Catatan',
                value: '$taskCount',
                icon: Icons.task_alt,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatisticCard(
                title: 'Penghasilan',
                value: 'Rp ${earnings.toStringAsFixed(0)}',
                icon: Icons.account_balance_wallet,
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        const Text(
          'Menu Utama',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: const Icon(Icons.add_task, color: primaryBlue),
          title: const Text('Catat aktivitas'),
          subtitle: const Text('Tambahkan catatan penghasilan manual'),
          trailing: const Icon(Icons.chevron_right),
          onTap: onAdd,
        ),
      ],
    );
  }
}

class StatisticCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatisticCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryBlue, size: 27),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
        ],
      ),
    );
  }
}

class BrowserPage extends StatefulWidget {
  const BrowserPage({super.key});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  late final WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
        ),
      )
      ..loadRequest(
        Uri.parse('https://pr.social/?ref=babe4c1c'),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'PR.SOCIAL Browser',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => controller.reload(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        if (isLoading) const LinearProgressIndicator(),
        Expanded(child: WebViewWidget(controller: controller)),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () async {
                  if (await controller.canGoBack()) {
                    controller.goBack();
                  }
                },
                icon: const Icon(Icons.arrow_back),
              ),
              IconButton(
                onPressed: () async {
                  if (await controller.canGoForward()) {
                    controller.goForward();
                  }
                },
                icon: const Icon(Icons.arrow_forward),
              ),
              IconButton(
                onPressed: () => controller.reload(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class HistoryPage extends StatelessWidget {
  final int taskCount;
  final double earnings;

  const HistoryPage({
    super.key,
    required this.taskCount,
    required this.earnings,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat Aktivitas',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.task_alt, color: primaryBlue),
              title: const Text('Total catatan aktivitas'),
              trailing: Text('$taskCount'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: primaryBlue,
              ),
              title: const Text('Total penghasilan dicatat'),
              trailing: Text('Rp ${earnings.toStringAsFixed(0)}'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Data ini merupakan rekap manual, bukan riwayat transaksi '
            'resmi dari PR.SOCIAL.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Pengaturan',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('Tentang aplikasi'),
          subtitle: Text('PR.SOCIAL Assistant'),
        ),
        const ListTile(
          leading: Icon(Icons.security),
          title: Text('Privasi'),
          subtitle: Text('Data catatan disimpan secara lokal di perangkat.'),
        ),
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('Website'),
          subtitle: Text('https://pr.social'),
        ),
      ],
    );
  }
}
