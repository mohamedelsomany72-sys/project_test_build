final Map<String, dynamic> dummyReadingResponse = {
  "success": true,
  "period": "day",

  "latest": {
    "heart_rate": 120,
    "oxygen_level": 98,
    "temperature": 36.8,
    "respiratory_rate": 17
  },

  "status": {
    "overall": "normal",
    "statuses": {
      "heart_rate": "high",
      "oxygen_level": "normal",
      "temperature": "normal",
      "respiratory_rate": "normal"
    }
  },

  "readings": [
  {"heart_rate": 60},
  {"heart_rate": 90},
  {"heart_rate": 110},
  {"heart_rate": 75},
  {"heart_rate": 120},
  {"heart_rate": 85},
  {"heart_rate": 65}
],

  "total": 7
};
final Map<String, List<double>> dummyChartDataByPeriod = {
  'اليوم': [60, 90, 110, 75, 120, 85, 65],

  'الأسبوع': [72, 80, 95, 68, 88, 105, 76],

  'الشهر': [65, 78, 82, 90, 74, 100, 85, 70, 95, 110, 80, 72],
};