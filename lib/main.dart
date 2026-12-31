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

const List<String> kPersianMonths = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

int daysInPersianMonth(int year, int month) {
  if (month <= 6) return 31;
  if (month <= 11) return 30;
  return 29; // اسفند
}

class KarshomarApp extends StatefulWidget {
  const KarshomarApp({super.key});

  @override
  State<KarshomarApp> createState() => _KarshomarAppState();
}

class _KarshomarAppState extends State<KarshomarApp> {
  ThemeMode _themeMode = ThemeMode.light;
  double dailyWage = 1400000;
  int dailyHours = 8;

  void updateTheme(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  void updateWage(double newWage, int newHours) {
    setState(() {
      dailyWage = newWage;
      dailyHours = newHours;
    });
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F2D69),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1528),
        primaryColor: const Color(0xFF1A3B7A),
        fontFamily: 'Tahoma',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A3B7A),
          brightness: Brightness.dark,
        ),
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
  final void Function(double wage, int hours) onWageChanged;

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
  int _currentIndex = 0; // خانه به صورت پیش‌فرض

  int _selectedYear = 1405;
  int _selectedMonth = 9; // آذر
  int _selectedDay = 2;

  // کلید: "سال-ماه-روز" -> مقدار: work / absent / leave / holiday
  final Map<String, String> _dayStatuses = {};

  @override
  void initState() {
    super.initState();
    _seedInitialData();
  }

  void _seedInitialData() {
    // داده نمونه برای آذر ۱۴۰۵ مطابق طرح
    final days = daysInPersianMonth(1405, 9);
    for (int d = 1; d <= days; d++) {
      _dayStatuses['1405-9-$d'] = 'work';
    }
    _dayStatuses['1405-9-1'] = 'absent';
    _dayStatuses['1405-9-30'] = 'absent';
    _dayStatuses['1405-9-6'] = 'leave';
    _dayStatuses['1405-9-7'] = 'holiday';
    _dayStatuses['1405-9-14'] = 'holiday';
    _dayStatuses['1405-9-21'] = 'holiday';
  }

  String _key(int y, int m, int d) => '$y-$m-$d';

  String getStatus(int y, int m, int d) {
    return _dayStatuses[_key(y, m, d)] ?? 'work';
  }

  void _setDayStatus(int day, String status) {
    setState(() {
      _dayStatuses[_key(_selectedYear, _selectedMonth, day)] = status;
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'وضعیت روز ${toPersianDigits(day.toString())} ثبت شد',
          textDirection: TextDirection.rtl,
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _prevMonth() {
    setState(() {
      if (_selectedMonth > 1) {
        _selectedMonth--;
      } else {
        _selectedMonth = 12;
        _selectedYear--;
      }
      _selectedDay = 1;
    });
  }

  void _nextMonth() {
    setState(() {
      if (_selectedMonth < 12) {
        _selectedMonth++;
      } else {
        _selectedMonth = 1;
        _selectedYear++;
      }
      _selectedDay = 1;
    });
  }

  int _countStatus(int y, int m, String status) {
    final totalDays = daysInPersianMonth(y, m);
    int count = 0;
    for (int d = 1; d <= totalDays; d++) {
      if (getStatus(y, m, d) == status) count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final workCount = _countStatus(_selectedYear, _selectedMonth, 'work');
    final absentCount = _countStatus(_selectedYear, _selectedMonth, 'absent');
    final leaveCount = _countStatus(_selectedYear, _selectedMonth, 'leave');

    final screens = [
      HomeScreen(
        year: _selectedYear,
        month: _selectedMonth,
        selectedDay: _selectedDay,
        workDaysCount: workCount,
        absentCount: absentCount,
        leaveCount: leaveCount,
        getStatus: getStatus,
        onSelectDay: (d) => setState(() => _selectedDay = d),
        onSetStatus: _setDayStatus,
        onPrevMonth: _prevMonth,
        onNextMonth: _nextMonth,
      ),
      SalaryScreen(
        year: _selectedYear,
        month: _selectedMonth,
        dailyWage: widget.dailyWage,
        dailyHours: widget.dailyHours,
        workDaysCount: workCount,
        onWageChanged: widget.onWageChanged,
      ),
      ReportsScreen(
        year: _selectedYear,
        month: _selectedMonth,
        dailyWage: widget.dailyWage,
        countStatus: _countStatus,
        onSelectMonth: (m) {
          setState(() {
            _selectedMonth = m;
            _selectedDay = 1;
            _currentIndex = 0;
          });
        },
      ),
      AppSettingsScreen(
        themeMode: widget.themeMode,
        onThemeChanged: widget.onThemeChanged,
        onOpenSalary: () => setState(() => _currentIndex = 1),
      ),
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: isDark ? const Color(0xFF13223F) : Colors.white,
        indicatorColor: isDark
            ? const Color(0xFF24447E)
            : const Color(0xFFDCE8FF),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'خانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_rounded),
            label: 'حقوق ماهانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'گزارش‌ها',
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
  final int year;
  final int month;
  final int selectedDay;
  final int workDaysCount;
  final int absentCount;
  final int leaveCount;
  final String Function(int y, int m, int d) getStatus;
  final ValueChanged<int> onSelectDay;
  final void Function(int day, String status) onSetStatus;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  const HomeScreen({
    super.key,
    required this.year,
    required this.month,
    required this.selectedDay,
    required this.workDaysCount,
    required this.absentCount,
    required this.leaveCount,
    required this.getStatus,
    required this.onSelectDay,
    required this.onSetStatus,
    required this.onPrevMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    final totalDays = daysInPersianMonth(year, month);
    final currentStatus = getStatus(year, month, selectedDay);

    String statusLabel = 'روز کاری';
    if (currentStatus == 'absent') statusLabel = 'غیبت';
    if (currentStatus == 'leave') statusLabel = 'مرخصی';
    if (currentStatus == 'holiday') statusLabel = 'تعطیل';

    final monthTitle =
        '${kPersianMonths[month - 1]} ${toPersianDigits(year.toString())}';

    return Column(
      children: [
        // هدر بالای صفحه (راست‌چین کامل: تقویم راست، تنظیمات چپ)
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
                textDirection: TextDirection.rtl,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    color: Colors.white,
                  ),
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
                      SizedBox(height: 2),
                      Text(
                        'مدیریت روزهای کاری من',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                  const Icon(
                    Icons.settings_outlined,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // انتخابگر ماه و سال با فلش‌های قبلی/بعدی
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // فلش ماه قبل در سمت راست (RTL)
                    IconButton(
                      onPressed: onPrevMonth,
                      icon: const Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                      ),
                      tooltip: 'ماه قبل',
                    ),
                    Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          monthTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    // فلش ماه بعد در سمت چپ
                    IconButton(
                      onPressed: onNextMonth,
                      icon: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                      ),
                      tooltip: 'ماه بعد',
                    ),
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
                // 3 کارت خلاصه از راست به چپ: مرخصی، غیبت، روز کاری
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    _buildSummaryCard(
                      color: isDark
                          ? const Color(0xFF3D3116)
                          : const Color(0xFFFFF1D6),
                      iconColor: const Color(0xFFD68A00),
                      icon: Icons.beach_access,
                      title: 'مرخصی',
                      value: toPersianDigits(leaveCount.toString()),
                      textColor: primaryText,
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      color: isDark
                          ? const Color(0xFF3D1B1B)
                          : const Color(0xFFFFE0E0),
                      iconColor: const Color(0xFFD63031),
                      icon: Icons.cancel,
                      title: 'غیبت',
                      value: toPersianDigits(absentCount.toString()),
                      textColor: primaryText,
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      color: isDark
                          ? const Color(0xFF14382A)
                          : const Color(0xFFD9F7E8),
                      iconColor: const Color(0xFF199B63),
                      icon: Icons.check_circle,
                      title: 'روز کاری',
                      value: toPersianDigits(workDaysCount.toString()),
                      textColor: primaryText,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // کارت تقویم
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تقویم کاری',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          Text(
                            monthTitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // راهنمای رنگ‌ها (راست‌چین)
                      Wrap(
                        textDirection: TextDirection.rtl,
                        alignment: WrapAlignment.start,
                        spacing: 12,
                        children: [
                          _legendDot('روز کاری', const Color(0xFF4CD98B), secondaryText),
                          _legendDot('غیبت', const Color(0xFFE74C3C), secondaryText),
                          _legendDot('مرخصی', const Color(0xFFF5A623), secondaryText),
                          _legendDot('تعطیل', const Color(0xFF6C5CE7), secondaryText),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // روزهای هفته از راست به چپ: ش تا ج
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
                            .map((d) => Text(
                                  d,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: secondaryText,
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      // گرید روزهای ماه انتخاب‌شده (راست‌چین)
                      GridView.builder(
                        key: ValueKey('$year-$month'),
                        textDirection: TextDirection.rtl,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: totalDays,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 6,
                          childAspectRatio: 0.9,
                        ),
                        itemBuilder: (context, index) {
                          final day = index + 1;
                          final status = getStatus(year, month, day);
                          final isSelected = day == selectedDay;

                          Color bg = isDark
                              ? const Color(0xFF193B2D)
                              : const Color(0xFFD9F7E8);
                          Color fg = isDark
                              ? const Color(0xFF6EE7A8)
                              : const Color(0xFF0F2D69);

                          if (status == 'absent') {
                            bg = isDark
                                ? const Color(0xFF421C1C)
                                : const Color(0xFFFFE0E0);
                            fg = isDark
                                ? const Color(0xFFFF8A8A)
                                : const Color(0xFFD63031);
                          } else if (status == 'leave') {
                            bg = isDark
                                ? const Color(0xFF423416)
                                : const Color(0xFFFFF1D6);
                            fg = isDark
                                ? const Color(0xFFFFC266)
                                : const Color(0xFFD68A00);
                          } else if (status == 'holiday') {
                            bg = isDark
                                ? const Color(0xFF2B2652)
                                : const Color(0xFFEDE9FE);
                            fg = isDark
                                ? const Color(0xFFB3A8FF)
                                : const Color(0xFF6C5CE7);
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
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ثبت وضعیت روز ${toPersianDigits(selectedDay.toString())} ${kPersianMonths[month - 1]}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: primaryText,
                            ),
                          ),
                          Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: primaryText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF199B63),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'وضعیت فعلی: $statusLabel',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // ردیف اول: راست = روز کامل، چپ = تعطیل
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Expanded(
                            child: _statusBtn(
                              label: 'روز کامل',
                              color: const Color(0xFF199B63),
                              icon: Icons.check,
                              onTap: () => onSetStatus(selectedDay, 'work'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statusBtn(
                              label: 'تعطیل',
                              color: const Color(0xFFF5A623),
                              icon: Icons.beach_access,
                              onTap: () => onSetStatus(selectedDay, 'holiday'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // ردیف دوم: راست = ثبت ساعت، چپ = غیبت
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Expanded(
                            child: _statusBtn(
                              label: 'ثبت ساعت',
                              color: const Color(0xFF0F2D69),
                              icon: Icons.access_time,
                              onTap: () => onSetStatus(selectedDay, 'work'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statusBtn(
                              label: 'غیبت',
                              color: const Color(0xFFD63031),
                              icon: Icons.close,
                              onTap: () => onSetStatus(selectedDay, 'absent'),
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
    required Color textColor,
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
            Text(
              title,
              style: TextStyle(fontSize: 12, color: textColor),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(String label, Color color, Color textColor) {
    return Row(
      textDirection: TextDirection.rtl,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: textColor)),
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
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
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

class SalaryScreen extends StatelessWidget {
  final int year;
  final int month;
  final double dailyWage;
  final int dailyHours;
  final int workDaysCount;
  final void Function(double wage, int hours) onWageChanged;

  const SalaryScreen({
    super.key,
    required this.year,
    required this.month,
    required this.dailyWage,
    required this.dailyHours,
    required this.workDaysCount,
    required this.onWageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    final hourlyWage = dailyWage / dailyHours;
    final monthlyTotal = dailyWage * workDaysCount;
    final monthTitle =
        '${kPersianMonths[month - 1]} ${toPersianDigits(year.toString())}';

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
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.account_balance_wallet, color: Colors.white),
              Text(
                'تنظیمات حقوق',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              textDirection: TextDirection.rtl,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1B325E)
                        : const Color(0xFFDCE8FF),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'مبلغ دستمزد یک روز کاری',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          Icon(Icons.savings, color: primaryText),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _editWageDialog(context),
                            icon: Icon(Icons.edit, color: primaryText),
                          ),
                          Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              Text(
                                toPersianDigits(dailyWage.toInt().toString()),
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'تومان',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Divider(height: 24, color: secondaryText.withOpacity(0.3)),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              Icon(Icons.access_time, color: primaryText),
                              const SizedBox(width: 8),
                              Text(
                                'دستمزد هر ساعت:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: primaryText,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${toPersianDigits(hourlyWage.toInt().toString())} تومان',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'جزئیات محاسبه ($monthTitle)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: primaryText,
                            ),
                          ),
                          Icon(Icons.calculate, color: primaryText),
                        ],
                      ),
                      Divider(height: 24, color: secondaryText.withOpacity(0.3)),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تعداد روزهای کاری ماه:',
                            style: TextStyle(color: secondaryText),
                          ),
                          Text(
                            '${toPersianDigits(workDaysCount.toString())} روز',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'حقوق تخمینی ماه:',
                            style: TextStyle(color: secondaryText),
                          ),
                          Text(
                            '${toPersianDigits(monthlyTotal.toInt().toString())} تومان',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ساعت کاری روزانه:',
                            style: TextStyle(color: secondaryText),
                          ),
                          Text(
                            '${toPersianDigits(dailyHours.toString())} ساعت',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تنظیمات با موفقیت ذخیره شد'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text(
                      'ذخیره تنظیمات',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _editWageDialog(BuildContext context) {
    final wageController =
        TextEditingController(text: dailyWage.toInt().toString());
    final hoursController = TextEditingController(text: dailyHours.toString());

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('ویرایش دستمزد و ساعت کاری'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: wageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'دستمزد روزانه',
                  suffixText: 'تومان',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hoursController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'ساعت کاری روزانه',
                  suffixText: 'ساعت',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            ElevatedButton(
              onPressed: () {
                final val = double.tryParse(wageController.text);
                final hrs = int.tryParse(hoursController.text);
                if (val != null && val > 0 && hrs != null && hrs > 0) {
                  onWageChanged(val, hrs);
                }
                Navigator.pop(ctx);
              },
              child: const Text('ثبت'),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportsScreen extends StatelessWidget {
  final int year;
  final int month;
  final double dailyWage;
  final int Function(int y, int m, String status) countStatus;
  final ValueChanged<int> onSelectMonth;

  const ReportsScreen({
    super.key,
    required this.year,
    required this.month,
    required this.dailyWage,
    required this.countStatus,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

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
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.bar_chart_rounded, color: Colors.white),
              Text(
                'گزارش‌های سال ${toPersianDigits(year.toString())}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: 12,
            itemBuilder: (context, index) {
              final m = index + 1;
              final work = countStatus(year, m, 'work');
              final absent = countStatus(year, m, 'absent');
              final leave = countStatus(year, m, 'leave');
              final isSelected = m == month;
              final salary = (work * dailyWage).toInt();

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark
                          ? const Color(0xFF1E3A6E)
                          : const Color(0xFFDCE8FF))
                      : cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: isSelected
                      ? Border.all(color: const Color(0xFF0F2D69), width: 1.5)
                      : null,
                ),
                child: ListTile(
                  onTap: () => onSelectMonth(m),
                  title: Text(
                    kPersianMonths[m - 1],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  subtitle: Text(
                    'روز کاری: ${toPersianDigits(work.toString())} | غیبت: ${toPersianDigits(absent.toString())} | مرخصی: ${toPersianDigits(leave.toString())}',
                    style: TextStyle(color: secondaryText, fontSize: 12),
                  ),
                  trailing: Text(
                    '${toPersianDigits(salary.toString())} ت',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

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
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.tune, color: Colors.white),
              Text(
                'تنظیمات برنامه',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              textDirection: TextDirection.rtl,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ظاهر برنامه',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          Icon(Icons.palette, color: primaryText),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _themeTile(
                        context: context,
                        title: 'پیروی از تنظیمات دستگاه',
                        icon: Icons.brightness_auto,
                        value: ThemeMode.system,
                      ),
                      _themeTile(
                        context: context,
                        title: 'روشن',
                        icon: Icons.wb_sunny,
                        value: ThemeMode.light,
                      ),
                      _themeTile(
                        context: context,
                        title: 'تاریک',
                        icon: Icons.nightlight_round,
                        value: ThemeMode.dark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تنظیمات حقوق',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          const Icon(Icons.savings, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'تعیین دستمزد روزانه و مشاهده نرخ ساعتی.',
                          style: TextStyle(color: secondaryText, fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: onOpenSalary,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E3258)
                                : const Color(0xFFF2F6FC),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            textDirection: TextDirection.rtl,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'مدیریت دستمزد',
                                style: TextStyle(
                                  color: primaryText,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Icon(Icons.chevron_left, color: primaryText),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'درباره کارشمار',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          Icon(Icons.info, color: primaryText),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'مدیریت روزهای کاری من',
                        style: TextStyle(color: primaryText),
                      ),
                      Text(
                        'نسخه ۱.۰.۰',
                        style: TextStyle(color: secondaryText, fontSize: 12),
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
    required BuildContext context,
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
        textDirection: TextDirection.rtl,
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
