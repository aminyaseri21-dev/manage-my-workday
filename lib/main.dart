import 'package:flutter/material.dart';

void main() {
  runApp(const KarshomarApp());
}

String toPersianDigits(String input) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  for (int i = 0; i < english.length; i++) {
    input = input.replaceAll(english[i], persian[i]);
  }
  return input;
}

class KarshomarApp extends StatefulWidget {
  const KarshomarApp({super.key});

  @override
  State<KarshomarApp> createState() => _KarshomarAppState();
}

class _KarshomarAppState extends State<KarshomarApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double dailyWage = 1400000; // ریال/تومان قابل تغییر
  int dailyHours = 8;

  void updateTheme(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void updateWage(double newWage) {
    setState(() => dailyWage = newWage);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'کارشمار',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF2F6FC),
        primaryColor: const Color(0xFF0F2D69),
        fontFamily: 'Tahoma',
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1528),
        primaryColor: const Color(0xFF1A3B7A),
        fontFamily: 'Tahoma',
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: MainShell(
        themeMode: _themeMode,
        onThemeChanged: updateTheme,
        dailyWage: dailyWage,
        dailyHours: dailyHours,
        onWageChanged: updateWage,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final double dailyWage;
  final int dailyHours;
  final ValueChanged<double> onWageChanged;

  const MainShell({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.dailyWage,
    required this.dailyHours,
    required this.onWageChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // وضعیت روزهای ماه (1 تا 30): 'work', 'absent', 'leave', 'holiday'
  final Map<int, String> _dayStatuses = {
    1: 'absent',
    2: 'holiday',
    3: 'work',
    4: 'work',
    5: 'work',
    6: 'leave',
    7: 'work',
    8: 'work',
    9: 'work',
    10: 'work',
    11: 'work',
    12: 'work',
    13: 'absent',
    14: 'work',
    15: 'work',
    16: 'work',
    17: 'work',
    18: 'work',
    19: 'leave',
    20: 'holiday',
    21: 'work',
    22: 'work',
    23: 'work',
    24: 'work',
    25: 'work',
    26: 'work',
    27: 'work',
    28: 'work',
    29: 'work',
    30: 'work',
  };

  int _selectedDay = 7;

  int get workDaysCount =>
      _dayStatuses.values.where((s) => s == 'work').length;
  int get absentCount =>
      _dayStatuses.values.where((s) => s == 'absent').length;
  int get leaveCount =>
      _dayStatuses.values.where((s) => s == 'leave').length;

  void _setDayStatus(int day, String status) {
    setState(() {
      _dayStatuses[day] = status;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('وضعیت روز ثبت و آمار به‌روزرسانی شد'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        dayStatuses: _dayStatuses,
        selectedDay: _selectedDay,
        workDaysCount: workDaysCount,
        absentCount: absentCount,
        leaveCount: leaveCount,
        onSelectDay: (d) => setState(() => _selectedDay = d),
        onSetStatus: _setDayStatus,
      ),
      const ReportsPlaceholderScreen(title: 'گزارش‌ها'),
      SalarySettingsScreen(
        dailyWage: widget.dailyWage,
        dailyHours: widget.dailyHours,
        onWageChanged: widget.onWageChanged,
      ),
      AppSettingsScreen(
        themeMode: widget.themeMode,
        onThemeChanged: widget.onThemeChanged,
        onOpenSalary: () => setState(() => _currentIndex = 2),
      ),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCE8FF),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'گزارش‌ها',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'حقوق ماهانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'خانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            label: 'تنظیمات',
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final Map<int, String> dayStatuses;
  final int selectedDay;
  final int workDaysCount;
  final int absentCount;
  final int leaveCount;
  final ValueChanged<int> onSelectDay;
  final void Function(int day, String status) onSetStatus;

  const HomeScreen({
    super.key,
    required this.dayStatuses,
    required this.selectedDay,
    required this.workDaysCount,
    required this.absentCount,
    required this.leaveCount,
    required this.onSelectDay,
    required this.onSetStatus,
  });

  @override
  Widget build(BuildContext context) {
    final currentStatus = dayStatuses[selectedDay] ?? 'work';
    String statusLabel = 'روز کاری';
    if (currentStatus == 'absent') statusLabel = 'غیبت';
    if (currentStatus == 'leave') statusLabel = 'مرخصی';
    if (currentStatus == 'holiday') statusLabel = 'تعطیل';

    return Column(
      children: [
        // هدر آبی تیره
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A2152), Color(0xFF163B82)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.settings_outlined, color: Colors.white),
                  Column(
                    children: const [
                      Text(
                        'کارشمار',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'مدیریت روزهای کاری من',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                  const Icon(Icons.calendar_month_outlined, color: Colors.white),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Icon(Icons.chevron_right, color: Colors.white),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'آذر ۱۴۰۵',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.chevron_left, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),

        // بدنه اسکرول‌شونده
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // 3 کارت خلاصه
                Row(
                  children: [
                    _buildSummaryCard(
                      color: const Color(0xFFD9F7E8),
                      iconColor: const Color(0xFF199B63),
                      icon: Icons.check_circle,
                      title: 'روز کاری',
                      value: toPersianDigits(workDaysCount.toString()),
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      color: const Color(0xFFFFE0E0),
                      iconColor: const Color(0xFFD63031),
                      icon: Icons.cancel,
                      title: 'غیبت',
                      value: toPersianDigits(absentCount.toString()),
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      color: const Color(0xFFFFF1D6),
                      iconColor: const Color(0xFFD68A00),
                      icon: Icons.beach_access,
                      title: 'مرخصی',
                      value: toPersianDigits(leaveCount.toString()),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // کارت تقویم
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'تقویم کاری',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F2D69),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // راهنمای رنگ‌ها
                      Wrap(
                        spacing: 12,
                        children: [
                          _legendDot('روز کاری', const Color(0xFF4CD98B)),
                          _legendDot('غیبت', const Color(0xFFE74C3C)),
                          _legendDot('مرخصی', const Color(0xFFF5A623)),
                          _legendDot('تعطیل', const Color(0xFF6C5CE7)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // روزهای هفته
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
                            .map((d) => Text(
                                  d,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54,
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      // گرید 30 روزه (5 ردیف 7 تایی)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 30,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 6,
                          childAspectRatio: 0.9,
                        ),
                        itemBuilder: (context, index) {
                          final day = index + 1;
                          final status = dayStatuses[day] ?? 'work';
                          final isSelected = day == selectedDay;

                          Color bg = const Color(0xFFD9F7E8);
                          Color fg = const Color(0xFF0F2D69);

                          if (status == 'absent') {
                            bg = const Color(0xFFFFE0E0);
                            fg = const Color(0xFFD63031);
                          } else if (status == 'leave') {
                            bg = const Color(0xFFFFF1D6);
                            fg = const Color(0xFFD68A00);
                          } else if (status == 'holiday') {
                            bg = const Color(0xFFEDE9FE);
                            fg = const Color(0xFF6C5CE7);
                          }

                          if (isSelected) {
                            bg = const Color(0xFF0F2D69);
                            fg = Colors.white;
                          }

                          return GestureDetector(
                            onTap: () => onSelectDay(day),
                            child: Container(
                              decoration: BoxDecoration(
                                color: bg,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                toPersianDigits(day.toString()),
                                style: TextStyle(
                                  color: fg,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // کارت ثبت وضعیت روز
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ثبت وضعیت روز ${toPersianDigits(selectedDay.toString())} آذر',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const Icon(Icons.calendar_today,
                              size: 18, color: Color(0xFF0F2D69)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: Color(0xFF199B63), size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'وضعیت فعلی: $statusLabel',
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _statusBtn(
                              label: 'تعطیل',
                              color: const Color(0xFFF5A623),
                              icon: Icons.beach_access,
                              onTap: () => onSetStatus(selectedDay, 'holiday'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statusBtn(
                              label: 'روز کامل',
                              color: const Color(0xFF199B63),
                              icon: Icons.check,
                              onTap: () => onSetStatus(selectedDay, 'work'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _statusBtn(
                              label: 'غیبت',
                              color: const Color(0xFFD63031),
                              icon: Icons.close,
                              onTap: () => onSetStatus(selectedDay, 'absent'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statusBtn(
                              label: 'ثبت ساعت',
                              color: const Color(0xFF0F2D69),
                              icon: Icons.access_time,
                              onTap: () => onSetStatus(selectedDay, 'work'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required Color color,
    required Color iconColor,
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }

  Widget _statusBtn({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 0,
      ),
    );
  }
}

class SalarySettingsScreen extends StatelessWidget {
  final double dailyWage;
  final int dailyHours;
  final ValueChanged<double> onWageChanged;

  const SalarySettingsScreen({
    super.key,
    required this.dailyWage,
    required this.dailyHours,
    required this.onWageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hourlyWage = dailyWage / dailyHours;

    return Column(
      children: [
        // هدر
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A2152), Color(0xFF163B82)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.arrow_back_ios, color: Colors.white),
              Text(
                'تنظیمات حقوق',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.account_balance_wallet, color: Colors.white),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // کارت مبلغ دستمزد
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCE8FF),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'مبلغ دستمزد یک روز کاری',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F2D69),
                            ),
                          ),
                          const Icon(Icons.money_bag, color: Color(0xFF0F2D69)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _editWageDialog(context),
                            icon: const Icon(Icons.edit,
                                color: Color(0xFF0F2D69)),
                          ),
                          Row(
                            children: [
                              Text(
                                toPersianDigits(dailyWage.toInt().toString()),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F2D69),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'تومان',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF0F2D69),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.access_time, color: Color(0xFF0F2D69)),
                          Text(
                            'دستمزد هر ساعت: ${toPersianDigits(hourlyWage.toInt().toString())} تومان',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F2D69),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // کارت جزئیات محاسبه
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'جزئیات محاسبه',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Icon(Icons.calculate, color: Color(0xFF0F2D69)),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('نرخ اضافه‌کاری:'),
                          Text(
                            'برابر نرخ عادی هر ساعت',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('ساعت کاری روزانه:'),
                          Text(
                            '${toPersianDigits(dailyHours.toString())} ساعت',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // دکمه ذخیره
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تنظیمات با موفقیت ذخیره شد')),
                      );
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text(
                      'ذخیره تنظیمات',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F2D69),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // نکات مهم
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'نکات مهم',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Icon(Icons.lightbulb, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _noteItem('مبلغ دستمزد روزانه بر اساس ۸ ساعت محاسبه می‌شود.'),
                      _noteItem('ساعات اضافه‌کاری با نرخ مصوب محاسبه خواهد شد.'),
                      _noteItem('تنظیمات حقوق در گزارش‌ها اعمال می‌شود.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _noteItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF1976D2), size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  void _editWageDialog(BuildContext context) {
    final controller = TextEditingController(text: dailyWage.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ویرایش دستمزد روزانه'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'تومان'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null && val > 0) {
                onWageChanged(val);
              }
              Navigator.pop(ctx);
            },
            child: const Text('ثبت'),
          ),
        ],
      ),
    );
  }
}

class AppSettingsScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onOpenSalary;

  const AppSettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.onOpenSalary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A2152), Color(0xFF163B82)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.arrow_back_ios, color: Colors.white),
              Text(
                'تنظیمات برنامه',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.tune, color: Colors.white),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ظاهر برنامه
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'ظاهر برنامه',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Icon(Icons.palette, color: Color(0xFF0F2D69)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _themeTile(
                        title: 'پیروی از تنظیمات دستگاه',
                        icon: Icons.brightness_auto,
                        value: ThemeMode.system,
                      ),
                      _themeTile(
                        title: 'روشن',
                        icon: Icons.wb_sunny,
                        value: ThemeMode.light,
                      ),
                      _themeTile(
                        title: 'تاریک',
                        icon: Icons.nightlight_round,
                        value: ThemeMode.dark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // تنظیمات حقوق
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'تنظیمات حقوق',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Icon(Icons.money_bag, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'تعیین دستمزد روزانه و مشاهده نرخ ساعتی.',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: onOpenSalary,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F6FC),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'مدیریت دستمزد',
                                style: TextStyle(
                                  color: Color(0xFF0F2D69),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Icon(Icons.chevron_left, color: Color(0xFF0F2D69)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // درباره کارشمار
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: const [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'درباره کارشمار',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Icon(Icons.info, color: Color(0xFF0F2D69)),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text('مدیریت روزهای کاری من'),
                      Text(
                        'نسخه ۱.۰.۰',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _themeTile({
    required String title,
    required IconData icon,
    required ThemeMode value,
  }) {
    return RadioListTile<ThemeMode>(
      value: value,
      groupValue: themeMode,
      onChanged: (v) {
        if (v != null) onThemeChanged(v);
      },
      title: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(title),
        ],
      ),
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }
}

class ReportsPlaceholderScreen extends StatelessWidget {
  final String title;
  const ReportsPlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}
