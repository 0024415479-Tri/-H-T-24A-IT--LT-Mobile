import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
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
  int _index = 0;

  final List<Widget> _pages = const [
    TravelTabs(),
    UserForm(),
    Center(child: Icon(Icons.camera_alt, size: 120)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Phạm Ngọc Trí')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Phạm Ngọc Trí'),
              accountEmail: Text('0024415479@student.dthu.edu.vn'),
              currentAccountPicture: CircleAvatar(child: Text('T')),
            ),
            ListTile(
              leading: const Icon(Icons.inbox),
              title: const Text('Hộp thư'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.mail),
              title: const Text('Chính'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Mạng xã hội'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer),
              title: const Text('Khuyến mãi'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Tìm kiếm'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Chụp ảnh'),
        ],
      ),
    );
  }
}

class TravelTabs extends StatelessWidget {
  const TravelTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_car)),
              Tab(icon: Icon(Icons.directions_transit)),
              Tab(icon: Icon(Icons.directions_bike)),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Center(child: Icon(Icons.directions_car, size: 150)),
                Center(child: Icon(Icons.directions_transit, size: 150)),
                Center(child: Icon(Icons.directions_bike, size: 150)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UserForm extends StatefulWidget {
  const UserForm({super.key});

  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  String? _gender;
  double _age = 0;

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().length <= 3) {
      return 'Phải nhập trên 3 ký tự';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      _dateController.text = '${date.day}/${date.month}/${date.year}';
    }
  }

  void _submit() {
    final valid = _formKey.currentState!.validate();
    if (_gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn giới tính')),
      );
      return;
    }
    if (!valid) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chúc mừng'),
        content: const Text('Bạn đã gửi thông tin thành công!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    _formKey.currentState!.reset();
    _dateController.clear();
    setState(() {
      _gender = null;
      _age = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Họ'),
                    validator: _validateName,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Tên'),
                    validator: _validateName,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Giới tính'),
            RadioGroup<String>(
              groupValue: _gender,
              onChanged: (value) => setState(() => _gender = value),
              child: const Row(
                children: [
                  Radio<String>(value: 'Nam'),
                  Text('Nam'),
                  Radio<String>(value: 'Nữ'),
                  Text('Nữ'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Tuổi: ${_age.round()}'),
            Slider(
              value: _age,
              min: 0,
              max: 100,
              divisions: 100,
              label: '${_age.round()}',
              onChanged: (value) => setState(() => _age = value),
            ),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pickDate,
                ),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Vui lòng chọn ngày sinh' : null,
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Gửi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
