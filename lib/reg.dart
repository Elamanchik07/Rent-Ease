// reg.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/presentation/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool obscure = true;
  bool agreeTerms = false;
  String selectedRole = 'tenant'; // 'tenant' or 'landlord'

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!agreeTerms) {
      _showSnackBar('Пожалуйста, согласитесь с условиями использования', isError: true);
      return;
    }

    if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty || passCtrl.text.isEmpty) {
      _showSnackBar('Пожалуйста, заполните все поля', isError: true);
      return;
    }

    final emailRegex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    if (!emailRegex.hasMatch(emailCtrl.text)) {
      _showSnackBar('Пожалуйста, введите корректный email', isError: true);
      return;
    }

    if (passCtrl.text.length < 8) {
      _showSnackBar('Пароль должен содержать минимум 8 символов', isError: true);
      return;
    }

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(
      fullName: nameCtrl.text,
      email: emailCtrl.text,
      password: passCtrl.text,
      role: selectedRole,
      acceptedTerms: agreeTerms,
    );

    if (!mounted) return;

    if (success) {
      _showSnackBar('Регистрация успешна! Добро пожаловать!', isError: false);
      // Navigate to home
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, "/home");
        }
      });
    } else {
      _showSnackBar(authProvider.errorMessage ?? 'Ошибка регистрации', isError: true);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Условия использования',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    _getTermsOfServiceText(),
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTermsOfServiceText() {
    return '''
Пользовательское соглашение RentEase

Дата вступления в силу: 31 января 2026 г.

Добро пожаловать в RentEase! Используя наше приложение, вы соглашаетесь соблюдать настоящие Условия пользования.

1. Общие положения
• Сервис предназначен для поиска и размещения объявлений об аренде недвижимости.
• Регистрируясь, вы подтверждаете, что вам исполнилось 18 лет.
• Вы обязуетесь предоставлять только правдивую и актуальную информацию.

2. Публикация объявлений
• Достоверность данных: Все объявления должны содержать правдивую информацию о недвижимости.
• Запрещено:
  - Публиковать фальшивые объявления.
  - Использовать чужие фотографии без разрешения.
  - Размещать спам или рекламу сторонних услуг.
• Модерация: Все объявления проходят проверку администрацией.

3. Ответственность
• Вы несёте полную ответственность за содержание своих объявлений.
• RentEase не несёт ответственности за сделки между пользователями.
• Мы не гарантируем качество или юридическую чистоту недвижимости.

4. Запрет мошенничества
• Строго запрещено:
  - Обманывать пользователей.
  - Требовать предоплату без предоставления услуг.
  - Использовать платформу для незаконных целей.
• Последствия: Нарушители будут немедленно заблокированы.

5. Обработка персональных данных
• Мы собираем и обрабатываем ваши данные (email, телефон, город) для обеспечения работы сервиса.
• Ваши данные:
  - Используются только для связи между арендаторами и арендодателями.
  - Не передаются третьим лицам без вашего согласия.
  - Защищены современными методами шифрования.

6. Блокировка аккаунтов
Администрация оставляет за собой право заблокировать аккаунт в случае:
• Нарушения данных Условий.
• Размещения запрещённого контента.
• Жалоб от других пользователей.
• Подозрительной активности.

7. Изменение условий
Мы оставляем за собой право изменять данные Условия в любое время.

Принимая данные Условия, вы соглашаетесь с правилами использования RentEase.

Если у вас есть вопросы, свяжитесь с нами: support@rentease.kz
''';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();
    final isLoading = authProvider.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),
                // Логотип
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: cs.primary.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.home_rounded,
                    size: 32,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Заголовок
                Text(
                  "Создать аккаунт",
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Присоединяйтесь к RentEase",
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.5),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Выбор роли
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildRoleButton(
                          'Арендатор',
                          'tenant',
                          cs,
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildRoleButton(
                          'Арендодатель',
                          'landlord',
                          cs,
                          isDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Поля ввода
                _buildTextField(
                  controller: nameCtrl,
                  label: "Полное имя",
                  icon: Icons.person_outline,
                  cs: cs,
                  isDark: isDark,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: emailCtrl,
                  label: "Email",
                  icon: Icons.alternate_email,
                  cs: cs,
                  isDark: isDark,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: passCtrl,
                  label: "Пароль",
                  icon: Icons.lock_outline,
                  cs: cs,
                  isDark: isDark,
                  obscure: obscure,
                  onToggleObscure: () => setState(() => obscure = !obscure),
                ),
                const SizedBox(height: 16),
                
                // Согласие с условиями
                Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: agreeTerms,
                        onChanged: (val) => setState(() => agreeTerms = val ?? false),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        children: [
                          Text(
                            "Я согласен с ",
                            style: TextStyle(
                              color: cs.onSurface.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                          GestureDetector(
                            onTap: _showTermsOfService,
                            child: Text(
                              "условиями использования",
                              style: TextStyle(
                                color: cs.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                
                // Кнопка регистрации
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: isLoading ? null : _register,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            "Зарегистрироваться",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Вход
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Уже есть аккаунт? ",
                      style: TextStyle(
                        color: cs.onSurface.withOpacity(0.6),
                        fontSize: 15,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Войти",
                        style: TextStyle(
                          color: cs.primary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleButton(String label, String role, ColorScheme cs, bool isDark) {
    final isSelected = selectedRole == role;
    return GestureDetector(
      onTap: () => setState(() => selectedRole = role),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? cs.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : cs.onSurface.withOpacity(0.6),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ColorScheme cs,
    required bool isDark,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.03)
            : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.onSurface.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: TextStyle(
          color: cs.onSurface,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: cs.onSurface.withOpacity(0.5),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(
            icon,
            color: cs.onSurface.withOpacity(0.4),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          suffixIcon: onToggleObscure != null
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: cs.onSurface.withOpacity(0.4),
                    size: 20,
                  ),
                  onPressed: onToggleObscure,
                )
              : null,
        ),
      ),
    );
  }
}