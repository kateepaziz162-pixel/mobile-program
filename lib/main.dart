import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:biometric_storage/biometric_storage.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart';

void main() {
  runApp(MyWalletApp());
}

class MyWalletApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'محفظتي المالية',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Cairo', // خط عربي
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF2C3E50),
          foregroundColor: Colors.white,
        ),
      ),
      home: LoginPage(),
      routes: {
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/dashboard': (context) => DashboardPage(),
        '/transactions': (context) => TransactionsPage(),
        '/profile': (context) => ProfilePage(),
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تسجيل الدخول'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 40),
              Icon(Icons.account_balance_wallet, size: 80, color: Color(0xFF2C3E50)),
              SizedBox(height: 20),
              Text(
                'محفظتي المالية',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 40),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'اسم المستخدم',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال اسم المستخدم';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور',
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: _obscurePassword,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى إدخال كلمة المرور';
                        }
                        if (value.length < 6) {
                          return 'كلمة المرور يجب أن تكون على الأقل 6 أحرف';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        child: _isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text('تسجيل الدخول', style: TextStyle(fontSize: 18)),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterPage()));
                      },
                      child: Text('ليس لديك حساب؟ سجل الآن'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // محاكاة عملية تسجيل الدخول
      Future.delayed(Duration(seconds: 2), () {
        setState(() {
          _isLoading = false;
        });
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DashboardPage()));
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  double _balance = 12500.75;

  final List<Widget> _pages = [
    HomeTab(),
    TransactionsTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('محفظتي المالية'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {},
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'المعاملات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'الملف الشخصي',
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // بطاقة الرصيد
          Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'الرصيد الحالي',
                  style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                ),
                SizedBox(height: 10),
                Text(
                  '12,500.75 ر.س',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.arrow_upward),
                      label: Text('إرسال'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF3498DB),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.arrow_downward),
                      label: Text('استقبال'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF2ECC71),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
        // الإجراءات السريعة
        Text(
          'الإجراءات السريعة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          children: [
            _buildActionButton(Icons.mobile_friendly, 'شحن رصيد'),
            _buildActionButton(Icons.receipt, 'دفع فاتورة'),
            _buildActionButton(Icons.swap_horiz, 'تحويل'),
            _buildActionButton(Icons.qr_code, 'مسح QR'),
            _buildActionButton(Icons.history, 'السجل'),
            _buildActionButton(Icons.settings, 'الإعدادات'),
          ],
        ),
        SizedBox(height: 20),
        // آخر المعاملات
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر المعاملات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionsPage()));
              },
              child: Text('عرض الكل'),
            ),
          ],
<<<<<<< Updated upstream
=======
        ),
            SizedBox(height: 10),
            // قائمة المعاملات
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: 5,
              separatorBuilder: (context, index) => Divider(),
              itemBuilder: (context, index) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: index % 2 == 0 ? Color(0xFFE74C3C) : Color(0xFF2ECC71),
                    child: Icon(
                      index % 2 == 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(index % 2 == 0 ? 'تحويل إلى أحمد' : 'تحويل من محمد'),
                  subtitle: Text('2023-12-0${index + 1}'),
                  trailing: Text(
                    index % 2 == 0 ? '-500.00 ر.س' : '+1,200.00 ر.س',
                    style: TextStyle(
                      color: index % 2 == 0 ? Color(0xFFE74C3C) : Color(0xFF2ECC71),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Color(0xFF2C3E50).withOpacity(0.1),
          child: Icon(icon, color: Color(0xFF2C3E50)),
        ),
        SizedBox(height: 5),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}

class TransactionsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('سجل المعاملات'),
              background: Container(color: Color(0xFF2C3E50)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'ابحث في المعاملات',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(child: Text('جميع المعاملات')),
                      PopupMenuItem(child: Text('الإيداعات')),
                      PopupMenuItem(child: Text('السحوبات')),
                    ],
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(Icons.filter_list),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: index % 3 == 0
                          ? Color(0xFF3498DB)
                          : index % 3 == 1
                          ? Color(0xFF2ECC71)
                          : Color(0xFFE74C3C),
                      child: Icon(
                        index % 3 == 0
                            ? Icons.phone_iphone
                            : index % 3 == 1
                            ? Icons.electric_bolt
                            : Icons.shopping_cart,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      index % 3 == 0
                          ? 'شحن رصيد'
                          : index % 3 == 1
                          ? 'دفع فاتورة الكهرباء'
                          : 'شراء من المتجر',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('2023-12-${10 - index}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          index % 3 == 0
                              ? '-50.00 ر.س'
                              : index % 3 == 1
                              ? '-230.00 ر.س'
                              : '-85.50 ر.س',
                          style: TextStyle(
                            color: Color(0xFFE74C3C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          index % 3 == 0
                              ? 'نجحت'
                              : index % 3 == 1
                              ? 'قيد الانتظار'
                              : 'نجحت',
                          style: TextStyle(
                            color: index % 3 == 1 ? Colors.orange : Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // صورة الملف الشخصي
          CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFF2C3E50),
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          SizedBox(height: 16),
          Text(
            'أحمد محمد',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            'ahmed@example.com',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          SizedBox(height: 30),
          // معلومات الحساب
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person_outline, color: Color(0xFF2C3E50)),
                  title: Text('المعلومات الشخصية'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.security, color: Color(0xFF2C3E50)),
                  title: Text('الأمان'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.credit_card, color: Color(0xFF2C3E50)),
                  title: Text('البطاقات المصرفية'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.history, color: Color(0xFF2C3E50)),
                  title: Text('سجل المعاملات'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionsPage()));
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          // إعدادات إضافية
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.notifications, color: Color(0xFF2C3E50)),
                  title: Text('الإشعارات'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.language, color: Color(0xFF2C3E50)),
                  title: Text('اللغة'),
                  trailing: Text('العربية', style: TextStyle(color: Colors.grey)),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.help, color: Color(0xFF2C3E50)),
                  title: Text('المساعدة والدعم'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.info, color: Color(0xFF2C3E50)),
                  title: Text('عن التطبيق'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          // زر تسجيل الخروج
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
              },
              child: Text('تسجيل الخروج'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFE74C3C),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class TransactionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('سجل المعاملات'),
        centerTitle: true,
      ),
      body: TransactionsTab(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الملف الشخصي'),
        centerTitle: true,
      ),
      body: ProfileTab(),
    );
  }
}


class HomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // بطاقة الرصيد
          Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'الرصيد الحالي',
                  style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                ),
                SizedBox(height: 10),
                Text(
                  '12,500.75 ر.س',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.arrow_upward),
                      label: Text('إرسال'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF3498DB),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.arrow_downward),
                      label: Text('استقبال'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF2ECC71),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20),
        // الإجراءات السريعة
        Text(
          'الإجراءات السريعة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          children: [
            _buildActionButton(Icons.mobile_friendly, 'شحن رصيد'),
            _buildActionButton(Icons.receipt, 'دفع فاتورة'),
            _buildActionButton(Icons.swap_horiz, 'تحويل'),
            _buildActionButton(Icons.qr_code, 'مسح QR'),
            _buildActionButton(Icons.history, 'السجل'),
            _buildActionButton(Icons.settings, 'الإعدادات'),




          ],
        ),
        SizedBox(height: 20),
        // آخر المعاملات
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر المعاملات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionsPage()));
              },
              child: Text('عرض الكل'),
            ),
          ],
        ),
            SizedBox(height: 10),
            // قائمة المعاملات
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: 5,
              separatorBuilder: (context, index) => Divider(),
              itemBuilder: (context, index) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: index % 2 == 0 ? Color(0xFFE74C3C) : Color(0xFF2ECC71),
                    child: Icon(
                      index % 2 == 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(index % 2 == 0 ? 'تحويل إلى أحمد' : 'تحويل من محمد'),
                  subtitle: Text('2023-12-0${index + 1}'),
                  trailing: Text(
                    index % 2 == 0 ? '-500.00 ر.س' : '+1,200.00 ر.س',
                    style: TextStyle(
                      color: index % 2 == 0 ? Color(0xFFE74C3C) : Color(0xFF2ECC71),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: Color(0xFF2C3E50).withOpacity(0.1),
          child: Icon(icon, color: Color(0xFF2C3E50)),
        ),
        SizedBox(height: 5),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}

class TransactionsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('سجل المعاملات'),
              background: Container(color: Color(0xFF2C3E50)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'ابحث في المعاملات',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(child: Text('جميع المعاملات')),
                      PopupMenuItem(child: Text('الإيداعات')),
                      PopupMenuItem(child: Text('السحوبات')),
                    ],
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(Icons.filter_list),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: index % 3 == 0
                          ? Color(0xFF3498DB)
                          : index % 3 == 1
                          ? Color(0xFF2ECC71)
                          : Color(0xFFE74C3C),
                      child: Icon(
                        index % 3 == 0
                            ? Icons.phone_iphone
                            : index % 3 == 1
                            ? Icons.electric_bolt
                            : Icons.shopping_cart,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      index % 3 == 0
                          ? 'شحن رصيد'
                          : index % 3 == 1
                          ? 'دفع فاتورة الكهرباء'
                          : 'شراء من المتجر',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('2023-12-${10 - index}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          index % 3 == 0
                              ? '-50.00 ر.س'
                              : index % 3 == 1
                              ? '-230.00 ر.س'
                              : '-85.50 ر.س',
                          style: TextStyle(
                            color: Color(0xFFE74C3C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          index % 3 == 0
                              ? 'نجحت'
                              : index % 3 == 1
                              ? 'قيد الانتظار'
                              : 'نجحت',
                          style: TextStyle(
                            color: index % 3 == 1 ? Colors.orange : Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // صورة الملف الشخصي
          CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFF2C3E50),
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          SizedBox(height: 16),
          Text(
            'أحمد محمد',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            'ahmed@example.com',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          SizedBox(height: 30),
          // معلومات الحساب
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person_outline, color: Color(0xFF2C3E50)),
                  title: Text('المعلومات الشخصية'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.security, color: Color(0xFF2C3E50)),
                  title: Text('الأمان'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.credit_card, color: Color(0xFF2C3E50)),
                  title: Text('البطاقات المصرفية'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.history, color: Color(0xFF2C3E50)),
                  title: Text('سجل المعاملات'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => TransactionsPage()));
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          // إعدادات إضافية
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.notifications, color: Color(0xFF2C3E50)),
                  title: Text('الإشعارات'),
                  trailing: Switch(value: true, onChanged: (value) {}),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.language, color: Color(0xFF2C3E50)),
                  title: Text('اللغة'),
                  trailing: Text('العربية', style: TextStyle(color: Colors.grey)),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.help, color: Color(0xFF2C3E50)),
                  title: Text('المساعدة والدعم'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.info, color: Color(0xFF2C3E50)),
                  title: Text('عن التطبيق'),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {},
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          // زر تسجيل الخروج
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
              },
              child: Text('تسجيل الخروج'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFE74C3C),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class TransactionsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('سجل المعاملات'),
        centerTitle: true,
      ),
      body: TransactionsTab(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الملف الشخصي'),
        centerTitle: true,
      ),
      body: ProfileTab(),
    );
  }
}





