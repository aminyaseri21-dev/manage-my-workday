import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const KarshomarApp());
}

// ==================== ابزارهای تاریخ، اعداد و جداکننده سه‌رقمی ====================

String toPersianDigits(String input) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  for (int i = 0; i < english.length; i++) {
    input = input.replaceAll(english[i], persian[i]);
  }
  return input;
}

String toEnglishDigits(String input) {
  const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  for (int i = 0; i < 10; i++) {
    input = input.replaceAll(persian[i], english[i]);
    input = input.replaceAll(arabic[i], english[i]);
  }
  return input;
}

String separateThousands(String digits) {
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('٬');
    buffer.write(digits[i]);
  }
  return toPersianDigits(buffer.toString());
}

String formatMoney(num value) {
  final s = value.round().abs().toString();
  final formatted = separateThousands(s);
  return value < 0 ? '-$formatted' : formatted;
}

int parseMoney(String input) {
  final english = toEnglishDigits(input).replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(english) ?? 0;
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final english = toEnglishDigits(newValue.text);
    final digits = english.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    String clean = digits.replaceFirst(RegExp(r'^0+'), '');
    if (clean.isEmpty) clean = '0';

    final formatted = separateThousands(clean);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String formatHours(double hours) {
  final isInt = hours % 1 == 0;
  final str = isInt ? hours.toInt().toString() : hours.toStringAsFixed(1);
  return toPersianDigits(str);
}

String formatJalaliDate(int year, int month, int day) {
  return '${toPersianDigits(day.toString())} ${kPersianMonths[month - 1]} ${toPersianDigits(year.toString())}';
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

bool isJalaliLeap(int year) {
  const leaps = {1403, 1408};
  return leaps.contains(year);
}

int daysInPersianMonth(int year, int month) {
  if (month <= 6) return 31;
  if (month <= 11) return 30;
  return isJalaliLeap(year) ? 30 : 29;
}

/// مبنای تبدیل: ۱ فروردین ۱۴۰۵ = ۲۱ مارس ۲۰۲۶ (شنبه)
final DateTime _baseDate = DateTime(2026, 3, 21);

int dayOffsetFromBase(int year, int month, int day) {
  int offset = 0;
  if (year >= 1405) {
    for (int y = 1405; y < year; y++) {
      offset += isJalaliLeap(y) ? 366 : 365;
    }
  } else {
    for (int y = year; y < 1405; y++) {
      offset -= isJalaliLeap(y) ? 366 : 365;
    }
  }
  for (int m = 1; m < month; m++) {
    offset += daysInPersianMonth(year, m);
  }
  offset += (day - 1);
  return offset;
}

/// 0 = شنبه ... 6 = جمعه
int weekdayIndex(int year, int month, int day) {
  final dt = _baseDate.add(Duration(days: dayOffsetFromBase(year, month, day)));
  return (dt.weekday + 1) % 7;
}

bool isFriday(int year, int month, int day) =>
    weekdayIndex(year, month, day) == 6;

const Map<String, String> kOfficialHolidays = {
  '1405-1-1': 'عید نوروز',
  '1405-1-2': 'عید نوروز',
  '1405-1-3': 'عید نوروز',
  '1405-1-4': 'عید نوروز',
  '1405-1-12': 'روز جمهوری اسلامی',
  '1405-1-13': 'روز طبیعت (سیزده‌بدر)',
  '1405-3-14': 'رحلت حضرت امام خمینی',
  '1405-3-15': 'قیام ۱۵ خرداد',
  '1405-11-22': 'پیروزی انقلاب اسلامی',
  '1405-12-29': 'ملی شدن صنعت نفت',
  '1405-1-1 ': 'عید سعید فطر',
  '1405-1-2 ': 'عید سعید فطر',
  '1405-3-6': 'عید سعید قربان',
  '1405-3-14 ': 'عید سعید غدیر خم',
  '1405-4-3': 'تاسوعای حسینی',
  '1405-4-4': 'عاشورای حسینی',
  '1405-5-12': 'اربعین حسینی',
  '1405-5-20': 'رحلت پیامبر اکرم و شهادت امام حسن',
  '1405-5-22': 'شهادت امام رضا (ع)',
  '1405-5-30': 'شهادت امام حسن عسکری (ع)',
  '1405-6-8': 'میلاد پیامبر اکرم و امام صادق (ع)',
  '1405-7-22': 'شهادت حضرت فاطمه زهرا (س)',
  '1405-10-2': 'ولادت امام علی (ع)',
  '1405-10-16': 'مبعث پیامبر اکرم (ص)',
  '1405-11-4': 'ولادت حضرت مهدی (عج)',
  '1405-11-12': 'شهادت امام علی (ع)',
  '1405-11-20': 'عید سعید فطر',
  '1405-11-21': 'عید سعید فطر',
  '1405-12-10': 'شهادت امام جعفر صادق (ع)',
};

String? getOfficialHoliday(int year, int month, int day) {
  final key = '$year-$month-$day';
  if (kOfficialHolidays.containsKey(key)) {
    return kOfficialHolidays[key];
  }
  if (month == 1 && day >= 1 && day <= 4) return 'عید نوروز';
  if (month == 1 && day == 12) return 'روز جمهوری اسلامی';
  if (month == 1 && day == 13) return 'روز طبیعت (سیزده‌بدر)';
  if (month == 3 && day == 14) return 'رحلت حضرت امام خمینی';
  if (month == 3 && day == 15) return 'قیام ۱۵ خرداد';
  if (month == 11 && day == 22) return 'پیروزی انقلاب اسلامی';
  if (month == 12 && day == 29) return 'ملی شدن صنعت نفت';
  return null;
}

bool isOfficialHoliday(int year, int month, int day) {
  return getOfficialHoliday(year, month, day) != null;
}

// ==================== مدل مساعده ====================

class AdvanceRecord {
  final int id;
  final int amount;
  final int year;
  final int month;
  final int day;
  final String note;

  AdvanceRecord({
    required this.id,
    required this.amount,
    required this.year,
    required this.month,
    required this.day,
    required this.note,
  });

  int get offset => dayOffsetFromBase(year, month, day);

  bool isSettled(int? settledOffset) {
    if (settledOffset == null) return false;
    return offset <= settledOffset;
  }
}

// ==================== اپلیکیشن اصلی ====================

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
  int _currentIndex = 0; // 0 = خانه | 1 = گزارش‌ها | 2 = تنظیمات

  int _selectedYear = 1405;
  int _selectedMonth = 1;
  int _selectedDay = 1;

  final Map<String, String> _dayStatuses = {};
  final Map<String, double> _overtimeHours = {};

  // مساعده‌ها
  final List<AdvanceRecord> _advances = [];
  int _nextAdvanceId = 1;

  // تسویه حساب
  int? _settledYear;
  int? _settledMonth;
  int? _settledDay;
  int? _settledOffset;

  String _key(int y, int m, int d) => '$y-$m-$d';

  bool isSettledDate(int y, int m, int d) {
    if (_settledOffset == null) return false;
    return dayOffsetFromBase(y, m, d) <= _settledOffset!;
  }

  String getStatus(int y, int m, int d) {
    return _dayStatuses[_key(y, m, d)] ?? 'unset';
  }

  double getOvertime(int y, int m, int d) {
    return _overtimeHours[_key(y, m, d)] ?? 0.0;
  }

  void _setDayStatus(int day, String status) {
    if (isSettledDate(_selectedYear, _selectedMonth, day)) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('این تاریخ تسویه شده است و قابل تغییر نیست'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      final k = _key(_selectedYear, _selectedMonth, day);
      if (status == 'unset') {
        _dayStatuses.remove(k);
      } else {
        _dayStatuses[k] = status;
      }
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == 'unset'
              ? 'وضعیت روز ${toPersianDigits(day.toString())} حذف شد و به حالت خنثی برگشت'
              : 'وضعیت روز ${toPersianDigits(day.toString())} ${kPersianMonths[_selectedMonth - 1]} به‌روزرسانی شد',
          textDirection: TextDirection.rtl,
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _setOvertime(int day, double hours) {
    if (isSettledDate(_selectedYear, _selectedMonth, day)) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('این تاریخ تسویه شده است و قابل تغییر نیست'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      final k = _key(_selectedYear, _selectedMonth, day);
      if (hours <= 0) {
        _overtimeHours.remove(k);
      } else {
        _overtimeHours[k] = hours;
      }
    });
  }

  void _addAdvance(int amount, int y, int m, int d, String note) {
    setState(() {
      _advances.add(
        AdvanceRecord(
          id: _nextAdvanceId++,
          amount: amount,
          year: y,
          month: m,
          day: d,
          note: note.trim(),
        ),
      );
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'مساعده به مبلغ ${formatMoney(amount)} تومان ثبت شد',
          textDirection: TextDirection.rtl,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteAdvance(int id) {
    setState(() {
      _advances.removeWhere((a) => a.id == id);
    });
  }

  void _setSettlement(int y, int m, int d) {
    setState(() {
      _settledYear = y;
      _settledMonth = m;
      _settledDay = d;
      _settledOffset = dayOffsetFromBase(y, m, d);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تسویه حساب تا تاریخ ${formatJalaliDate(y, m, d)} ثبت شد',
          textDirection: TextDirection.rtl,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearSettlement() {
    setState(() {
      _settledYear = null;
      _settledMonth = null;
      _settledDay = null;
      _settledOffset = null;
    });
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
      if (isSettledDate(y, m, d)) continue;
      if (getStatus(y, m, d) == status) count++;
    }
    return count;
  }

  double _totalOvertime(int y, int m) {
    final totalDays = daysInPersianMonth(y, m);
    double total = 0;
    for (int d = 1; d <= totalDays; d++) {
      if (isSettledDate(y, m, d)) continue;
      total += getOvertime(y, m, d);
    }
    return total;
  }

  int _cumulativeStatusCount(String status) {
    int count = 0;
    _dayStatuses.forEach((key, v) {
      if (v != status) return;
      final parts = key.split('-');
      if (parts.length != 3) return;
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y == null || m == null || d == null) return;
      if (isSettledDate(y, m, d)) return;
      count++;
    });
    return count;
  }

  double _cumulativeOvertime() {
    double total = 0;
    _overtimeHours.forEach((key, v) {
      final parts = key.split('-');
      if (parts.length != 3) return;
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y == null || m == null || d == null) return;
      if (isSettledDate(y, m, d)) return;
      total += v;
    });
    return total;
  }

  List<AdvanceRecord> get _activeAdvances {
    return _advances.where((a) => !a.isSettled(_settledOffset)).toList()
      ..sort((a, b) => b.offset.compareTo(a.offset));
  }

  int get _activeAdvancesTotal {
    return _activeAdvances.fold(0, (sum, a) => sum + a.amount);
  }

  @override
  Widget build(BuildContext context) {
    final workCount = _countStatus(_selectedYear, _selectedMonth, 'work');
    final absentCount = _countStatus(_selectedYear, _selectedMonth, 'absent');
    final overtimeTotal = _totalOvertime(_selectedYear, _selectedMonth);

    final cumWork = _cumulativeStatusCount('work');
    final cumAbsent = _cumulativeStatusCount('absent');
    final cumOvertime = _cumulativeOvertime();

    final screens = [
      HomeScreen(
        year: _selectedYear,
        month: _selectedMonth,
        selectedDay: _selectedDay,
        workDaysCount: workCount,
        absentCount: absentCount,
        overtimeTotal: overtimeTotal,
        activeAdvancesCount: _activeAdvances.length,
        activeAdvancesTotal: _activeAdvancesTotal,
        settledYear: _settledYear,
        settledMonth: _settledMonth,
        settledDay: _settledDay,
        isSettledDate: isSettledDate,
        getStatus: getStatus,
        getOvertime: getOvertime,
        onSelectDay: (d) => setState(() => _selectedDay = d),
        onSetStatus: _setDayStatus,
        onSetOvertime: _setOvertime,
        onPrevMonth: _prevMonth,
        onNextMonth: _nextMonth,
        onSelectMonthYear: (y, m) {
          setState(() {
            _selectedYear = y;
            _selectedMonth = m;
            _selectedDay = 1;
          });
        },
        onOpenAddAdvance: () => _showAddAdvanceDialog(context),
        onOpenSettlement: () => _showSettlementDialog(context),
      ),
      ReportsScreen(
        initialYear: _selectedYear,
        initialMonth: _selectedMonth,
        dailyWage: widget.dailyWage,
        dailyHours: widget.dailyHours,
        getStatus: getStatus,
        getOvertime: getOvertime,
        countStatus: _countStatus,
        totalOvertime: _totalOvertime,
        cumulativeWork: cumWork,
        cumulativeAbsent: cumAbsent,
        cumulativeOvertime: cumOvertime,
        activeAdvances: _activeAdvances,
        activeAdvancesTotal: _activeAdvancesTotal,
        settledYear: _settledYear,
        settledMonth: _settledMonth,
        settledDay: _settledDay,
        settledOffset: _settledOffset,
        isSettledDate: isSettledDate,
        onDeleteAdvance: _deleteAdvance,
        onOpenAddAdvance: () => _showAddAdvanceDialog(context),
        onOpenSettlement: () => _showSettlementDialog(context),
        onSelectMonthYear: (y, m) {
          setState(() {
            _selectedYear = y;
            _selectedMonth = m;
            _selectedDay = 1;
            _currentIndex = 0;
          });
        },
      ),
      AppSettingsScreen(
        themeMode: widget.themeMode,
        onThemeChanged: widget.onThemeChanged,
        dailyWage: widget.dailyWage,
        dailyHours: widget.dailyHours,
        onWageChanged: widget.onWageChanged,
      ),
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF132342) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? const Color(0xFF3B62B0)
                : const Color(0xFF0F2D69).withOpacity(0.35),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F2D69).withOpacity(isDark ? 0.45 : 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: NavigationBar(
            height: 64,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            indicatorColor: isDark
                ? const Color(0xFF264A8E)
                : const Color(0xFFD6E4FF),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_rounded),
                label: 'خانه',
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
        ),
      ),
    );
  }

  void _showAddAdvanceDialog(BuildContext context) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    int selectedY = _selectedYear;
    int selectedM = _selectedMonth;
    int selectedD = _selectedDay;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Row(
                textDirection: TextDirection.rtl,
                children: const [
                  Icon(Icons.payments_rounded, color: Color(0xFF0F2D69)),
                  SizedBox(width: 8),
                  Text('ثبت مساعده جدید'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'مبلغ مساعده',
                        hintText: 'مثلاً ۵٬۰۰۰٬۰۰۰',
                        suffixText: 'تومان',
                        prefixIcon: Icon(Icons.attach_money_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      onTap: () => _pickDate(
                        context,
                        initialY: selectedY,
                        initialM: selectedM,
                        initialD: selectedD,
                        onPicked: (y, m, d) {
                          setDialogState(() {
                            selectedY = y;
                            selectedM = m;
                            selectedD = d;
                          });
                        },
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F6FC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF0F2D69).withOpacity(0.25),
                          ),
                        ),
                        child: Row(
                          textDirection: TextDirection.rtl,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'تاریخ مساعده',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  formatJalaliDate(
                                      selectedY, selectedM, selectedD),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF0F2D69),
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.edit_calendar_rounded,
                              color: Color(0xFF0F2D69),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'توضیحات (اختیاری)',
                        hintText: 'مثلاً مساعده نقدی یا کارت به کارت',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('انصراف'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final amount = parseMoney(amountController.text);
                    if (amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('لطفاً مبلغ معتبر وارد کنید'),
                        ),
                      );
                      return;
                    }
                    _addAdvance(
                      amount,
                      selectedY,
                      selectedM,
                      selectedD,
                      noteController.text,
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('ثبت مساعده'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSettlementDialog(BuildContext context) {
    int selY = _settledYear ?? _selectedYear;
    int selM = _settledMonth ?? _selectedMonth;
    int selD = _settledDay ?? _selectedDay;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Row(
                textDirection: TextDirection.rtl,
                children: const [
                  Icon(Icons.handshake_rounded, color: Color(0xFF0F2D69)),
                  SizedBox(width: 8),
                  Text('ثبت تسویه حساب'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'تا چه تاریخی با کارگر تسویه حساب انجام شده است؟ کارکرد، غیبت، اضافه‌کاری و مساعده‌های تا این تاریخ از محاسبات جاری کسر خواهند شد.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => _pickDate(
                      context,
                      initialY: selY,
                      initialM: selM,
                      initialD: selD,
                      onPicked: (y, m, d) {
                        setDialogState(() {
                          selY = y;
                          selM = m;
                          selD = d;
                        });
                      },
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F6FC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF0F2D69).withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'تاریخ تسویه حساب تا پایان روز',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatJalaliDate(selY, selM, selD),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF0F2D69),
                                ),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.edit_calendar_rounded,
                            color: Color(0xFF0F2D69),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_settledOffset != null) ...[
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () {
                        _clearSettlement();
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.restart_alt, color: Colors.red),
                      label: const Text(
                        'لغو تسویه حساب قبلی',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('انصراف'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _setSettlement(selY, selM, selD);
                    Navigator.pop(ctx);
                  },
                  child: const Text('ثبت تسویه حساب'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ==================== انتخابگر تاریخ مشترک ====================

void _pickDate(
  BuildContext context, {
  required int initialY,
  required int initialM,
  required int initialD,
  required void Function(int y, int m, int d) onPicked,
}) {
  int y = initialY;
  int m = initialM;
  int d = initialD;
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) {
        final maxD = daysInPersianMonth(y, m);
        if (d > maxD) d = maxD;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('انتخاب تاریخ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  textDirection: TextDirection.rtl,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('سال:'),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setDialogState(() => y--),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          toPersianDigits(y.toString()),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => setDialogState(() => y++),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  textDirection: TextDirection.rtl,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('ماه:'),
                    DropdownButton<int>(
                      value: m,
                      onChanged: (v) {
                        if (v != null) setDialogState(() => m = v);
                      },
                      items: List.generate(12, (i) {
                        return DropdownMenuItem(
                          value: i + 1,
                          child: Text(kPersianMonths[i]),
                        );
                      }),
                    ),
                  ],
                ),
                Row(
                  textDirection: TextDirection.rtl,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('روز:'),
                    DropdownButton<int>(
                      value: d,
                      onChanged: (v) {
                        if (v != null) setDialogState(() => d = v);
                      },
                      items: List.generate(maxD, (i) {
                        return DropdownMenuItem(
                          value: i + 1,
                          child: Text(toPersianDigits((i + 1).toString())),
                        );
                      }),
                    ),
                  ],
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
                  onPicked(y, m, d);
                  Navigator.pop(ctx);
                },
                child: const Text('تأیید'),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ==================== صفحه اصلی و تقویم ====================

class HomeScreen extends StatelessWidget {
  final int year;
  final int month;
  final int selectedDay;
  final int workDaysCount;
  final int absentCount;
  final double overtimeTotal;
  final int activeAdvancesCount;
  final int activeAdvancesTotal;
  final int? settledYear;
  final int? settledMonth;
  final int? settledDay;
  final bool Function(int y, int m, int d) isSettledDate;
  final String Function(int y, int m, int d) getStatus;
  final double Function(int y, int m, int d) getOvertime;
  final ValueChanged<int> onSelectDay;
  final void Function(int day, String status) onSetStatus;
  final void Function(int day, double hours) onSetOvertime;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final void Function(int year, int month) onSelectMonthYear;
  final VoidCallback onOpenAddAdvance;
  final VoidCallback onOpenSettlement;

  const HomeScreen({
    super.key,
    required this.year,
    required this.month,
    required this.selectedDay,
    required this.workDaysCount,
    required this.absentCount,
    required this.overtimeTotal,
    required this.activeAdvancesCount,
    required this.activeAdvancesTotal,
    required this.settledYear,
    required this.settledMonth,
    required this.settledDay,
    required this.isSettledDate,
    required this.getStatus,
    required this.getOvertime,
    required this.onSelectDay,
    required this.onSetStatus,
    required this.onSetOvertime,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectMonthYear,
    required this.onOpenAddAdvance,
    required this.onOpenSettlement,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;

    final totalDays = daysInPersianMonth(year, month);
    final firstWeekday = weekdayIndex(year, month, 1);
    final gridCount = firstWeekday + totalDays;

    final currentSettled = isSettledDate(year, month, selectedDay);
    final currentStatus = getStatus(year, month, selectedDay);
    final currentOvertime = getOvertime(year, month, selectedDay);
    final currentFriday = isFriday(year, month, selectedDay);
    final currentOfficialHoliday = getOfficialHoliday(year, month, selectedDay);

    String statusLabel = 'ثبت‌نشده (خنثی)';
    if (currentSettled) {
      statusLabel = 'تسویه شده';
    } else {
      if (currentStatus == 'work') statusLabel = 'روز کاری';
      if (currentStatus == 'absent') statusLabel = 'غیبت';
      if (currentStatus == 'holiday') statusLabel = 'تعطیل';
      if (currentStatus == 'unset') {
        if (currentOfficialHoliday != null) {
          statusLabel = 'تعطیل رسمی (${currentOfficialHoliday})';
        } else if (currentFriday) {
          statusLabel = 'جمعه (تعطیل هفتگی)';
        }
      }
    }

    final monthTitle =
        '${kPersianMonths[month - 1]} ${toPersianDigits(year.toString())}';

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF081B45), Color(0xFF153A82)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 46, 16, 20),
          child: Column(
            children: [
              Row(
                textDirection: TextDirection.rtl,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.calendar_month_outlined, color: Colors.white),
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
                  const Icon(Icons.settings_outlined, color: Colors.white),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 1,
                  ),
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Material(
                      color: Colors.white.withOpacity(0.12),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onPrevMonth,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => _showMonthYearPicker(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            textDirection: TextDirection.rtl,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 17,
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
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.white.withOpacity(0.12),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onNextMonth,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    _buildSummaryCard(
                      color: isDark
                          ? const Color(0xFF14382A)
                          : const Color(0xFFD9F7E8),
                      iconColor: const Color(0xFF199B63),
                      icon: Icons.check_circle_rounded,
                      title: 'روز کاری',
                      value: toPersianDigits(workDaysCount.toString()),
                      textColor: primaryText,
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      color: isDark
                          ? const Color(0xFF3D1B1B)
                          : const Color(0xFFFFE0E0),
                      iconColor: const Color(0xFFD63031),
                      icon: Icons.cancel_rounded,
                      title: 'غیبت',
                      value: toPersianDigits(absentCount.toString()),
                      textColor: primaryText,
                    ),
                    const SizedBox(width: 10),
                    _buildSummaryCard(
                      color: isDark
                          ? const Color(0xFF192F5C)
                          : const Color(0xFFDCE8FF),
                      iconColor: const Color(0xFF2563EB),
                      icon: Icons.more_time_rounded,
                      title: 'اضافه‌کاری',
                      value: '${formatHours(overtimeTotal)} ساعت',
                      textColor: primaryText,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // کارت عملیات مالی (ثبت مساعده و ثبت تسویه حساب)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'عملیات مالی و تسویه',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          if (activeAdvancesCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'مساعده فعال: ${formatMoney(activeAdvancesTotal)} تومان',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (settledYear != null &&
                          settledMonth != null &&
                          settledDay != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2F2359)
                                : const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: Color(0xFF6D28D9),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'تسویه شده تا پایان ${formatJalaliDate(settledYear!, settledMonth!, settledDay!)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6D28D9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: onOpenAddAdvance,
                              icon: const Icon(
                                Icons.payments_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'ثبت مساعده',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF0F2D69),
                                side: const BorderSide(
                                  color: Color(0xFF0F2D69),
                                  width: 1.4,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: onOpenSettlement,
                              icon: const Icon(
                                Icons.handshake_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'ثبت تسویه حساب',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0F2D69),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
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
                      const SizedBox(height: 14),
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
                      GridView.builder(
                        key: ValueKey('$year-$month'),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: gridCount,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 6,
                          childAspectRatio: 0.9,
                        ),
                        itemBuilder: (context, index) {
                          if (index < firstWeekday) {
                            return const SizedBox.shrink();
                          }
                          final day = index - firstWeekday + 1;
                          final settled = isSettledDate(year, month, day);
                          final status = getStatus(year, month, day);
                          final ot = getOvertime(year, month, day);
                          final friday = isFriday(year, month, day);
                          final officialHol =
                              isOfficialHoliday(year, month, day);
                          final isSelected = day == selectedDay;

                          Color bg = isDark
                              ? const Color(0xFF24324D)
                              : const Color(0xFFE9EEF7);
                          Color fg = isDark
                              ? Colors.white70
                              : const Color(0xFF475569);

                          if (settled) {
                            bg = isDark
                                ? const Color(0xFF2D2A45)
                                : const Color(0xFFE2DFF2);
                            fg = isDark
                                ? const Color(0xFFA59BC9)
                                : const Color(0xFF635985);
                          } else {
                            if (status == 'work') {
                              bg = isDark
                                  ? const Color(0xFF193B2D)
                                  : const Color(0xFFD9F7E8);
                              fg = isDark
                                  ? const Color(0xFF6EE7A8)
                                  : const Color(0xFF0F2D69);
                            } else if (status == 'absent') {
                              bg = isDark
                                  ? const Color(0xFF421C1C)
                                  : const Color(0xFFFFE0E0);
                              fg = isDark
                                  ? const Color(0xFFFF8A8A)
                                  : const Color(0xFFD63031);
                            } else if (status == 'holiday' ||
                                (status == 'unset' &&
                                    (friday || officialHol))) {
                              bg = isDark
                                  ? const Color(0xFF2F2359)
                                  : const Color(0xFFEDE9FE);
                              fg = isDark
                                  ? const Color(0xFFC4B5FD)
                                  : const Color(0xFF6D28D9);
                            }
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
                                border: (friday || officialHol) && !isSelected
                                    ? Border.all(
                                        color: const Color(0xFF8B5CF6)
                                            .withOpacity(0.6),
                                        width: 1.3,
                                      )
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    toPersianDigits(day.toString()),
                                    style: TextStyle(
                                      color: fg,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (!settled && ot > 0)
                                    Positioned(
                                      top: 4,
                                      left: 6,
                                      child: Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: Colors.blueAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: secondaryText.withOpacity(0.15),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        textDirection: TextDirection.rtl,
                        alignment: WrapAlignment.start,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _legendDot(
                            'روز کاری',
                            const Color(0xFF4CD98B),
                            secondaryText,
                          ),
                          _legendDot(
                            'غیبت',
                            const Color(0xFFE74C3C),
                            secondaryText,
                          ),
                          _legendDot(
                            'جمعه / تعطیل رسمی',
                            const Color(0xFF8B5CF6),
                            secondaryText,
                          ),
                          _legendDot(
                            'تسویه‌شده',
                            const Color(0xFF635985),
                            secondaryText,
                          ),
                          _legendDot(
                            'ثبت‌نشده',
                            isDark
                                ? const Color(0xFF33415C)
                                : const Color(0xFFE2E8F0),
                            secondaryText,
                          ),
                        ],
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
                            Icons.calendar_today_rounded,
                            size: 18,
                            color: primaryText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Icon(
                            currentSettled
                                ? Icons.verified_rounded
                                : currentStatus == 'absent'
                                    ? Icons.cancel
                                    : currentStatus == 'unset'
                                        ? Icons.radio_button_unchecked
                                        : Icons.check_circle,
                            color: currentSettled
                                ? const Color(0xFF6D28D9)
                                : currentStatus == 'absent'
                                    ? const Color(0xFFD63031)
                                    : currentStatus == 'unset'
                                        ? secondaryText
                                        : const Color(0xFF199B63),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'وضعیت فعلی: $statusLabel'
                              '${!currentSettled && currentOvertime > 0 ? ' | اضافه‌کاری: ${formatHours(currentOvertime)} ساعت' : ''}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (currentSettled)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2F2359)
                                : const Color(0xFFEDE9FE),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              Icon(
                                Icons.lock_clock_rounded,
                                color: Color(0xFF6D28D9),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'این روز در بازه تسویه‌شده قرار دارد و از محاسبات جاری کسر شده است.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6D28D9),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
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
                                label: 'ثبت اضافه‌کاری',
                                color: const Color(0xFF2563EB),
                                icon: Icons.more_time,
                                onTap: () =>
                                    _showOvertimeDialog(context, selectedDay),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Expanded(
                              child: _statusBtn(
                                label: 'غیبت',
                                color: const Color(0xFFD63031),
                                icon: Icons.close,
                                onTap: () => onSetStatus(selectedDay, 'absent'),
                              ),
                            ),
                            if (currentStatus != 'unset') ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: _statusBtn(
                                  label: 'حذف وضعیت',
                                  color: const Color(0xFF64748B),
                                  icon: Icons.delete_outline_rounded,
                                  onTap: () {
                                    onSetStatus(selectedDay, 'unset');
                                    onSetOvertime(selectedDay, 0);
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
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

  void _showOvertimeDialog(BuildContext context, int day) {
    final current = getOvertime(year, month, day);
    final controller = TextEditingController(
      text: current > 0 ? formatHours(current) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            'ثبت اضافه‌کاری روز ${toPersianDigits(day.toString())} ${kPersianMonths[month - 1]}',
          ),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'تعداد ساعت اضافه‌کاری',
              hintText: 'مثلاً ۲ یا ۱.۵',
              suffixText: 'ساعت',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('انصراف'),
            ),
            TextButton(
              onPressed: () {
                onSetOvertime(day, 0);
                Navigator.pop(ctx);
              },
              child: const Text('حذف'),
            ),
            ElevatedButton(
              onPressed: () {
                final txt = controller.text.trim();
                final val = double.tryParse(txt) ??
                    double.tryParse(txt.replaceAll('٫', '.'));
                if (val != null && val >= 0) {
                  onSetOvertime(day, val);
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

  void _showMonthYearPicker(BuildContext context) {
    int tempYear = year;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Row(
                textDirection: TextDirection.rtl,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('انتخاب ماه و سال'),
                  Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      IconButton(
                        onPressed: () => setDialogState(() => tempYear++),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      Text(
                        toPersianDigits(tempYear.toString()),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () => setDialogState(() => tempYear--),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 320,
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.7,
                  ),
                  itemCount: 12,
                  itemBuilder: (context, index) {
                    final m = index + 1;
                    final selected = (m == month && tempYear == year);
                    return ElevatedButton(
                      onPressed: () {
                        onSelectMonthYear(tempYear, m);
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selected
                            ? const Color(0xFF0F2D69)
                            : (isDark
                                ? const Color(0xFF24324D)
                                : const Color(0xFFE2E8F0)),
                        foregroundColor: selected
                            ? Colors.white
                            : (isDark
                                ? Colors.white
                                : const Color(0xFF0F2D69)),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        kPersianMonths[index],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('بستن'),
                ),
              ],
            ),
          );
        },
      ),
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
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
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
          fontSize: 13,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 0,
      ),
    );
  }
}

// ==================== صفحه گزارش‌ها ====================

class ReportsScreen extends StatefulWidget {
  final int initialYear;
  final int initialMonth;
  final double dailyWage;
  final int dailyHours;
  final String Function(int y, int m, int d) getStatus;
  final double Function(int y, int m, int d) getOvertime;
  final int Function(int y, int m, String status) countStatus;
  final double Function(int y, int m) totalOvertime;
  final int cumulativeWork;
  final int cumulativeAbsent;
  final double cumulativeOvertime;
  final List<AdvanceRecord> activeAdvances;
  final int activeAdvancesTotal;
  final int? settledYear;
  final int? settledMonth;
  final int? settledDay;
  final int? settledOffset;
  final bool Function(int y, int m, int d) isSettledDate;
  final ValueChanged<int> onDeleteAdvance;
  final VoidCallback onOpenAddAdvance;
  final VoidCallback onOpenSettlement;
  final void Function(int year, int month) onSelectMonthYear;

  const ReportsScreen({
    super.key,
    required this.initialYear,
    required this.initialMonth,
    required this.dailyWage,
    required this.dailyHours,
    required this.getStatus,
    required this.getOvertime,
    required this.countStatus,
    required this.totalOvertime,
    required this.cumulativeWork,
    required this.cumulativeAbsent,
    required this.cumulativeOvertime,
    required this.activeAdvances,
    required this.activeAdvancesTotal,
    required this.settledYear,
    required this.settledMonth,
    required this.settledDay,
    required this.settledOffset,
    required this.isSettledDate,
    required this.onDeleteAdvance,
    required this.onOpenAddAdvance,
    required this.onOpenSettlement,
    required this.onSelectMonthYear,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late int _reportYear;
  late int _fromYear, _fromMonth, _fromDay;
  late int _toYear, _toMonth, _toDay;
  late Set<int> _selectedMonths;

  @override
  void initState() {
    super.initState();
    _reportYear = widget.initialYear;
    _fromYear = widget.initialYear;
    _fromMonth = 1;
    _fromDay = 1;
    _toYear = widget.initialYear;
    _toMonth = 12;
    _toDay = daysInPersianMonth(widget.initialYear, 12);
    _selectedMonths = {widget.initialMonth};
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;
    final hourlyWage = widget.dailyWage / widget.dailyHours;

    final cumulativeGross =
        widget.cumulativeWork * widget.dailyWage + widget.cumulativeOvertime * hourlyWage;
    final cumulativeNet = cumulativeGross - widget.activeAdvancesTotal;

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF081B45), Color(0xFF153A82)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 22),
          child: Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.bar_chart_rounded, color: Colors.white),
              Column(
                children: [
                  const Text(
                    'مرکز گزارش‌ها',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'خلاصه کارکرد، مساعده و گزارش‌های دقیق',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              textDirection: TextDirection.rtl,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ===== کادر وضعیت تسویه حساب =====
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: widget.settledOffset != null
                        ? (isDark
                            ? const Color(0xFF2F2359)
                            : const Color(0xFFEDE9FE))
                        : cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: widget.settledOffset != null
                          ? const Color(0xFF8B5CF6)
                          : const Color(0xFF94A3B8).withOpacity(0.35),
                      width: 1.3,
                    ),
                  ),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Icon(
                            widget.settledOffset != null
                                ? Icons.verified_rounded
                                : Icons.info_outline_rounded,
                            color: widget.settledOffset != null
                                ? const Color(0xFF6D28D9)
                                : primaryText,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'وضعیت تسویه حساب',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: widget.settledOffset != null
                                      ? const Color(0xFF6D28D9)
                                      : primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.settledOffset != null &&
                                        widget.settledYear != null &&
                                        widget.settledMonth != null &&
                                        widget.settledDay != null
                                    ? 'تسویه شده تا پایان ${formatJalaliDate(widget.settledYear!, widget.settledMonth!, widget.settledDay!)}'
                                    : 'هنوز تسویه حسابی ثبت نشده است',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: widget.onOpenSettlement,
                        child: Text(
                          widget.settledOffset != null
                              ? 'تغییر تسویه'
                              : 'ثبت تسویه',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ===== کارت خلاصه کارکرد و حقوق (با کسر مساعده) =====
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF1E3A6D), const Color(0xFF14294D)]
                          : [const Color(0xFF1D468F), const Color(0xFF0F2D69)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F2D69).withOpacity(0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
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
                          Row(
                            textDirection: TextDirection.rtl,
                            children: const [
                              Icon(
                                Icons.assessment_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'خلاصه کارکرد و حقوق تا امروز',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'تسویه‌نشده',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _cumulativeMetric(
                            'روز کاری',
                            '${toPersianDigits(widget.cumulativeWork.toString())} روز',
                          ),
                          _cumulativeMetric(
                            'غیبت',
                            '${toPersianDigits(widget.cumulativeAbsent.toString())} روز',
                          ),
                          _cumulativeMetric(
                            'اضافه‌کاری',
                            '${formatHours(widget.cumulativeOvertime)} ساعت',
                          ),
                          _cumulativeMetric(
                            'جمع مساعده‌ها',
                            '${formatMoney(widget.activeAdvancesTotal)} ت',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(color: Colors.white.withOpacity(0.2), height: 1),
                      const SizedBox(height: 10),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'حقوق خام کارکرد و اضافه‌کاری:',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${formatMoney(cumulativeGross)} تومان',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'کسر مساعده‌های فعال:',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '- ${formatMoney(widget.activeAdvancesTotal)} تومان',
                            style: const TextStyle(
                              color: Color(0xFFFFC266),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Divider(color: Colors.white.withOpacity(0.2), height: 1),
                      const SizedBox(height: 10),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'حقوق قابل پرداخت تا امروز:',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${formatMoney(cumulativeNet)} تومان',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ===== بخش مدیریت مساعده‌های فعال =====
                _sectionCard(
                  color: cardColor,
                  title: 'مساعده‌های فعال (تسویه‌نشده)',
                  icon: Icons.payments_rounded,
                  primaryText: primaryText,
                  trailing: TextButton.icon(
                    onPressed: widget.onOpenAddAdvance,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text(
                      'ثبت مساعده',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  child: widget.activeAdvances.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'هیچ مساعده تسویه‌نشده‌ای ثبت نشده است.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: secondaryText, fontSize: 12),
                          ),
                        )
                      : Column(
                          textDirection: TextDirection.rtl,
                          children: widget.activeAdvances.map((adv) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1D2E4F)
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                textDirection: TextDirection.rtl,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${formatMoney(adv.amount)} تومان',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                            color: primaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'تاریخ: ${formatJalaliDate(adv.year, adv.month, adv.day)}'
                                          '${adv.note.isNotEmpty ? ' | ${adv.note}' : ''}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        widget.onDeleteAdvance(adv.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Color(0xFFD63031),
                                      size: 20,
                                    ),
                                    tooltip: 'حذف مساعده',
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 16),

                // ===== بخش ۱: گزارش بازه زمانی دلخواه =====
                _sectionCard(
                  color: cardColor,
                  title: 'گزارش بازه زمانی دلخواه',
                  icon: Icons.date_range_rounded,
                  primaryText: primaryText,
                  child: Column(
                    textDirection: TextDirection.rtl,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Expanded(
                            child: _dateSelectorBox(
                              context,
                              title: 'از تاریخ',
                              year: _fromYear,
                              month: _fromMonth,
                              day: _fromDay,
                              primaryText: primaryText,
                              isDark: isDark,
                              onTap: () => _pickDate(
                                context,
                                initialY: _fromYear,
                                initialM: _fromMonth,
                                initialD: _fromDay,
                                onPicked: (y, m, d) {
                                  setState(() {
                                    _fromYear = y;
                                    _fromMonth = m;
                                    _fromDay = d;
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _dateSelectorBox(
                              context,
                              title: 'تا تاریخ',
                              year: _toYear,
                              month: _toMonth,
                              day: _toDay,
                              primaryText: primaryText,
                              isDark: isDark,
                              onTap: () => _pickDate(
                                context,
                                initialY: _toYear,
                                initialM: _toMonth,
                                initialD: _toDay,
                                onPicked: (y, m, d) {
                                  setState(() {
                                    _toYear = y;
                                    _toMonth = m;
                                    _toDay = d;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildRangeReportResult(
                        hourlyWage: hourlyWage,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ===== بخش ۲: گزارش ماه‌های انتخابی =====
                _sectionCard(
                  color: cardColor,
                  title: 'گزارش ماه‌های سال ${toPersianDigits(_reportYear.toString())}',
                  icon: Icons.calendar_month_rounded,
                  primaryText: primaryText,
                  trailing: Row(
                    textDirection: TextDirection.rtl,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _reportYear--),
                        icon: Icon(Icons.chevron_right, color: primaryText),
                        tooltip: 'سال قبل',
                      ),
                      Text(
                        toPersianDigits(_reportYear.toString()),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: primaryText,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _reportYear++),
                        icon: Icon(Icons.chevron_left, color: primaryText),
                        tooltip: 'سال بعد',
                      ),
                    ],
                  ),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        textDirection: TextDirection.rtl,
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(12, (index) {
                          final m = index + 1;
                          final selected = _selectedMonths.contains(m);
                          return InkWell(
                            onTap: () {
                              setState(() {
                                if (selected) {
                                  _selectedMonths.remove(m);
                                } else {
                                  _selectedMonths.add(m);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFF0F2D69)
                                    : (isDark
                                        ? const Color(0xFF233554)
                                        : const Color(0xFFEAF0FA)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF0F2D69)
                                      : const Color(0xFF94A3B8)
                                          .withOpacity(0.4),
                                ),
                              ),
                              child: Text(
                                kPersianMonths[index],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                  color: selected
                                      ? Colors.white
                                      : primaryText,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedMonths = {
                                  for (int i = 1; i <= 12; i++) i
                                };
                              });
                            },
                            child: const Text('انتخاب همه ماه‌ها'),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedMonths.clear();
                              });
                            },
                            child: const Text('پاک کردن انتخاب'),
                          ),
                        ],
                      ),
                      if (_selectedMonths.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'لطفاً یک یا چند ماه را برای مشاهده گزارش انتخاب کنید.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: secondaryText),
                          ),
                        )
                      else
                        ..._selectedMonths.toList()
                          ..sort()
                          ..map((m) {
                            final work =
                                widget.countStatus(_reportYear, m, 'work');
                            final absent =
                                widget.countStatus(_reportYear, m, 'absent');
                            final ot = widget.totalOvertime(_reportYear, m);
                            final monthAdvances = widget.activeAdvances
                                .where((a) =>
                                    a.year == _reportYear &&
                                    a.month == m &&
                                    !a.isSettled(widget.settledOffset))
                                .fold(0, (sum, a) => sum + a.amount);
                            final basePay = work * widget.dailyWage;
                            final otPay = ot * hourlyWage;
                            final gross = basePay + otPay;
                            final net = gross - monthAdvances;
                            final isCurrentSelected =
                                (_reportYear == widget.initialYear &&
                                    m == widget.initialMonth);

                            final monthTotalDays =
                                daysInPersianMonth(_reportYear, m);
                            final allMonthSettled = widget.settledOffset !=
                                    null &&
                                dayOffsetFromBase(_reportYear, m, monthTotalDays) <=
                                    widget.settledOffset!;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isCurrentSelected
                                    ? (isDark
                                        ? const Color(0xFF1D3A6D)
                                        : const Color(0xFFDCE8FF))
                                    : (isDark
                                        ? const Color(0xFF1D2E4F)
                                        : const Color(0xFFF8FAFC)),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isCurrentSelected
                                      ? const Color(0xFF2563EB)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Column(
                                textDirection: TextDirection.rtl,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    textDirection: TextDirection.rtl,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        textDirection: TextDirection.rtl,
                                        children: [
                                          Text(
                                            '${kPersianMonths[m - 1]} ${toPersianDigits(_reportYear.toString())}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: primaryText,
                                            ),
                                          ),
                                          if (allMonthSettled) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF6D28D9)
                                                    .withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'تسویه شده',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF6D28D9),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      InkWell(
                                        onTap: () => widget.onSelectMonthYear(
                                            _reportYear, m),
                                        child: Text(
                                          'مشاهده تقویم',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: primaryText,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 18),
                                  Row(
                                    textDirection: TextDirection.rtl,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _metricBadge(
                                        'روز کاری',
                                        '${toPersianDigits(work.toString())} روز',
                                        const Color(0xFF199B63),
                                      ),
                                      _metricBadge(
                                        'غیبت',
                                        '${toPersianDigits(absent.toString())} روز',
                                        const Color(0xFFD63031),
                                      ),
                                      _metricBadge(
                                        'اضافه‌کاری',
                                        '${formatHours(ot)} ساعت',
                                        const Color(0xFF2563EB),
                                      ),
                                      _metricBadge(
                                        'مساعده',
                                        '${formatMoney(monthAdvances)} ت',
                                        const Color(0xFFD68A00),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    textDirection: TextDirection.rtl,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'حقوق قابل پرداخت ماه (پس از کسر مساعده):',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: secondaryText,
                                        ),
                                      ),
                                      Text(
                                        '${formatMoney(net)} تومان',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: primaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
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

  Widget _cumulativeMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRangeReportResult({
    required double hourlyWage,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    final fromOff = dayOffsetFromBase(_fromYear, _fromMonth, _fromDay);
    final toOff = dayOffsetFromBase(_toYear, _toMonth, _toDay);

    if (toOff < fromOff) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE0E0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'تاریخ پایان نباید قبل از تاریخ شروع باشد.',
          style: TextStyle(
            color: Color(0xFFB91C1C),
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
          ),
        ),
      );
    }

    final effectiveFrom = (widget.settledOffset != null &&
            fromOff <= widget.settledOffset!)
        ? widget.settledOffset! + 1
        : fromOff;

    final wasPartiallyOrFullySettled = effectiveFrom > fromOff;

    int work = 0, absent = 0;
    double ot = 0;
    if (effectiveFrom <= toOff) {
      for (int off = effectiveFrom; off <= toOff; off++) {
        int rem = off;
        int y = 1405;
        if (rem >= 0) {
          while (true) {
            final yd = isJalaliLeap(y) ? 366 : 365;
            if (rem < yd) break;
            rem -= yd;
            y++;
          }
        } else {
          y = 1404;
          while (rem < 0) {
            final yd = isJalaliLeap(y) ? 366 : 365;
            if (rem + yd >= 0) {
              rem += yd;
              break;
            }
            rem += yd;
            y--;
          }
          rem = -rem - 1;
          if (rem < 0) rem = 0;
        }
        int m = 1;
        while (m <= 12) {
          final md = daysInPersianMonth(y, m);
          if (rem < md) break;
          rem -= md;
          m++;
        }
        if (m > 12) {
          m = 12;
          rem = 28;
        }
        final d = rem + 1;
        final st = widget.getStatus(y, m, d);
        if (st == 'work') work++;
        if (st == 'absent') absent++;
        ot += widget.getOvertime(y, m, d);
      }
    }

    final rangeAdvances = widget.activeAdvances
        .where((a) =>
            !a.isSettled(widget.settledOffset) &&
            a.offset >= effectiveFrom &&
            a.offset <= toOff)
        .fold(0, (sum, a) => sum + a.amount);

    final basePay = work * widget.dailyWage;
    final otPay = ot * hourlyWage;
    final gross = basePay + otPay;
    final net = gross - rangeAdvances;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1D2E4F) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        textDirection: TextDirection.rtl,
        children: [
          if (wasPartiallyOrFullySettled)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                effectiveFrom > toOff
                    ? 'کل این بازه زمانی تسویه شده است.'
                    : 'بخش تسویه‌شده از ابتدای بازه در محاسبه لحاظ نشده است.',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6D28D9),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _metricBadge(
                'روز کاری',
                '${toPersianDigits(work.toString())} روز',
                const Color(0xFF199B63),
              ),
              _metricBadge(
                'غیبت',
                '${toPersianDigits(absent.toString())} روز',
                const Color(0xFFD63031),
              ),
              _metricBadge(
                'اضافه‌کاری',
                '${formatHours(ot)} ساعت',
                const Color(0xFF2563EB),
              ),
              _metricBadge(
                'مساعده',
                '${formatMoney(rangeAdvances)} ت',
                const Color(0xFFD68A00),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: secondaryText.withOpacity(0.25)),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'حقوق قابل پرداخت در این بازه:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
              Text(
                '${formatMoney(net)} تومان',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required Color color,
    required String title,
    required IconData icon,
    required Color primaryText,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
          ),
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
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  Icon(icon, color: primaryText, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: primaryText,
                    ),
                  ),
                ],
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _metricBadge(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateSelectorBox(
    BuildContext context, {
    required String title,
    required int year,
    required int month,
    required int day,
    required Color primaryText,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF223658) : const Color(0xFFEFF4FC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF0F2D69).withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10.5,
                color: primaryText.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatJalaliDate(year, month, day),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                Icon(Icons.edit_calendar, size: 15, color: primaryText),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== صفحه تنظیمات برنامه ====================

class AppSettingsScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final double dailyWage;
  final int dailyHours;
  final void Function(double wage, int hours) onWageChanged;

  const AppSettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.dailyWage,
    required this.dailyHours,
    required this.onWageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF162747) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF0F2D69);
    final secondaryText = isDark ? Colors.white70 : Colors.black54;
    final hourlyWage = dailyWage / dailyHours;

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF081B45), Color(0xFF153A82)],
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
                            'تنظیمات حقوق و دستمزد',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                          const Icon(Icons.savings, color: Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'دستمزد روزانه:',
                            style: TextStyle(color: secondaryText, fontSize: 13),
                          ),
                          Text(
                            '${formatMoney(dailyWage)} تومان',
                            style: TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'دستمزد هر ساعت:',
                            style: TextStyle(color: secondaryText, fontSize: 13),
                          ),
                          Text(
                            '${formatMoney(hourlyWage)} تومان',
                            style: TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ساعت کاری روزانه:',
                            style: TextStyle(color: secondaryText, fontSize: 13),
                          ),
                          Text(
                            '${toPersianDigits(dailyHours.toString())} ساعت',
                            style: TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _editWageDialog(context),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text(
                            'ویرایش دستمزد و ساعت کاری',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F2D69),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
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
                        'نسخه ۱.۴.۰',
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

  void _editWageDialog(BuildContext context) {
    final wageController = TextEditingController(text: formatMoney(dailyWage));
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
                inputFormatters: [ThousandsSeparatorInputFormatter()],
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
                final val = parseMoney(wageController.text).toDouble();
                final hrs = int.tryParse(toEnglishDigits(hoursController.text));
                if (val > 0 && hrs != null && hrs > 0) {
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
