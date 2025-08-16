import 'package:flutter_google_sheets_back_end/features/home/logic/models/user_model.dart';

class UserStatistics {
  static int getTotalUsers(List<UserModel> users) => users.length;

  static int getActiveUsers(List<UserModel> users) =>
      users.where((u) => u.status == 'Active').length;

  static int getInactiveUsers(List<UserModel> users) =>
      users.where((u) => u.status == 'Inactive').length;
}
