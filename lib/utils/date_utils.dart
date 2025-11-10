import 'package:intl/intl.dart';

class DateUtil {
  static String formatDate(DateTime date) {
    return DateFormat('MMMM d, y').format(date);
  }
  
  static String formatDateShort(DateTime date) {
    return DateFormat('MMM d').format(date);
  }
  
  static String formatTime(DateTime time) {
    return DateFormat('h:mm a').format(time);
  }
  
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d, y - h:mm a').format(dateTime);
  }
  
  static bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
  
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
  
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }
  
  static List<DateTime> getLast7Days() {
    final List<DateTime> days = [];
    final DateTime now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final DateTime day = DateTime(now.year, now.month, now.day - i);
      days.add(day);
    }
    
    return days;
  }
  
  static List<DateTime> getLast30Days() {
    final List<DateTime> days = [];
    final DateTime now = DateTime.now();
    
    for (int i = 29; i >= 0; i--) {
      final DateTime day = DateTime(now.year, now.month, now.day - i);
      days.add(day);
    }
    
    return days;
  }
} 