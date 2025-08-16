import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../models/data_state.dart';
import 'data_notifier.dart';

final dataProvider = NotifierProvider<DataNotifier, AsyncValue<DataState>>(() {
  return DataNotifier();
});

extension DataProviderExtension on WidgetRef {
  int get totalUsers => read(dataProvider.notifier).totalUsers;
  int get activeUsers => read(dataProvider.notifier).activeUsers;
  int get inactiveUsers => read(dataProvider.notifier).inactiveUsers;
}
