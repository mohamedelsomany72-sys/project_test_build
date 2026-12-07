import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:project/l10n/app_localizations.dart';
import '../Views/reding_details.dart';
import '../app_colors.dart';
import '../app_gradients.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  final String? authToken;

  const HomeScreen({super.key, this.authToken});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  double temperature = 36.8;
  int oxygen = 98;
  int heartRate = 72;
  final List<double> chartPoints = [
    0.25,
    0.45,
    0.40,
    0.55,
    0.68,
    0.60,
    0.78,
    0.76,
  ];

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) _simulateSensorUpdate();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _simulateSensorUpdate() {
    final random = Random();
    setState(() {
      temperature =
          double.parse((36.5 + random.nextDouble() * 0.7).toStringAsFixed(1));
      oxygen = 96 + random.nextInt(4);
      heartRate = 68 + random.nextInt(15);
      chartPoints.removeAt(0);
      chartPoints.add(0.4 + random.nextDouble() * 0.45);
    });
  }

  void _toggleLanguage() {
    GalisApp.of(context)?.toggleLanguage();
    setState(() {});
  }

  void _triggerEmergencyHelp(AppLocalizations t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.emergencyRed, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                t.emergencyTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.emergencyRed,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          t.emergencyConfirm,
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              t.cancel,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emergencyRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t.emergencySent),
                  backgroundColor: AppColors.emergencyRed,
                ),
              );
            },
            child: Text(t.send),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isArabic = GalisApp.of(context)?.isArabic ?? true;
    final t = AppLocalizations.of(isArabic);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: _buildDrawer(t, isArabic),
      body: Column(
        children: [
          _buildHeader(t),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _readingCard(
                          icon: Icons.thermostat,
                          iconColor: AppColors.tempOrange,
                          badgeBgColor: AppColors.tempOrangeBg,
                          label: t.temperature,
                          value: '${temperature.toStringAsFixed(1)}°C',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _readingCard(
                          icon: Icons.water_drop_outlined,
                          iconColor: AppColors.oxygenBlue,
                          badgeBgColor: AppColors.oxygenBlueBg,
                          label: t.oxygen,
                          value: '$oxygen%',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _readingCard(
                          icon: Icons.favorite_border,
                          iconColor: AppColors.pulsePink,
                          badgeBgColor: AppColors.pulsePinkBg,
                          label: t.heartRate,
                          value: '$heartRate',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _statusCard(t),
                  const SizedBox(height: 16),
                  _dailyReadingsCard(t),
                  const SizedBox(height: 16),
                  _emergencySection(t),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(t),
    );
  }

  Widget _buildHeader(AppLocalizations t) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        bottom: 18,
        left: 16,
        right: 16,
      ),
      decoration: const BoxDecoration(
        gradient: AppGradients.headerBlue,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => _scaffoldKey.currentState?.openDrawer(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.menu, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.appTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    t.welcome,
                    style: const TextStyle(
                      color: AppColors.skyLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: _simulateSensorUpdate,
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: 'Refresh',
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _readingCard({
    required IconData icon,
    required Color iconColor,
    required Color badgeBgColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: badgeBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Icon(Icons.arrow_drop_up, color: iconColor, size: 18),
        ],
      ),
    );
  }

  Widget _statusCard(AppLocalizations t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: AppGradients.statusGreen,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.normalGreen.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.normalGreen.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.health_and_safety,
                color: AppColors.normalGreen, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t.healthNormal,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Icon(Icons.check_circle,
              color: AppColors.normalGreen, size: 24),
        ],
      ),
    );
  }

  Widget _dailyReadingsCard(AppLocalizations t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.show_chart,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
              Text(
                t.dailyReadings,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            width: double.infinity,
            child: CustomPaint(
              painter: _ChartPainter(
                List<double>.from(chartPoints),
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emergencySection(AppLocalizations t) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.emergencyRedBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.emergencyRed.withValues(alpha: 0.25)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: () => _triggerEmergencyHelp(t),
          icon: const Icon(Icons.sos, size: 22),
          label: Text(
            t.emergencyBtn,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.emergencyRed,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(AppLocalizations t) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: NavigationBar(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.skyLight,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) {
          setState(() => _selectedIndex = i);
          if (i == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReadingDetailsPage(),
              ),
            );
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined, color: AppColors.textSecondary),
            selectedIcon: const Icon(Icons.home, color: AppColors.primary),
            label: t.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.monitor_heart_outlined,
                color: AppColors.textSecondary),
            selectedIcon:
            const Icon(Icons.monitor_heart, color: AppColors.primary),
            label: t.readings,
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications_none,
                color: AppColors.textSecondary),
            selectedIcon:
            const Icon(Icons.notifications, color: AppColors.primary),
            label: t.notifications,
          ),
          NavigationDestination(
            icon:
            const Icon(Icons.person_outline, color: AppColors.textSecondary),
            selectedIcon: const Icon(Icons.person, color: AppColors.primary),
            label: t.profile,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(AppLocalizations t, bool isArabic) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(gradient: AppGradients.headerBlue),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Text(
                t.appTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language, color: AppColors.primary),
            title: Text(
              isArabic ? 'English' : 'العربية',
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            onTap: () {
              Navigator.pop(context);
              _toggleLanguage();
            },
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> points;
  final Color color;

  _ChartPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.22),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final linePath = Path();
    final fillPath = Path();
    final dx = size.width / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final x = dx * i;
      final y = size.height * (1 - points[i]);
      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = color;
    for (int i = 0; i < points.length; i++) {
      final x = dx * i;
      final y = size.height * (1 - points[i]);
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) => old.points != points;
}