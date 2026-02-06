import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/auth/data/user_model.dart';
import 'features/properties/presentation/properties_provider.dart';
import 'features/profile/presentation/edit_profile_dialog.dart';
import 'features/properties/presentation/saved_searches_screen.dart';
import 'features/profile/presentation/landlord_stats_screen.dart';
import 'features/properties/presentation/recently_viewed_screen.dart';
import 'provider.dart'; // For ThemeProvider
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final user = auth.user;

    if (user == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFAFAFA),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                elevation: 0,
                backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFAFAFA),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    "Профиль",
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          cs.primary.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Column(
                    children: [
                      // Аватар и информация
                      _buildUserInfo(cs, isDark, user, auth),
                      const SizedBox(height: 24),
                      
                      // Настройки
                      _buildSettingsSection(cs, isDark, auth, themeProvider),
                      const SizedBox(height: 24),

                      // Мои объявления (если лендлорд)
                      if (auth.isLandlord || auth.isAdmin) ...[
                        _buildMyPropertiesSection(cs, isDark),
                        const SizedBox(height: 24),
                      ],
                      
                      // Действия
                      _buildActionsSection(cs, isDark, auth),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo(ColorScheme cs, bool isDark, User user, AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: cs.onSurface.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: cs.primary.withOpacity(0.1),
                child: Text(
                  user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: cs.primary),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => _pickAndUploadImage(auth),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                user.fullName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              if (user.verificationStatus == 'verified')
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(Icons.verified, color: Colors.blue, size: 22),
                ),
            ],
          ),
          if (user.verificationStatus != 'verified')
            GestureDetector(
                onTap: () {
                    // TODO: Request Verification Dialog
                    _showVerificationDialog(context);
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    user.verificationStatus == 'pending' ? "На проверке" : "Подтвердить профиль",
                    style: TextStyle(
                      fontSize: 13,
                      color: user.verificationStatus == 'pending' ? Colors.orange : Colors.blue,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurface.withOpacity(0.5),
            ),
          ),
          if (user.city != null && user.city!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, size: 14, color: cs.onSurface.withOpacity(0.5)),
                const SizedBox(width: 4),
                Text(
                  user.city!,
                  style: TextStyle(
                    fontSize: 14,
                    color: cs.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (user.phone != null && user.phone!.isNotEmpty)
                _buildContactButton(
                  icon: Icons.phone,
                  color: Colors.green,
                  onTap: () => launchUrl(Uri.parse('tel:${user.phone}')),
                ),
              if (user.whatsapp != null && user.whatsapp!.isNotEmpty) ...[
                const SizedBox(width: 16),
                _buildContactButton(
                  icon: Icons.chat_bubble,
                  color: Colors.teal,
                  onTap: () async {
                    var whatsappUrl = "whatsapp://send?phone=${user.whatsapp}";
                    if (!await launchUrl(Uri.parse(whatsappUrl))) {
                      // Fallback for web or if app not installed
                      launchUrl(Uri.parse("https://wa.me/${user.whatsapp}"));
                    }
                  },
                ),
              ],
               const SizedBox(width: 16),
               _buildContactButton(
                  icon: Icons.email,
                  color: Colors.blue,
                  onTap: () => launchUrl(Uri.parse('mailto:${user.email}')),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: user.role == 'landlord' 
                  ? Colors.green.withOpacity(0.1)
                  : (user.role == 'admin' ? Colors.purple.withOpacity(0.1) : Colors.blue.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              user.role == 'landlord' ? 'Арендодатель' : (user.role == 'admin' ? 'Администратор' : 'Арендатор'),
              style: TextStyle(
                color: user.role == 'landlord' ? Colors.green : (user.role == 'admin' ? Colors.purple : Colors.blue),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  void _showVerificationDialog(BuildContext context) {
      final phoneCtrl = TextEditingController();
      showDialog(
          context: context, 
          builder: (context) => AlertDialog(
              title: const Text("Верификация"),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      const Text("Подтвердите номер телефона для получения статуса проверенного пользователя."),
                      const SizedBox(height: 16),
                      TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(labelText: "Номер телефона / WhatsApp"),
                      )
                  ],
              ),
              actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
                  ElevatedButton(
                      onPressed: () async {
                          final success = await Provider.of<AuthProvider>(context, listen: false)
                              .requestVerification(phoneCtrl.text);
                          
                          if (context.mounted) {
                              Navigator.pop(context);
                              if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Запрос на верификацию отправлен"))
                                  );
                              } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Ошибка при отправке запроса"))
                                  );
                              }
                          }
                      }, 
                      child: const Text("Отправить")
                  ),
              ],
          )
      );
  }

  Widget _buildSettingsSection(ColorScheme cs, bool isDark, AuthProvider auth, ThemeProvider themeProvider) {
    return _buildSection(
      title: "Настройки",
      isDark: isDark,
      cs: cs,
      children: [
        _buildSettingItem(
          Icons.person_outline,
          "Личные данные",
          "Изменить имя и контакты",
          cs,
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => const EditProfileDialog(),
            );
          },
        ),
        _buildSettingItem(
          Icons.dark_mode_outlined,
          "Темная тема",
          themeProvider.mode == ThemeMode.dark ? "Включена" : "Выключена",
          cs,
          onTap: themeProvider.toggleTheme,
        ),
        _buildSettingItem(
          Icons.language_outlined,
          "Язык",
          "Русский",
          cs,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildMyPropertiesSection(ColorScheme cs, bool isDark) {
    return _buildSection(
      title: "Мои объявления",
      isDark: isDark,
      cs: cs,
      children: [
        _buildSettingItem(
          Icons.home_work_outlined,
          "Управление жильем",
          "Редактирование и удаление",
          cs,
          onTap: () {
            // TODO: Navigate to owner properties screen
          },
        ),
      ],
    );
  }

  Widget _buildActionsSection(ColorScheme cs, bool isDark, AuthProvider auth) {
    return _buildSection(
      title: "Аккаунт",
      isDark: isDark,
      cs: cs,
      children: [
        _buildSettingItem(
          Icons.bookmark_outline,
          "Сохранённые поиски",
          "Любимые фильтры",
          cs,
          onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavedSearchesScreen()),
              );
          },
        ),
        if (auth.isLandlord || auth.isAdmin)
          _buildSettingItem(
            Icons.analytics_outlined,
            "Аналитика",
            "Статистика объявлений",
            cs,
            onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LandlordStatsScreen()),
              );
            },
          ),
        if (auth.isAdmin)
          _buildSettingItem(
            Icons.admin_panel_settings_outlined,
            "Панель управления",
            "Модерация и пользователи",
            cs,
            onTap: () => Navigator.pushNamed(context, "/admin"),
          ),
        _buildSettingItem(
          Icons.help_outline,
          "Центр помощи",
          "Поддержка 24/7",
          cs,
          onTap: () {},
        ),
        _buildSettingItem(
          Icons.history,
          "История просмотров",
          "Недавно просмотренные",
          cs,
          onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RecentlyViewedScreen()),
              );
          },
        ),
        _buildSettingItem(
          Icons.logout_outlined,
          "Выйти",
          "",
          cs,
          isLogout: true,
          onTap: () async {
            await auth.logout();
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSection({required String title, required bool isDark, required ColorScheme cs, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: cs.onSurface.withOpacity(0.4),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.03) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: cs.onSurface.withOpacity(0.08),
              width: 1,
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String value, ColorScheme cs, {bool isLogout = false, VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isLogout ? Colors.red.withOpacity(0.1) : cs.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: isLogout ? Colors.red : cs.primary),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout ? Colors.red : cs.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      subtitle: value.isNotEmpty ? Text(
        value,
        style: TextStyle(color: cs.onSurface.withOpacity(0.4), fontSize: 13),
      ) : null,
      trailing: isLogout ? null : Icon(Icons.chevron_right, size: 20, color: cs.onSurface.withOpacity(0.2)),
      onTap: onTap,
    );
  }

  Future<void> _pickAndUploadImage(AuthProvider auth) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Загрузка фото...')),
      );

      final url = await auth.uploadAvatar(image.path);
      if (url != null) {
        await auth.updateProfile(avatar: url);
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Фото успешно обновлено'), backgroundColor: Colors.green),
          );
        }
      } else {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ошибка загрузки фото'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}
