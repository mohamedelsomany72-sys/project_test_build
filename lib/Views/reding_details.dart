import 'dart:math' as math;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dummy_reading.dart';

const String baseUrl =
    "https://drilling-unselect-reusable.ngrok-free.dev/GALIS_DB/GALIS/API/";

const Color blue = Color(0xFF2879D8);
const Color darkBlue = Color(0xFF1556A8);
const Color lightBlue = Color(0xFFEAF4FF);
const Color green = Color(0xFF25A66A);
const Color red = Color(0xFFE94B5D);

class ReadingDetailsPage extends StatefulWidget {
  const ReadingDetailsPage({super.key});

  @override
  State<ReadingDetailsPage> createState() => _ReadingDetailsPageState();
}

class _ReadingDetailsPageState extends State<ReadingDetailsPage> {
  String selectedPeriod = 'اليوم';
  int selectedNav = 1;

  int heartRate = 72;
  String oxygenLevel = '98%';
  String temperature = '36.8°C';
  String respiratoryRate = '17';
  String overallStatus = 'normal';
  String heartRateStatus = 'normal';
  String oxygenStatus = 'normal';
  String temperatureStatus = 'normal';
  String respiratoryStatus = 'normal';
  bool isLoading = false;
  List<double> apiChartValues = [];
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  Future<void> fetchReadings() async {
    try {
      setState(() {
        isLoading = true;
      });

      final token = await storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        return;
      }

      String period;

      switch (selectedPeriod) {
        case 'الأسبوع':
          period = 'week';
          break;
        case 'الشهر':
          period = 'month';
          break;
        default:
          period = 'day';
      }

      final url = Uri.parse(
        '${baseUrl}my_readings.php?period=$period',
      );

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          final latest = data['latest'];

          if (latest != null) {
            setState(() {
              heartRate = (latest['heart_rate'] as num).toInt();
              oxygenLevel = '${latest['oxygen_level']}%';
              temperature = '${latest['temperature']}°C';
              respiratoryRate = '${latest['respiratory_rate']}';

              overallStatus = data['status']['overall'];
              heartRateStatus = data['status']['statuses']['heart_rate'];
              oxygenStatus = data['status']['statuses']['oxygen_level'];
              temperatureStatus = data['status']['statuses']['temperature'];
              respiratoryStatus = data['status']['statuses']['respiratory_rate'];
              apiChartValues = (data['readings'] as List? ?? [])
                  .map((reading) => (reading['heart_rate'] as num).toDouble())
                  .toList();
            });
          }
        }
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void loadDummyReadings() {
    final data = dummyReadingResponse;

    final latest = data['latest'];
    final status = data['status'];

    setState(() {
      heartRate = (latest['heart_rate'] as num).toInt();
      oxygenLevel = '${latest['oxygen_level']}%';
      temperature = '${latest['temperature']}°C';
      respiratoryRate = '${latest['respiratory_rate']}';

      overallStatus = status['overall'];
      heartRateStatus = status['statuses']['heart_rate'];
      oxygenStatus = status['statuses']['oxygen_level'];
      temperatureStatus = status['statuses']['temperature'];
      respiratoryStatus = status['statuses']['respiratory_rate'];

      apiChartValues = dummyChartDataByPeriod[selectedPeriod] ?? [];
    });
  }

  List<double> get chartValues {
    if (apiChartValues.isNotEmpty) {
      return apiChartValues;
    }

    return [];
  }

  @override
  void initState() {
    super.initState();
    loadDummyReadings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( appBar: AppBar(
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(Icons.arrow_back),
      ),
    ),
      backgroundColor: const Color(0xFFF1F7FF),
      body: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: BackgroundPainter(),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      12,
                      18,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildHeader(),
                        const SizedBox(height: 25),
                        const Text(
                          'تفاصيل القراءة',
                          style: TextStyle(
                            color: darkBlue,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          '16 November 2026 | 08:30 PM',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            color: blue,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 15),
                        buildHeartSection(),
                        const SizedBox(height: 25),
                        const Text(
                          'القياسات الحيوية',
                          style: TextStyle(
                            color: darkBlue,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 13),
                        buildMeasurement(
                          title: 'الأكسجين في الدم',
                          value: oxygenLevel,
                          status: oxygenStatus,
                          icon: Icons.water_drop_rounded,
                          iconColor: blue,
                          iconBackground: const Color(0xFFE5F2FF),
                        ),
                        const SizedBox(height: 12),
                        buildMeasurement(
                          title: 'درجة الحرارة',
                          value: temperature,
                          status: temperatureStatus,
                          icon: Icons.thermostat_rounded,
                          iconColor: red,
                          iconBackground: const Color(0xFFFFE8EA),
                        ),
                        const SizedBox(height: 12),
                        buildMeasurement(
                          title: 'معدل التنفس',
                          value: respiratoryRate,
                          status: respiratoryStatus,
                          icon: null,
                          iconColor: green,
                          iconBackground: const Color(0xFFE5F7ED),
                        ),
                        const SizedBox(height: 25),
                        buildChartCard(),
                      ],
                    ),
                  ),
                ),
                buildBottomNavigation(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/Logo.png',
          height: 55,
        ),
      ],
    );
  }

  Widget buildHeartSection() {
    return Column(
      children: [
        SizedBox(
          height: 235,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                right: 0,
                top: 75,
                width: 115,
                height: 85,
                child: CustomPaint(
                  painter: OuterPulsePainter(),
                ),
              ),
              Positioned(
                left: 5,
                top: 85,
                child: MedicalHeartIcon(
                  size: 65,
                  color: blue,
                ),
              ),
              Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: blue.withOpacity(0.14),
                      blurRadius: 22,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: HeartRingPainter(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const MedicalHeartIcon(
                        size: 39,
                        color: red,
                        showPulse: true,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        heartRate.toString(),
                        style: const TextStyle(
                          color: darkBlue,
                          fontSize: 49,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'نبضة / دقيقة',
                        style: TextStyle(
                          color: blue,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        statusBadge(heartRateStatus),
      ],
    );
  }

  Widget statusBadge(String status) {
    final bool isNormal = status == 'normal';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 19,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: isNormal
            ? const Color(0xFFE2F6E9)
            : const Color(0xFFFFE5E5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isNormal ? Icons.check_circle : Icons.warning,
            color: isNormal ? green : Colors.red,
            size: 17,
          ),
          const SizedBox(width: 6),
          Text(
            isNormal ? 'طبيعي' : 'يحتاج متابعة',
            style: TextStyle(
              color: isNormal ? green : Colors.red,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMeasurement({
    required String title,
    required String value,
    required IconData? icon,
    required Color iconColor,
    required Color iconBackground,
    String status = 'normal',
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: darkBlue.withOpacity(0.07),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: icon != null
                ? Icon(icon, color: iconColor, size: 31)
                : CustomPaint(
              painter: LungsPainter(color: iconColor),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: darkBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                statusBadgeSmall(status),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: darkBlue,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget statusBadgeSmall(String status) {
    final bool isNormal = status == 'normal';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: isNormal
            ? const Color(0xFFE2F6E9)
            : const Color(0xFFFFE5E5),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isNormal ? Icons.check_circle : Icons.warning,
            color: isNormal ? green : Colors.red,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            isNormal ? 'طبيعي' : 'يحتاج متابعة',
            style: TextStyle(
              color: isNormal ? green : Colors.red,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildChartCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: darkBlue.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'القراءات خلال ${selectedPeriod == 'اليوم' ? 'اليوم' : selectedPeriod}',
            style: const TextStyle(
              color: darkBlue,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: ['اليوم', 'الأسبوع', 'الشهر'].map((period) {
              final isSelected = selectedPeriod == period;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedPeriod = period;
                      });
                      loadDummyReadings();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: isSelected ? blue : lightBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          period,
                          style: TextStyle(
                            color: isSelected ? Colors.white : blue,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 155,
            width: double.infinity,
            child: CustomPaint(
              painter: ReadingChartPainter(values: chartValues),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('12 AM', style: TextStyle(color: blue, fontSize: 10)),
              Text('4 AM', style: TextStyle(color: blue, fontSize: 10)),
              Text('8 AM', style: TextStyle(color: blue, fontSize: 10)),
              Text('12 PM', style: TextStyle(color: blue, fontSize: 10)),
              Text('4 PM', style: TextStyle(color: blue, fontSize: 10)),
              Text('8 PM', style: TextStyle(color: blue, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildBottomNavigation() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'الرئيسية'},
      {'icon': Icons.favorite_rounded, 'label': 'القراءات'},
      {'icon': Icons.notifications_rounded, 'label': 'التنبيهات'},
      {'icon': Icons.person_rounded, 'label': 'الملف'},
    ];

    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(22),
        ),
        boxShadow: [
          BoxShadow(
            color: darkBlue.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = selectedNav == index;
          final item = items[index];

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedNav = index;
              });
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: isSelected ? blue : Colors.blueGrey,
                      size: 24,
                    ),
                    if (index == 2)
                      Positioned(
                        right: -7,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: red,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            '5',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item['label'] as String,
                  style: TextStyle(
                    color: isSelected ? blue : Colors.blueGrey,
                    fontSize: 10,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class BackgroundPainter extends CustomPainter {
  const BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF0F8FF),
          Color(0xFFF7FBFF),
          Color(0xFFEAF5FF),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    final topShape = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 95)
      ..cubicTo(
        size.width * 0.72,
        145,
        size.width * 0.30,
        65,
        0,
        125,
      )
      ..close();

    canvas.drawPath(
      topShape,
      Paint()..color = const Color(0xFFDCEEFF),
    );

    final wave = Path()
      ..moveTo(0, 95)
      ..cubicTo(
        size.width * 0.35,
        55,
        size.width * 0.65,
        155,
        size.width,
        100,
      )
      ..lineTo(size.width, 145)
      ..cubicTo(
        size.width * 0.65,
        190,
        size.width * 0.30,
        110,
        0,
        165,
      )
      ..close();

    canvas.drawPath(
      wave,
      Paint()..color = const Color(0xFFB9DAFF).withOpacity(0.28),
    );

    canvas.drawCircle(
      Offset(size.width + 15, 250),
      100,
      Paint()..color = const Color(0xFF70B5F5).withOpacity(0.10),
    );

    canvas.drawCircle(
      Offset(-35, size.height * 0.58),
      95,
      Paint()..color = Colors.white.withOpacity(0.35),
    );

    canvas.drawCircle(
      Offset(size.width - 10, size.height * 0.78),
      65,
      Paint()..color = const Color(0xFF4A9CEB).withOpacity(0.08),
    );
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) => false;
}

class HeartRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 7;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final lightRing = Paint()
      ..color = const Color(0xFFFFDDE2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;

    canvas.drawArc(rect, 0, math.pi * 2, false, lightRing);

    final darkRing = Paint()
      ..color = red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 1.65,
      false,
      darkRing,
    );

    final lightArc = Paint()
      ..color = const Color(0xFFFFA1AC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      math.pi * 1.15,
      math.pi * 0.25,
      false,
      lightArc,
    );
  }

  @override
  bool shouldRepaint(covariant HeartRingPainter oldDelegate) => false;
}

class MedicalHeartIcon extends StatelessWidget {
  final double size;
  final Color color;
  final bool showPulse;

  const MedicalHeartIcon({
    super.key,
    required this.size,
    required this.color,
    this.showPulse = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.favorite_rounded,
            color: color,
            size: size,
          ),
          if (showPulse)
            Positioned(
              left: size * 0.13,
              right: size * 0.13,
              child: CustomPaint(
                size: Size(size * 0.74, size * 0.28),
                painter: HeartPulsePainter(),
              ),
            )
          else
            Icon(
              Icons.add_rounded,
              color: Colors.white,
              size: size * 0.48,
            ),
        ],
      ),
    );
  }
}

class HeartPulsePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..lineTo(size.width * 0.25, size.height * 0.55)
      ..lineTo(size.width * 0.38, size.height * 0.05)
      ..lineTo(size.width * 0.53, size.height * 0.95)
      ..lineTo(size.width * 0.68, size.height * 0.42)
      ..lineTo(size.width, size.height * 0.42);

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HeartPulsePainter oldDelegate) => false;
}

class OuterPulsePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..lineTo(size.width * 0.18, size.height * 0.55)
      ..lineTo(size.width * 0.30, size.height * 0.25)
      ..lineTo(size.width * 0.42, size.height * 0.82)
      ..lineTo(size.width * 0.55, size.height * 0.05)
      ..lineTo(size.width * 0.68, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.55);

    final paint = Paint()
      ..color = blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant OuterPulsePainter oldDelegate) => false;
}

class LungsPainter extends CustomPainter {
  final Color color;

  LungsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final centerX = size.width / 2;

    final leftLung = Path()
      ..moveTo(centerX - 2, size.height * 0.22)
      ..lineTo(centerX - 2, size.height * 0.48)
      ..cubicTo(
        centerX - 10,
        size.height * 0.40,
        centerX - 12,
        size.height * 0.30,
        centerX - 19,
        size.height * 0.40,
      )
      ..cubicTo(
        centerX - 28,
        size.height * 0.56,
        centerX - 23,
        size.height * 0.80,
        centerX - 12,
        size.height * 0.78,
      )
      ..cubicTo(
        centerX - 5,
        size.height * 0.78,
        centerX - 3,
        size.height * 0.68,
        centerX - 2,
        size.height * 0.58,
      );

    final rightLung = Path()
      ..moveTo(centerX + 2, size.height * 0.22)
      ..lineTo(centerX + 2, size.height * 0.48)
      ..cubicTo(
        centerX + 10,
        size.height * 0.40,
        centerX + 12,
        size.height * 0.30,
        centerX + 19,
        size.height * 0.40,
      )
      ..cubicTo(
        centerX + 28,
        size.height * 0.56,
        centerX + 23,
        size.height * 0.80,
        centerX + 12,
        size.height * 0.78,
      )
      ..cubicTo(
        centerX + 5,
        size.height * 0.78,
        centerX + 3,
        size.height * 0.68,
        centerX + 2,
        size.height * 0.58,
      );

    canvas.drawPath(leftLung, paint);
    canvas.drawPath(rightLung, paint);

    canvas.drawLine(
      Offset(centerX, size.height * 0.15),
      Offset(centerX, size.height * 0.70),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant LungsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class ReadingChartPainter extends CustomPainter {
  final List<double> values;

  ReadingChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0;
    const right = 8.0;
    const top = 10.0;
    const bottom = 12.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final gridPaint = Paint()
      ..color = const Color(0xFFE8F0F8)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = top + (chartHeight / 3) * i;
      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );
    }

    if (values.length < 2) return;

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = left + (chartWidth / (values.length - 1)) * i;
      final y = top + chartHeight * (1 - values[i] / 100);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final middleX = (previous.dx + current.dx) / 2;

      linePath.cubicTo(
        middleX,
        previous.dy,
        middleX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height - bottom)
      ..lineTo(points.first.dx, size.height - bottom)
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x552879D8),
          Color(0x002879D8),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    final pointPaint = Paint()..color = blue;
    final whitePaint = Paint()..color = Colors.white;

    for (final point in points) {
      canvas.drawCircle(point, 4.5, pointPaint);
      canvas.drawCircle(point, 2, whitePaint);
    }
  }

  @override
  bool shouldRepaint(covariant ReadingChartPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}