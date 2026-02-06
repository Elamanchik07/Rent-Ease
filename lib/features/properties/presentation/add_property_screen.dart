import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'properties_provider.dart';
import '../../../../core/constants/kazakhstan_data.dart';
import '../../map/location_picker_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  final _formKeys = List.generate(5, (_) => GlobalKey<FormState>());
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  // Controllers
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _roomsController = TextEditingController();
  final _floorController = TextEditingController();
  final _totalFloorsController = TextEditingController();
  final List<TextEditingController> _imageControllers = [TextEditingController()];

  // Dropdowns
  String _selectedType = 'apartment';
  String _selectedCurrency = '₸';
  String _selectedRentalType = 'long-term';
  bool _isFurnished = false;
  bool _petsAllowed = false;
  
  // Detailed Amenities
  bool _hasWifi = false;
  bool _hasAC = false;
  bool _hasBalcony = false;
  bool _hasElevator = false;
  bool _hasParking = false;
  bool _kidsAllowed = false;

  LatLng? _selectedCoordinates;
  String? _addressText;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animController);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _addressController.dispose();
    _areaController.dispose();
    _roomsController.dispose();
    _floorController.dispose();
    _totalFloorsController.dispose();
    for (var c in _imageControllers) c.dispose();
    super.dispose();
  }

  void _goToNextStep() {
    if (_formKeys[_currentStep].currentState?.validate() ?? false) {
      if (_currentStep < 4) {
        setState(() {
          _currentStep++;
          _animController.reset();
          _animController.forward();
        });
      } else {
        _submitProperty();
      }
    }
  }

  void _goToPreviousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _animController.reset();
        _animController.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Новое объявление",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF8F9FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Custom Step Indicator
          _buildStepIndicator(cs, isDark),
          
          // Content
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildCurrentStepContent(cs, isDark),
              ),
            ),
          ),

          // Bottom Navigation
          _buildBottomNav(cs, isDark),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(ColorScheme cs, bool isDark) {
    final steps = ['Основное', 'Адрес', 'Детали', 'Удобства', 'Фото'];
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;
          
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isCompleted || isActive
                              ? cs.primary
                              : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: isCompleted
                              ? const Icon(Icons.check, color: Colors.white, size: 16)
                              : Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    color: isActive
                                        ? Colors.white
                                        : cs.onSurface.withOpacity(0.4),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                          color: isActive
                              ? cs.primary
                              : cs.onSurface.withOpacity(0.5),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (index < steps.length - 1)
                  Container(
                    width: 8,
                    height: 2,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? cs.primary
                          : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentStepContent(ColorScheme cs, bool isDark) {
    switch (_currentStep) {
      case 0:
        return Form(key: _formKeys[0], child: _buildBasicInfoStep(cs, isDark));
      case 1:
        return Form(key: _formKeys[1], child: _buildLocationStep(cs, isDark));
      case 2:
        return Form(key: _formKeys[2], child: _buildDetailsStep(cs, isDark));
      case 3:
        return Form(key: _formKeys[3], child: _buildFeaturesStep(cs, isDark));
      case 4:
        return Form(key: _formKeys[4], child: _buildImagesStep(cs, isDark));
      default:
        return const SizedBox();
    }
  }

  Widget _buildBasicInfoStep(ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Основная информация",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Заполните основные данные о вашей недвижимости",
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 24),
        _buildModernTextField(
          controller: _titleController,
          label: 'Заголовок объявления',
          hint: 'Например: Квартира 2к в центре города',
          icon: Icons.title,
          validator: (v) => v!.isEmpty ? 'Введите заголовок' : null,
          cs: cs,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        _buildModernTextField(
          controller: _descController,
          label: 'Описание',
          hint: 'Подробно опишите недвижимость, её особенности...',
          icon: Icons.description,
          maxLines: 5,
          validator: (v) => v!.isEmpty ? 'Введите описание' : null,
          cs: cs,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        _buildModernDropdown(
          label: 'Тип недвижимости',
          value: _selectedType,
          icon: Icons.home_work,
          items: const [
            DropdownMenuItem(value: 'apartment', child: Text('🏢 Квартира')),
            DropdownMenuItem(value: 'house', child: Text('🏡 Дом/Коттедж')),
            DropdownMenuItem(value: 'commercial', child: Text('🏪 Коммерческая')),
            DropdownMenuItem(value: 'land', child: Text('🌳 Участок')),
            DropdownMenuItem(value: 'garage', child: Text('🚗 Гараж')),
            DropdownMenuItem(value: 'office', child: Text('💼 Офис')),
            DropdownMenuItem(value: 'warehouse', child: Text('🏭 Склад')),
          ],
          onChanged: (val) => setState(() => _selectedType = val!),
          cs: cs,
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildLocationStep(ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Местоположение",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Укажите точный адрес объекта",
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 24),
        _buildModernDropdown(
          label: 'Город',
          value: _cityController.text.isNotEmpty && KazakhstanData.cities.contains(_cityController.text) 
              ? _cityController.text 
              : (KazakhstanData.cities.isNotEmpty ? KazakhstanData.cities.first : ''), // Default to first or empty
          icon: Icons.location_city,
          items: KazakhstanData.cities.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (val) {
             setState(() {
                _cityController.text = val!;
                _districtController.clear();
             });
          },
          cs: cs,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        _buildModernDropdown(
          label: 'Район',
          value: _districtController.text.isNotEmpty && KazakhstanData.getDistricts(_cityController.text).contains(_districtController.text)
              ? _districtController.text 
              : (_cityController.text.isNotEmpty && KazakhstanData.getDistricts(_cityController.text).isNotEmpty 
                  ? KazakhstanData.getDistricts(_cityController.text).first 
                  : ''),
          icon: Icons.place,
          items: _cityController.text.isNotEmpty 
              ? KazakhstanData.getDistricts(_cityController.text).map((e) => DropdownMenuItem(value: e, child: Text(e))).toList()
              : [],
          onChanged: (val) => setState(() => _districtController.text = val ?? ''),
          cs: cs,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        _buildModernTextField(
          controller: _addressController,
          label: 'Адрес',
          hint: 'Улица, номер дома',
          icon: Icons.home,
          validator: (v) => v!.isEmpty ? 'Введите адрес' : null,
          cs: cs,
          isDark: isDark,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LocationPickerScreen(),
                ),
              );

              if (result != null && result is Map) {
                setState(() {
                  _selectedCoordinates = LatLng(result['lat'], result['lng']);
                  _addressText = result['address'];
                  if (_addressText != null && _addressText!.isNotEmpty) {
                    _addressController.text = _addressText!;
                   
                    // Try to parse city
                    // This is simple parsing, ideally backend should respond with components
                     for (var city in KazakhstanData.cities) {
                        if (_addressText!.contains(city)) {
                           _cityController.text = city;
                           break;
                        }
                     }
                  }
                });
              }
            },
            icon: const Icon(Icons.map),
            label: Text(_selectedCoordinates != null ? 'Изменить точку на карте' : 'Указать на карте'),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        if (_selectedCoordinates != null)
           Padding(
             padding: const EdgeInsets.only(top: 8.0),
             child: Row(
               children: [
                 const Icon(Icons.check_circle, size: 16, color: Colors.green),
                 const SizedBox(width: 8),
                 Text(
                   'Координаты выбраны',
                   style: TextStyle(color: Colors.green, fontSize: 13),
                 )
               ],
             ),
           )
      ],
    );
  }

  Widget _buildDetailsStep(ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Детали недвижимости",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Укажите характеристики объекта",
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildModernTextField(
                controller: _priceController,
                label: 'Цена',
                hint: '100000',
                icon: Icons.payments,
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || int.tryParse(v) == null) ? 'Введите цену' : null,
                cs: cs,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModernDropdown(
                label: 'Валюта',
                value: _selectedCurrency,
                items: const [
                  DropdownMenuItem(value: '₸', child: Text('₸')),
                  DropdownMenuItem(value: '\$', child: Text('\$')),
                  DropdownMenuItem(value: '€', child: Text('€')),
                  DropdownMenuItem(value: '₽', child: Text('₽')),
                ],
                onChanged: (val) => setState(() => _selectedCurrency = val!),
                cs: cs,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildModernDropdown(
          label: 'Тип аренды',
          value: _selectedRentalType,
          icon: Icons.calendar_today,
          items: const [
            DropdownMenuItem(value: 'long-term', child: Text('📅 Долгосрочно')),
            DropdownMenuItem(value: 'daily', child: Text('☀️ Посуточно')),
          ],
          onChanged: (val) => setState(() => _selectedRentalType = val!),
          cs: cs,
          isDark: isDark,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildModernTextField(
                controller: _roomsController,
                label: 'Комнаты',
                hint: '2',
                icon: Icons.meeting_room,
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || int.tryParse(v) == null) ? 'Укажите' : null,
                cs: cs,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModernTextField(
                controller: _areaController,
                label: 'Площадь (м²)',
                hint: '65',
                icon: Icons.square_foot,
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || int.tryParse(v) == null) ? 'Укажите' : null,
                cs: cs,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildModernTextField(
                controller: _floorController,
                label: 'Этаж',
                hint: '5',
                icon: Icons.layers,
                keyboardType: TextInputType.number,
                cs: cs,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildModernTextField(
                controller: _totalFloorsController,
                label: 'Этажность',
                hint: '9',
                icon: Icons.apartment,
                keyboardType: TextInputType.number,
                cs: cs,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeaturesStep(ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Удобства",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Отметьте особенности недвижимости",
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 24),
        
        // Detailed Amenities Grid
        _buildAmenityCheckbox("Wi-Fi", Icons.wifi, _hasWifi, (val) => setState(() => _hasWifi = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Мебель", Icons.chair, _isFurnished, (val) => setState(() => _isFurnished = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Кондиционер", Icons.ac_unit, _hasAC, (val) => setState(() => _hasAC = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Балкон", Icons.balcony, _hasBalcony, (val) => setState(() => _hasBalcony = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Лифт", Icons.elevator, _hasElevator, (val) => setState(() => _hasElevator = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Парковка", Icons.local_parking, _hasParking, (val) => setState(() => _hasParking = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Можно с животными", Icons.pets, _petsAllowed, (val) => setState(() => _petsAllowed = val!), cs, isDark),
        const SizedBox(height: 12),
        _buildAmenityCheckbox("Подходит для детей", Icons.child_care, _kidsAllowed, (val) => setState(() => _kidsAllowed = val!), cs, isDark),
      ],
    );
  }

  Widget _buildAmenityCheckbox(String label, IconData icon, bool value, ValueChanged<bool?> onChanged, ColorScheme cs, bool isDark) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: value ? cs.primary.withOpacity(0.1) : (isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? cs.primary : cs.onSurface.withOpacity(0.08),
            width: value ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: value ? cs.primary : cs.onSurface.withOpacity(0.5), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: value ? FontWeight.w600 : FontWeight.w500,
                  color: value ? cs.primary : cs.onSurface,
                ),
              ),
            ),
            Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: cs.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesStep(ColorScheme cs, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Фотографии",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Добавьте ссылки на фотографии (минимум 1)",
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(_imageControllers.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildModernTextField(
                    controller: _imageControllers[index],
                    label: 'URL фото ${index + 1}',
                    hint: 'https://example.com/image.jpg',
                    icon: Icons.image,
                     validator: (v) => (index == 0 && (v == null || v.isEmpty)) ? 'Добавьте хотя бы одно фото' : null,
                    cs: cs,
                    isDark: isDark,
                  ),
                ),
                if (index > 0)
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                    onPressed: () {
                      setState(() {
                         _imageControllers[index].dispose();
                        _imageControllers.removeAt(index);
                      });
                    },
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _imageControllers.add(TextEditingController());
            });
          },
          icon: const Icon(Icons.add_photo_alternate),
          label: const Text("Добавить еще фото"),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.primary.withOpacity(0.1),
                cs.primary.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.primary.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.preview, color: cs.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Предпросмотр объявления",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildPreviewItem("Заголовок", _titleController.text.isEmpty ? "Не указан" : _titleController.text, cs),
              _buildPreviewItem("Город", _cityController.text.isEmpty ? "Не указан" : _cityController.text, cs),
              _buildPreviewItem("Цена", "${_priceController.text.isEmpty ? '0' : _priceController.text} $_selectedCurrency", cs),
              _buildPreviewItem("Площадь", "${_areaController.text.isEmpty ? '0' : _areaController.text} м²", cs),
              _buildPreviewItem("Комнаты", _roomsController.text.isEmpty ? "Не указано" : _roomsController.text, cs),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewItem(String label, String value, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              "$label:",
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurface.withOpacity(0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    required ColorScheme cs,
    required bool isDark,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        color: cs.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: cs.primary, size: 20) : null,
        labelStyle: TextStyle(
          color: cs.onSurface.withOpacity(0.6),
          fontWeight: FontWeight.w500,
        ),
        hintStyle: TextStyle(
          color: cs.onSurface.withOpacity(0.3),
        ),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.onSurface.withOpacity(0.08), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildModernDropdown({
    required String label,
    required String value,
    IconData? icon,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
    required ColorScheme cs,
    required bool isDark,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, color: cs.primary, size: 20) : null,
        labelStyle: TextStyle(
          color: cs.onSurface.withOpacity(0.6),
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.onSurface.withOpacity(0.08), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: items,
      onChanged: onChanged,
      dropdownColor: isDark ? const Color(0xFF1F1F1F) : Colors.white,
      style: TextStyle(
        color: cs.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildModernCheckbox({
    required String label,
    required String subtitle,
    required IconData icon,
    required bool value,
    required void Function(bool?) onChanged,
    required ColorScheme cs,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: value ? cs.primary : cs.onSurface.withOpacity(0.08),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: value ? cs.primary.withOpacity(0.15) : cs.onSurface.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: value ? cs.primary : cs.onSurface.withOpacity(0.4),
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? cs.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: value ? cs.primary : cs.onSurface.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: value
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(ColorScheme cs, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _goToPreviousStep,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: BorderSide(color: cs.onSurface.withOpacity(0.2), width: 1.5),
                  ),
                  child: Text(
                    "Назад",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              flex: _currentStep == 0 ? 1 : 2,
              child: ElevatedButton(
                onPressed: _goToNextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  _currentStep == 4 ? "Опубликовать" : "Далее",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitProperty() async {
    final provider = context.read<PropertiesProvider>();

    final data = {
      'title': _titleController.text,
      'description': _descController.text,
      'type': _selectedType,
      'price': int.tryParse(_priceController.text) ?? 0,
      'city': _cityController.text,
      'district': _districtController.text.isNotEmpty ? _districtController.text : null,
      'address': _addressController.text,
      'area': int.tryParse(_areaController.text),
      'rooms': int.tryParse(_roomsController.text),
      'floor': _floorController.text.isNotEmpty ? int.tryParse(_floorController.text) : null,
      'totalFloors': _totalFloorsController.text.isNotEmpty ? int.tryParse(_totalFloorsController.text) : null,
      'currency': _selectedCurrency,
      'rentalType': _selectedRentalType,
      'isFurnished': _isFurnished,
      'petsAllowed': _petsAllowed,
      'petsAllowed': _petsAllowed,
      'images': _imageControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList(),
      if (_selectedCoordinates != null)
        'coordinates': {
           'lat': _selectedCoordinates!.latitude,
           'lng': _selectedCoordinates!.longitude,
        },
       if (_addressText != null) 'addressText': _addressText,
      if (_imageControllers.every((c) => c.text.isEmpty)) // Fallback if somehow empty
        'images': ['https://placehold.co/600x400'],
    };

    final success = await provider.addProperty(data);
    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text("Объявление успешно добавлено!"),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(provider.errorMessage ?? "Ошибка добавления")),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
