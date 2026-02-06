// add_property.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _controllers = [];
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Основные контроллеры
  final titleCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final roomsCtrl = TextEditingController();
  final bedroomsCtrl = TextEditingController();
  final bathroomsCtrl = TextEditingController();
  final floorCtrl = TextEditingController();
  final totalFloorsCtrl = TextEditingController();
  final yearBuiltCtrl = TextEditingController();
  final contactNameCtrl = TextEditingController();
  final contactPhoneCtrl = TextEditingController();
  final imageCtrl = TextEditingController();

  // Выбранные значения
  String _selectedType = 'apartment';
  final List<String> _selectedAmenities = [];
  final List<String> _imageUrls = [];
  bool _isLoading = false;

  // Списки для выбора
  final List<String> _propertyTypes = [
    'apartment',
    'house',
    'commercial',
    'land',
    'villa',
    'studio'
  ];

  final Map<String, String> _propertyTypeLabels = {
    'apartment': 'Квартира',
    'house': 'Дом',
    'commercial': 'Коммерческая',
    'land': 'Земельный участок',
    'villa': 'Вилла',
    'studio': 'Студия'
  };

  final List<String> _amenitiesList = [
    'Парковка',
    'Лифт',
    'Кондиционер',
    'Балкон',
    'Телевизор',
    'Интернет',
    'Мебель',
    'Кухня',
    'Стиральная машина',
    'Холодильник',
    'Микроволновка',
    'Посудомоечная машина',
    'Отопление',
    'Гардеробная',
    'Бассейн',
    'Спортзал',
    'Охрана',
    'Детская площадка'
  ];

  @override
  void initState() {
    super.initState();
    // Инициализируем все контроллеры
    _controllers.addAll([
      titleCtrl, descriptionCtrl, priceCtrl, locationCtrl, areaCtrl,
      roomsCtrl, bedroomsCtrl, bathroomsCtrl, floorCtrl, totalFloorsCtrl,
      yearBuiltCtrl, contactNameCtrl, contactPhoneCtrl, imageCtrl
    ]);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _addProperty() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_imageUrls.isEmpty) {
      _showError('Добавьте хотя бы одно изображение');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // В реальном приложении здесь должен быть ваш токен аутентификации
      final response = await http.post(
        Uri.parse('http://localhost:5000/api/properties'),
        headers: {
          'Content-Type': 'application/json',
          // 'Authorization': 'Bearer $token'
        },
        body: json.encode({
          'title': titleCtrl.text,
          'description': descriptionCtrl.text,
          'type': _selectedType,
          'price': double.parse(priceCtrl.text),
          'location': locationCtrl.text,
          'area': double.parse(areaCtrl.text),
          'rooms': roomsCtrl.text.isNotEmpty ? int.parse(roomsCtrl.text) : null,
          'bedrooms': bedroomsCtrl.text.isNotEmpty ? int.parse(bedroomsCtrl.text) : null,
          'bathrooms': bathroomsCtrl.text.isNotEmpty ? int.parse(bathroomsCtrl.text) : null,
          'floor': floorCtrl.text.isNotEmpty ? int.parse(floorCtrl.text) : null,
          'totalFloors': totalFloorsCtrl.text.isNotEmpty ? int.parse(totalFloorsCtrl.text) : null,
          'yearBuilt': yearBuiltCtrl.text.isNotEmpty ? int.parse(yearBuiltCtrl.text) : null,
          'amenities': _selectedAmenities,
          'images': _imageUrls,
          'contactName': contactNameCtrl.text,
          'contactPhone': contactPhoneCtrl.text,
        }),
      );

      setState(() => _isLoading = false);

      if (response.statusCode == 201) {
        _showSuccess('Объявление успешно добавлено!');
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pop(context);
        });
      } else {
        final error = json.decode(response.body);
        _showError(error['message'] ?? 'Ошибка при добавлении объявления');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Ошибка подключения: $e');
    }
  }

  void _addImage() {
    if (imageCtrl.text.isNotEmpty) {
      setState(() {
        _imageUrls.add(imageCtrl.text);
        imageCtrl.clear();
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  void _toggleAmenity(String amenity) {
    setState(() {
      if (_selectedAmenities.contains(amenity)) {
        _selectedAmenities.remove(amenity);
      } else {
        _selectedAmenities.add(amenity);
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          "Добавить недвижимость",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
              ),
            ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Тип недвижимости
                  _buildSectionHeader('Тип недвижимости', cs),
                  _buildPropertyTypeSelector(cs),
                  
                  // Основная информация
                  _buildSectionHeader('Основная информация', cs),
                  _buildTextField('Название объекта', titleCtrl, Icons.title, cs, isDark),
                  const SizedBox(height: 12),
                  _buildTextArea('Описание', descriptionCtrl, cs, isDark),
                  const SizedBox(height: 12),
                  _buildTextField('Адрес', locationCtrl, Icons.location_on, cs, isDark),
                  
                  // Цена и площадь
                  _buildSectionHeader('Характеристики', cs),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField('Цена (\$)', priceCtrl, Icons.attach_money, cs, isDark,
                            keyboardType: TextInputType.number),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField('Площадь (м²)', areaCtrl, Icons.square_foot, cs, isDark,
                            keyboardType: TextInputType.number),
                      ),
                    ],
                  ),
                  
                  // Комнаты
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField('Комнат', roomsCtrl, Icons.room, cs, isDark,
                            keyboardType: TextInputType.number, optional: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField('Спален', bedroomsCtrl, Icons.bed, cs, isDark,
                            keyboardType: TextInputType.number, optional: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField('Санузлов', bathroomsCtrl, Icons.bathtub, cs, isDark,
                            keyboardType: TextInputType.number, optional: true),
                      ),
                    ],
                  ),
                  
                  // Этажи
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField('Этаж', floorCtrl, Icons.stairs, cs, isDark,
                            keyboardType: TextInputType.number, optional: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField('Всего этажей', totalFloorsCtrl, Icons.business, cs, isDark,
                            keyboardType: TextInputType.number, optional: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField('Год постройки', yearBuiltCtrl, Icons.calendar_today, cs, isDark,
                            keyboardType: TextInputType.number, optional: true),
                      ),
                    ],
                  ),
                  
                  // Удобства
                  _buildSectionHeader('Удобства', cs),
                  _buildAmenitiesGrid(cs),
                  
                  // Изображения
                  _buildSectionHeader('Изображения', cs),
                  _buildImageUploadSection(cs, isDark),
                  
                  // Контактная информация
                  _buildSectionHeader('Контактная информация', cs),
                  _buildTextField('Контактное лицо', contactNameCtrl, Icons.person, cs, isDark),
                  const SizedBox(height: 12),
                  _buildTextField('Телефон', contactPhoneCtrl, Icons.phone, cs, isDark,
                      keyboardType: TextInputType.phone),
                  
                  // Кнопка добавления
                  const SizedBox(height: 32),
                  _buildSubmitButton(cs),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: cs.primary,
        ),
      ),
    );
  }

  Widget _buildPropertyTypeSelector(ColorScheme cs) {
    return Container(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _propertyTypes.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final type = _propertyTypes[index];
          final isSelected = _selectedType == type;
          return GestureDetector(
            onTap: () => setState(() => _selectedType = type),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? cs.primary : cs.surface,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected ? cs.primary : cs.outline,
                ),
              ),
              child: Text(
                _propertyTypeLabels[type]!,
                style: TextStyle(
                  color: isSelected ? Colors.white : cs.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController ctrl,
    IconData icon,
    ColorScheme cs,
    bool isDark, {
    TextInputType keyboardType = TextInputType.text,
    bool optional = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: TextStyle(
          color: cs.onSurface,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          labelText: '$label${optional ? ' (опционально)' : ''}',
          labelStyle: TextStyle(color: cs.onSurface.withOpacity(0.6)),
          prefixIcon: Icon(icon, color: cs.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        validator: (value) {
          if (!optional && (value == null || value.isEmpty)) {
            return 'Обязательное поле';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildTextArea(String label, TextEditingController ctrl, ColorScheme cs, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: ctrl,
        maxLines: 4,
        style: TextStyle(
          color: cs.onSurface,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: cs.onSurface.withOpacity(0.6)),
          alignLabelWithHint: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Обязательное поле';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildAmenitiesGrid(ColorScheme cs) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _amenitiesList.map((amenity) {
        final isSelected = _selectedAmenities.contains(amenity);
        return FilterChip(
          label: Text(amenity),
          selected: isSelected,
          onSelected: (selected) => _toggleAmenity(amenity),
          backgroundColor: cs.surface,
          selectedColor: cs.primary.withOpacity(0.2),
          checkmarkColor: cs.primary,
          labelStyle: TextStyle(
            color: isSelected ? cs.primary : cs.onSurface,
          ),
          shape: StadiumBorder(
            side: BorderSide(
              color: isSelected ? cs.primary : cs.outline,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImageUploadSection(ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTextField('URL изображения', imageCtrl, Icons.link, cs, isDark),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: _addImage,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_imageUrls.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _imageUrls.asMap().entries.map((entry) {
              final index = entry.key;
              final url = entry.value;
              return Stack(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(url),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        if (_imageUrls.isEmpty)
          Container(
            width: double.infinity,
            height: 100,
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outline.withOpacity(0.3)), // ИСПРАВЛЕНО: убрано BorderStyle.dashed
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.image, color: cs.onSurface.withOpacity(0.3), size: 40),
                const SizedBox(height: 8),
                Text(
                  'Добавьте изображения',
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSubmitButton(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.primaryContainer],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: _isLoading ? null : _addProperty,
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                "Опубликовать объявление",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}