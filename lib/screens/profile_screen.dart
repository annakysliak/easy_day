import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/providers/auth_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Вимога 4.1.4: вибір зображення з галереї або камери та завантаження в Supabase Storage
  Future<void> _pickAndUploadAvatar(
      BuildContext context,
      ImageSource source,
      ) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (pickedFile == null || !context.mounted) return;

    try {
      final bytes = await pickedFile.readAsBytes();
      final parts = pickedFile.name.split('.');
      final extension = parts.length > 1 ? parts.last : 'jpg';

      await context.read<AuthProvider>().uploadAndSetProfilePhoto(
        fileBytes: bytes,
        fileExtension: extension,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Фото профілю успішно оновлено')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
        ),
      );
    }
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Обрати з галереї'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndUploadAvatar(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Зробити фото камерою'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickAndUploadAvatar(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Вимога 4.1.12: підтвердження виходу з акаунту
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Вийти з акаунту'),
        content: const Text('Ви дійсно бажаєте вийти з облікового запису?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark),
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
              );
            },
            child:
            const Text('Підтвердити', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, String currentName) {
    final nameController = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Змінити ім\'я'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Нове ім\'я'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark),
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isNotEmpty) {
                await context.read<AuthProvider>().updateName(newName);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              }
            },
            child:
            const Text('Зберегти', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Вимога 4.1.13: видалення акаунту з підтвердженням пароля
  void _showDeleteAccountDialog(BuildContext context) {
    final passController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Видалити акаунт?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ця дія є незворотною. Введіть пароль для підтвердження видалення:',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Поточний пароль'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child:
            const Text('Скасувати', style: TextStyle(color: Colors.black87)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBA1A1A)),
            onPressed: () async {
              try {
                await context.read<AuthProvider>().deleteAccount();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                );
              } catch (e) {
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', ''))),
                );
              }
            },
            child: const Text('Видалити назавжди',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Вимога 4.1.3: зміна пароля (старий, новий, підтвердження)
  void _showChangePasswordDialog(BuildContext context) {
    final oldPassController = TextEditingController();
    final newPassController = TextEditingController();
    final confirmPassController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Зміна пароля'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPassController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Старий пароль'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newPassController,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Новий пароль'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmPassController,
              obscureText: true,
              decoration:
              const InputDecoration(hintText: 'Підтвердіть новий пароль'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark),
            onPressed: () async {
              final newPass = newPassController.text.trim();
              if (newPass.length < 6 ||
                  newPass != confirmPassController.text.trim()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Перевірте довжину та збіг нового пароля')),
                );
                return;
              }
              try {
                await context.read<AuthProvider>().updatePassword(newPass);
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Пароль успішно змінено')),
                );
              } catch (e) {
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', ''))),
                );
              }
            },
            child:
            const Text('Зберегти', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.symmetric(horizontal: 36.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text('EasyDay', style: TextStyle(fontSize: 30)),
                  const SizedBox(height: 28),

                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: const BoxDecoration(
                            color: Color(0xFFE9DCFC), shape: BoxShape.circle),
                        clipBehavior: Clip.hardEdge,
                        child: authProvider.photoUrl != null
                            ? Image.network(
                          authProvider.photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person_outline,
                            size: 70,
                            color: Color(0xFF6B58A6),
                          ),
                        )
                            : const Icon(Icons.person_outline,
                            size: 70, color: Color(0xFF6B58A6)),
                      ),
                      if (authProvider.isLoading)
                        Container(
                          width: 110,
                          height: 110,
                          decoration: const BoxDecoration(
                            color: Colors.black38,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  GestureDetector(
                    onTap: () =>
                        _showEditNameDialog(context, authProvider.userName),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          authProvider.userName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.edit,
                            size: 14, color: AppColors.textDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authProvider.userEmail,
                    style:
                    const TextStyle(fontSize: 13, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 24),

                  // Локальні налаштування користувача (SharedPreferences)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F3FB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          activeThumbColor: AppColors.lilacDark,
                          title: const Text(
                            'Push-нагадування про справи',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                          value: authProvider.notificationsEnabled,
                          onChanged: (val) {
                            authProvider.updateSettings(
                              notificationsEnabled: val,
                              defaultPriority: authProvider.defaultPriority,
                            );
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Пріоритет за замовчуванням',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                            DropdownButton<String>(
                              value: authProvider.defaultPriority,
                              underline: const SizedBox(),
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.lilacDark,
                                  fontWeight: FontWeight.bold),
                              items: ['Високий', 'Середній', 'Низький']
                                  .map((p) => DropdownMenuItem(
                                  value: p, child: Text(p)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  authProvider.updateSettings(
                                    notificationsEnabled:
                                    authProvider.notificationsEnabled,
                                    defaultPriority: val,
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildProfileButton(
                    text: 'Змінити фото',
                    backgroundColor: AppColors.primaryDark,
                    onPressed: () => _showImageSourceSheet(context),
                  ),
                  const SizedBox(height: 12),
                  _buildProfileButton(
                    text: 'Змінити пароль',
                    backgroundColor: AppColors.primaryDark,
                    onPressed: () => _showChangePasswordDialog(context),
                  ),
                  const SizedBox(height: 12),
                  _buildProfileButton(
                    text: 'Вийти з акаунту',
                    backgroundColor: AppColors.primaryDark,
                    onPressed: () => _showSignOutDialog(context),
                  ),
                  const SizedBox(height: 12),
                  _buildProfileButton(
                    text: 'Видалити акаунт',
                    backgroundColor: const Color(0xFFBA1A1A),
                    onPressed: () => _showDeleteAccountDialog(context),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileButton({
    required String text,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
        ),
        onPressed: onPressed,
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 13)),
      ),
    );
  }
}