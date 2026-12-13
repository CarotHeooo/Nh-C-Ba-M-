import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'services/api_service.dart';

void main() {
  runApp(const NhaCoBaMeApp());
}

class NhaCoBaMeApp extends StatelessWidget {
  const NhaCoBaMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nhà Có Ba Mẹ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _api = ApiService();
  final _userCtrl = TextEditingController(text: 'hbt_box@icloud.com');
  final _passCtrl = TextEditingController(text: 'Zzzz1111');
  String _status = '';
  bool _loading = false;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _status = '';
    });
    try {
      final res = await _api.login(_userCtrl.text.trim(), _passCtrl.text);
      final user = res['user'] as Map<String, dynamic>;
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeShell(
            role: user['role'] as String,
            fullName: user['full_name'] as String,
            api: _api,
          ),
        ),
      );
    } catch (e) {
      setState(() => _status = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.home_rounded, size: 56, color: AppColors.primary),
                  const SizedBox(height: 8),
                  const Text('Nhà Có Ba Mẹ', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 20),
                  TextField(controller: _userCtrl, decoration: const InputDecoration(labelText: 'Email / Tên đăng nhập')),
                  const SizedBox(height: 12),
                  TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu')),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _loading ? null : _submit,
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: Text(_loading ? 'Đang kết nối...' : 'Đăng nhập', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  if (_status.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(_status, style: const TextStyle(color: AppColors.sos)),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final String role;
  final String fullName;
  final ApiService api;
  const HomeShell({super.key, required this.role, required this.fullName, required this.api});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  List<dynamic> _tasks = [];
  List<dynamic> _members = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final t = await widget.api.fetchTasks();
    final m = await widget.api.fetchMembers();
    if (!mounted) return;
    setState(() {
      _tasks = t;
      _members = m;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.fullName} (${widget.role.toUpperCase()})'),
        backgroundColor: Colors.white,
        actions: [IconButton(onPressed: _loadData, icon: const Icon(Icons.refresh))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () async {
              await widget.api.triggerSos('SOS Flutter App', '10.7412', '106.6634', 'TP.HCM');
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi cảnh báo SOS lên Cloudflare D1!')));
            },
            icon: const Icon(Icons.sos, size: 28),
            label: const Text('KHẨN CẤP SOS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            style: FilledButton.styleFrom(backgroundColor: AppColors.sos, padding: const EdgeInsets.symmetric(vertical: 18)),
          ),
          const SizedBox(height: 20),
          Text('Thành viên gia đình (${_members.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navy)),
          const SizedBox(height: 8),
          ..._members.map((m) => Card(
                child: ListTile(
                  title: Text('${m['full_name']} (${m['relation']})'),
                  subtitle: Text('${m['age']} tuổi • SĐT: ${m['phone']}'),
                  trailing: Text((m['role'] as String).toUpperCase()),
                ),
              )),
          const SizedBox(height: 20),
          Text('Lịch & Nhắc thuốc (${_tasks.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.navy)),
          const SizedBox(height: 8),
          ..._tasks.map((t) => Card(
                child: ListTile(
                  title: Text('${t['time_label']} - ${t['title']}'),
                  subtitle: Text(t['note'] ?? ''),
                  trailing: IconButton(
                    icon: Icon(t['done'] == 1 ? Icons.check_circle : Icons.radio_button_unchecked, color: AppColors.primary),
                    onPressed: () async {
                      await widget.api.toggleTask(t['id'] as int);
                      _loadData();
                    },
                  ),
                ),
              )),
        ],
      ),
    );
  }
}