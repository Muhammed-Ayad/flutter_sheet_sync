import 'package:flutter_google_sheets_back_end/core/utils/user_statistics.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/models/data_state.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/models/user_model.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/providers/google_sheets_service_provider.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/services/google_sheets_service.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class DataNotifier extends Notifier<AsyncValue<DataState>> {
  late final GoogleSheetsService _repository;

  @override
  AsyncValue<DataState> build() {
    _repository = ref.read(googleSheetsServiceProvider);
    loadUsers();
    return const AsyncValue.data(DataState());
  }

  @override
  bool updateShouldNotify(
      AsyncValue<DataState> previous, AsyncValue<DataState> next) {
    if (previous.isLoading && !next.isLoading) return true;
    if (previous.hasError != next.hasError) return true;

    final prevUsers = previous.valueOrNull?.users ?? [];
    final nextUsers = next.valueOrNull?.users ?? [];

    return prevUsers.length != nextUsers.length ||
        !_listsEqual(prevUsers, nextUsers);
  }

  bool _listsEqual(List<UserModel> list1, List<UserModel> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i].id != list2[i].id) return false;
    }
    return true;
  }

  int get totalUsers =>
      UserStatistics.getTotalUsers(state.valueOrNull?.users ?? []);

  int get activeUsers =>
      UserStatistics.getActiveUsers(state.valueOrNull?.users ?? []);

  int get inactiveUsers =>
      UserStatistics.getInactiveUsers(state.valueOrNull?.users ?? []);

  Future<void> loadUsers() async {
    state = const AsyncValue.loading();

    try {
      final users = await _repository.getAllUsers();
      state = AsyncValue.data(DataState(users: users));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> addUser(UserModel user) async {
    final currentState = state.valueOrNull;
    if (currentState == null) return false;

    state = AsyncValue.data(currentState.copyWith(isLoading: true));

    try {
      final success = await _repository.addUser(user);
      if (success) {
        await loadUsers();
        return true;
      }

      state = AsyncValue.data(currentState.copyWith(isLoading: false));
      return false;
    } catch (error) {
      state = AsyncValue.data(
        currentState.copyWith(
          isLoading: false,
          error: error.toString(),
        ),
      );
      return false;
    }
  }

  Future<bool> updateUser(UserModel user) async {
    final currentState = state.valueOrNull;
    if (currentState == null) return false;

    state = AsyncValue.data(currentState.copyWith(isLoading: true));

    try {
      final success = await _repository.updateUser(user);
      if (success) {
        await loadUsers();
        return true;
      }

      state = AsyncValue.data(currentState.copyWith(isLoading: false));
      return false;
    } catch (error) {
      state = AsyncValue.data(
        currentState.copyWith(
          isLoading: false,
          error: error.toString(),
        ),
      );
      return false;
    }
  }

  Future<bool> deleteUser(String id) async {
    final currentState = state.valueOrNull;
    if (currentState == null) return false;

    state = AsyncValue.data(currentState.copyWith(isLoading: true));

    try {
      final success = await _repository.deleteUser(id);
      if (success) {
        final updatedUsers =
            currentState.users.where((user) => user.id != id).toList();

        state = AsyncValue.data(
          currentState.copyWith(
            users: updatedUsers,
            isLoading: false,
          ),
        );
        return true;
      }

      state = AsyncValue.data(currentState.copyWith(isLoading: false));
      return false;
    } catch (error) {
      state = AsyncValue.data(
        currentState.copyWith(
          isLoading: false,
          error: error.toString(),
        ),
      );
      return false;
    }
  }

  void clearError() {
    final currentState = state.valueOrNull;
    if (currentState?.error != null) {
      state = AsyncValue.data(currentState!.copyWith(error: null));
    }
  }

  Future<void> refresh() => loadUsers();
}
