import 'package:flutter/material.dart';
import 'package:flutter_google_sheets_back_end/core/constants/app_constants.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/models/user_model.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/providers/data_provider.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/custom_app_bar.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/custom_error_widget.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/empty_state_widget.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/loading_widget.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/stats_cards.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/user_form_dialog.dart';
import 'package:flutter_google_sheets_back_end/features/home/views/widgets/user_list_item.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class HomeScreen extends HookConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataState = ref.watch(dataProvider);

    useEffect(() {
      Future.microtask(() => ref.read(dataProvider.notifier).loadUsers());
      return null;
    }, []);

    return Scaffold(
      appBar: CustomAppBar(
        title: AppConstants.appTitle,
        isLoading: dataState.isLoading,
        onRefresh: () => ref.read(dataProvider.notifier).loadUsers(),
      ),
      body: dataState.when(
        loading: () =>
            const LoadingWidget(message: AppConstants.loadingMessage),
        error: (error, _) => CustomErrorWidget(
          message: error.toString(),
          onRetry: () => ref.read(dataProvider.notifier).loadUsers(),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.read(dataProvider.notifier).loadUsers(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatsCards(
                  total: ref.totalUsers,
                  active: ref.activeUsers,
                  inactive: ref.inactiveUsers,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'قائمة المستخدمين',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'المجموع: ${data.users.length}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (data.users.isEmpty)
                  const EmptyStateWidget(
                    title: AppConstants.noDataMessage,
                    subtitle: 'ابدأ بإضافة مستخدم جديد',
                    icon: Icons.person_add_outlined,
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: data.users.length,
                    itemBuilder: (context, index) {
                      final user = data.users[index];
                      return UserListItem(
                        user: user,
                        onEdit: (user) => _showUserDialog(context, user: user),
                        onDelete: (user) =>
                            _showDeleteDialog(context, user, ref),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUserDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('مستخدم جديد'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  void _showUserDialog(BuildContext context, {UserModel? user}) {
    showDialog(
      context: context,
      builder: (context) => UserFormDialog(user: user),
    );
  }

  void _showDeleteDialog(BuildContext context, UserModel user, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('تأكيد الحذف'),
              content: Text('هل تريد حذف المستخدم "${user.name}"؟'),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          setState(() => isLoading = true);
                          try {
                            final success = await ref
                                .read(dataProvider.notifier)
                                .deleteUser(user.id!);
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'تم حذف المستخدم بنجاح'
                                        : 'فشل في حذف المستخدم',
                                  ),
                                  backgroundColor:
                                      success ? Colors.green : Colors.red,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('خطأ: ${e.toString()}'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } finally {
                            if (context.mounted) {
                              setState(() => isLoading = false);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('حذف'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
