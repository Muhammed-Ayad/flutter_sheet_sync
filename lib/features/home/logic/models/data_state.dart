import 'package:flutter_google_sheets_back_end/features/home/logic/models/user_model.dart';

class DataState {
  final List<UserModel> users;
  final bool isLoading;
  final String? error;

  const DataState({
    this.users = const [],
    this.isLoading = false,
    this.error,
  });

  DataState copyWith({
    List<UserModel>? users,
    bool? isLoading,
    String? error,
  }) {
    return DataState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataState &&
          runtimeType == other.runtimeType &&
          users == other.users &&
          isLoading == other.isLoading &&
          error == other.error;

  @override
  int get hashCode => Object.hash(users, isLoading, error);
}
