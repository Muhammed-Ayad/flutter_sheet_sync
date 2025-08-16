import 'package:flutter_google_sheets_back_end/core/config/config.dart';

class AppConstants {
  static const googleScriptUrl = Config.googleScriptUrl;

  static const String appTitle = 'تطبيق Google Sheets';
  static const String loadingMessage = 'جاري تحميل البيانات...';
  static const String noDataMessage = 'لا توجد بيانات محفوظة';
  static const String errorMessage = 'حدث خطأ أثناء العملية';
  static const String successMessage = 'تمت العملية بنجاح';

  static const String activeStatus = 'Active';
  static const String inactiveStatus = 'Inactive';
  static const List<String> userStatuses = [activeStatus, inactiveStatus];
}
