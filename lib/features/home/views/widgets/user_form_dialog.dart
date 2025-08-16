import 'package:flutter/material.dart';
import 'package:flutter_google_sheets_back_end/core/constants/app_constants.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/models/user_model.dart';
import 'package:flutter_google_sheets_back_end/features/home/logic/providers/data_provider.dart';
import 'package:flutter_google_sheets_back_end/core/utils/validators.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class UserFormDialog extends HookConsumerWidget {
  final UserModel? user;

  const UserFormDialog({super.key, this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nameController = useTextEditingController(text: user?.name);
    final emailController = useTextEditingController(text: user?.email);
    final phoneController =
        useTextEditingController(text: user?.phone.toString());
    final isLoading = useState(false);
    final selectedStatus = useState(user?.status ?? 'Active');
    final formKey = useMemoized(() => GlobalKey<FormState>());

    Future<void> saveUser() async {
      if (!formKey.currentState!.validate()) return;

      isLoading.value = true;

      try {
        final newUser = UserModel(
          id: user?.id,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          phone: int.tryParse(phoneController.text.trim()) ?? 0,
          status: selectedStatus.value,
          createdAt: user?.createdAt ?? DateTime.now(),
        );

        final success = user != null
            ? await ref.read(dataProvider.notifier).updateUser(newUser)
            : await ref.read(dataProvider.notifier).addUser(newUser);

        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                success
                    ? user != null
                        ? 'تم تحديث المستخدم بنجاح'
                        : 'تم إضافة المستخدم بنجاح'
                    : 'فشل في العملية',
              ),
              backgroundColor: success ? Colors.green : Colors.red,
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
        isLoading.value = false;
      }
    }

    return AlertDialog(
      title: Text(
        user != null ? 'تعديل المستخدم' : 'مستخدم جديد',
        textAlign: TextAlign.center,
      ),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'الاسم *',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: Validators.validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني *',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف *',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: Validators.validatePhone,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStatus.value,
                decoration: InputDecoration(
                  labelText: 'الحالة',
                  prefixIcon: const Icon(Icons.toggle_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: AppConstants.userStatuses
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status == 'Active' ? 'نشط' : 'غير نشط'),
                        ))
                    .toList(),
                onChanged: (value) => selectedStatus.value = value!,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isLoading.value ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: isLoading.value ? null : saveUser,
          child: isLoading.value
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(user != null ? 'تحديث' : 'حفظ'),
        ),
      ],
    );
  }
}
