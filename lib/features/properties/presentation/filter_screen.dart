import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/kazakhstan_data.dart';
import 'properties_provider.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  // Controllers and State
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  String? _selectedType;
  String? _selectedRentalType;
  RangeValues _priceRange = const RangeValues(0, 5000000); // Increased max
  RangeValues _areaRange = const RangeValues(0, 1000); // Increased max
  RangeValues _floorRange = const RangeValues(1, 50); // Increased max
  final List<int> _selectedRooms = [];
  bool? _isFurnished;
  bool? _petsAllowed;
  bool _withPhotos = false;

  // Expanded Property Types
  final List<String> _types = [
    'apartment',
    'house', 
    'commercial', 
    'land', 
    'garage',
    'office',
    'warehouse'
  ];

  final List<String> _rentalTypes = ['long-term', 'daily'];
  final List<int> _roomOptions = [1, 2, 3, 4, 5];

  final Map<String, String> _typeLabels = {
    'apartment': 'Квартира',
    'house': 'Дом/Коттедж',
    'commercial': 'Коммерция',
    'land': 'Зем. участок',
    'garage': 'Гараж/Паркинг',
    'office': 'Офис',
    'warehouse': 'Склад',
  };

  final Map<String, IconData> _typeIcons = {
    'apartment': Icons.apartment,
    'house': Icons.home,
    'commercial': Icons.store,
    'land': Icons.landscape,
    'garage': Icons.directions_car,
    'office': Icons.business_center,
    'warehouse': Icons.inventory_2,
  };

  final Map<String, String> _rentalTypeLabels = {
    'long-term': 'Долгосрочная',
    'daily': 'Посуточная',
  };

  @override
  void initState() {
    super.initState();
    // Initialize with current filters
    final provider = context.read<PropertiesProvider>();
    final filters = provider.currentFilters;
    
    _cityController.text = filters.city ?? '';
    _districtController.text = filters.district ?? '';
    _selectedType = filters.type;
    _selectedRentalType = filters.rentalType;
    _priceRange = RangeValues(
      filters.minPrice ?? 0, 
      filters.maxPrice ?? 5000000
    );
    _areaRange = RangeValues(
      filters.minArea ?? 0,
      filters.maxArea ?? 1000
    );
    _floorRange = RangeValues(
      (filters.minFloor ?? 1).toDouble(),
      (filters.maxFloor ?? 50).toDouble()
    );
    if (filters.rooms != null) {
      _selectedRooms.addAll(filters.rooms!);
    }
    _isFurnished = filters.isFurnished;
    _petsAllowed = filters.petsAllowed;
    _withPhotos = filters.withPhotos ?? false;
  }

  @override
  void dispose() {
    _cityController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final filters = FilterCriteria(
      city: _cityController.text.isEmpty ? null : _cityController.text,
      district: _districtController.text.isEmpty ? null : _districtController.text,
      type: _selectedType,
      rentalType: _selectedRentalType,
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
      minArea: _areaRange.start,
      maxArea: _areaRange.end,
      minFloor: _floorRange.start.round(),
      maxFloor: _floorRange.end.round(),
      rooms: _selectedRooms.isEmpty ? null : _selectedRooms,
      isFurnished: _isFurnished,
      petsAllowed: _petsAllowed,
      withPhotos: _withPhotos,
    );

    context.read<PropertiesProvider>().updateFilters(filters);
    Navigator.pop(context);
  }

  void _resetFilters() {
    context.read<PropertiesProvider>().clearFilters();
    Navigator.pop(context);
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_cityController.text.isNotEmpty) count++;
    if (_districtController.text.isNotEmpty) count++;
    if (_selectedType != null) count++;
    if (_selectedRentalType != null) count++;
    if (_priceRange.start > 0 || _priceRange.end < 5000000) count++;
    if (_areaRange.start > 0 || _areaRange.end < 1000) count++;
    if (_floorRange.start > 1 || _floorRange.end < 50) count++;
    if (_selectedRooms.isNotEmpty) count++;
    if (_isFurnished != null) count++;
    if (_petsAllowed != null) count++;
    if (_withPhotos) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeCount = _getActiveFilterCount();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
            color: cs.onSurface,
        ),
        title: Text(
          'Фильтры',
          style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.bold),
        ),
        actions: [
            TextButton(
                onPressed: activeCount > 0 ? _resetFilters : null,
                child: Text("Сбросить", style: TextStyle(color: activeCount > 0 ? Colors.red : Colors.grey)),
            )
        ],
      ),
      body: Column(
        children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                children: [
                  
                  // Location Block
                  _buildSectionTitle('Местоположение', cs),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                        Expanded(child: _buildDropdown('Город', _cityController, KazakhstanData.cities)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _buildDropdown(
                                'Район', 
                                _districtController, 
                                _cityController.text.isNotEmpty 
                                    ? KazakhstanData.getDistricts(_cityController.text) 
                                    : []
                            )
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Property Type (Grid of Icons)
                  _buildSectionTitle('Тип недвижимости', cs),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _types.map((t) => _buildTypeCard(t, cs, isDark)).toList(),
                  ),
                  const SizedBox(height: 32),

                   // Rental Type
                  _buildSectionTitle('Тип аренды', cs),
                  const SizedBox(height: 16),
                  Container(
                      decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                          children: _rentalTypes.map((t) => Expanded(
                              child: GestureDetector(
                                  onTap: () => setState(() => _selectedRentalType = t),
                                  child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                          color: _selectedRentalType == t ? Colors.white : Colors.transparent,
                                          borderRadius: BorderRadius.circular(10),
                                          boxShadow: _selectedRentalType == t && !isDark ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0,2))] : [],
                                      ),
                                      child: Text(
                                          _rentalTypeLabels[t]!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: _selectedRentalType == t 
                                                  ? Colors.black 
                                                  : (isDark ? Colors.white70 : Colors.black54)
                                          ),
                                      ),
                                  ),
                              )
                          )).toList(),
                      ),
                  ),
                  const SizedBox(height: 32),

                  // Price
                  _buildSectionTitle('Цена (₸)', cs),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 5000000,
                    divisions: 100,
                    activeColor: cs.primary,
                    inactiveColor: cs.primary.withOpacity(0.2),
                    labels: RangeLabels(
                        "${(_priceRange.start/1000).round()}k", 
                        "${(_priceRange.end/1000).round()}k"
                    ),
                    onChanged: (v) => setState(() => _priceRange = v),
                  ),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                          Text("${_priceRange.start.round()} ₸", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("${_priceRange.end.round()} ₸", style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Rooms
                  if (_selectedType == 'apartment' || _selectedType == 'house') ...[
                      _buildSectionTitle('Количество комнат', cs),
                      const SizedBox(height: 16),
                      Wrap(
                          spacing: 12,
                          children: _roomOptions.map((r) => _buildRoomChip(r, cs)).toList(),
                      ),
                      const SizedBox(height: 32),
                  ],

                  // Toggles
                  _buildSectionTitle('Опции', cs),
                  const SizedBox(height: 16),
                  _buildSwitch('С мебелью', _isFurnished, (v) => setState(() => _isFurnished = v), cs),
                  _buildSwitch('Можно с животными', _petsAllowed, (v) => setState(() => _petsAllowed = v), cs),
                  _buildSwitch('Только с фото', _withPhotos ? true : null, (v) => setState(() => _withPhotos = v ?? false), cs),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
            
            // Bottom Bar
            Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.grey[200]!)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,-5))],
                ),
                child: Row(
                    children: [
                         Expanded(
                             child: OutlinedButton(
                                 onPressed: activeCount > 0 ? () => _showSaveDialog(context) : null,
                                 style: OutlinedButton.styleFrom(
                                     padding: const EdgeInsets.symmetric(vertical: 16),
                                     side: BorderSide(color: cs.primary),
                                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 ),
                                 child: const Text("Сохранить"),
                             ),
                         ),
                         const SizedBox(width: 16),
                         Expanded(
                             flex: 2,
                             child: ElevatedButton(
                                 onPressed: _applyFilters,
                                 style: ElevatedButton.styleFrom(
                                     backgroundColor: cs.primary,
                                     padding: const EdgeInsets.symmetric(vertical: 16),
                                     elevation: 0,
                                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 ),
                                 child: const Text("Показать результаты", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                             ),
                         ),
                    ],
                ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, ColorScheme cs) {
      return Text(
          title, 
          style: TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.bold, 
              color: cs.onSurface
          )
      );
  }

  Widget _buildTypeCard(String type, ColorScheme cs, bool isDark) {
      final isSelected = _selectedType == type;
      return GestureDetector(
          onTap: () => setState(() => _selectedType = isSelected ? null : type),
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 100,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                  color: isSelected ? cs.primary : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: isSelected ? cs.primary : (isDark ? Colors.white10 : Colors.grey[200]!),
                      width: 2
                  ),
                  boxShadow: isSelected ? [BoxShadow(color: cs.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0,4))] : [],
              ),
              child: Column(
                  children: [
                      Icon(
                          _typeIcons[type] ?? Icons.home, 
                          color: isSelected ? Colors.white : cs.onSurface.withOpacity(0.7),
                          size: 28
                      ),
                      const SizedBox(height: 8),
                      Text(
                          _typeLabels[type]!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? Colors.white : cs.onSurface.withOpacity(0.8)
                          ),
                      )
                  ],
              ),
          ),
      );
  }

  Widget _buildRoomChip(int rooms, ColorScheme cs) {
      final isSelected = _selectedRooms.contains(rooms);
      return GestureDetector(
          onTap: () => setState(() {
              if (isSelected) _selectedRooms.remove(rooms);
              else _selectedRooms.add(rooms);
          }),
          child: AnimatedContainer(
               duration: const Duration(milliseconds: 200),
               width: 50,
               height: 50,
               alignment: Alignment.center,
               decoration: BoxDecoration(
                   color: isSelected ? cs.primary : Colors.transparent,
                   shape: BoxShape.circle,
                   border: Border.all(color: isSelected ? cs.primary : Colors.grey[300]!)
               ),
               child: Text(
                   "$rooms",
                   style: TextStyle(
                       color: isSelected ? Colors.white : Colors.black,
                       fontWeight: FontWeight.bold,
                       fontSize: 16
                   ),
               ),
          ),
      );
  }

  Widget _buildDropdown(String hint, TextEditingController controller, List<String> items) {
      // If controller text is not in items (and not empty), clear it to avoid mismatch if items changed
      if (controller.text.isNotEmpty && !items.contains(controller.text) && items.isNotEmpty) {
           WidgetsBinding.instance.addPostFrameCallback((_) { 
               if (mounted) setState(() => controller.clear());
           });
      }

      return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? Colors.white.withOpacity(0.05) 
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                  value: controller.text.isEmpty ? null : controller.text,
                  hint: Text(hint, style: TextStyle(color: Colors.grey[500])),
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) {
                      setState(() {
                          controller.text = val ?? '';
                          if (hint == 'Город') {
                              _districtController.clear(); // Clear district if city changes
                          }
                      });
                  },
              ),
          ),
      );
  }

  Widget _buildTextField(String hint, TextEditingController controller, IconData icon, ColorScheme cs, bool isDark) {
      return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
              controller: controller,
              style: TextStyle(color: cs.onSurface),
              decoration: InputDecoration(
                  icon: Icon(icon, color: Colors.grey),
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: TextStyle(color: Colors.grey[500])
              ),
          ),
      );
  }

  Widget _buildSwitch(String title, bool? value, Function(bool?) onChanged, ColorScheme cs) {
      return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
              onTap: () {
                  if (value == null || value == false) onChanged(true);
                  else onChanged(null); 
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                      border: Border.all(color: (value ?? false) ? cs.primary : Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: (value ?? false) ? cs.primary : Colors.black)),
                          if (value == true) Icon(Icons.check_circle, color: cs.primary)
                          else Icon(Icons.circle_outlined, color: Colors.grey[400])
                      ],
                  ),
              ),
          ),
      );
  }

  void _showSaveDialog(BuildContext context) {
      final nameCtrl = TextEditingController();
      showDialog(
          context: context, 
          builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("Сохранить этот поиск"),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      const Text("Вы сможете быстро вернуться к этим фильтрам из профиля."),
                      const SizedBox(height: 16),
                      TextField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                              labelText: "Название (например: Центр, 2 комн)",
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
                          ),
                      ),
                  ],
              ),
              actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () async {
                          if (nameCtrl.text.isNotEmpty) {
                              final success = await context.read<PropertiesProvider>()
                                  .saveCurrentSearch(nameCtrl.text.trim());
                              
                              if (context.mounted) {
                                  Navigator.pop(context);
                                  if (success) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Поиск успешно сохранен"))
                                      );
                                  } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Ошибка сохранения"))
                                      );
                                  }
                              }
                          }
                      }, 
                      child: const Text("Сохранить")
                  ),
              ],
          )
      );
  }
}
