import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../data/property_model.dart';
import '../data/saved_search_model.dart';

class PropertiesProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Property> _properties = [];
  bool _isLoading = false;
  String? _errorMessage;
  FilterCriteria _currentFilters = FilterCriteria();
  
  // For preventing race conditions
  CancelToken? _currentRequest;

  PropertiesProvider(this._apiService);

  List<Property> get properties => _properties;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  FilterCriteria get currentFilters => _currentFilters;

  void updateFilters(FilterCriteria newFilters) {
    _currentFilters = newFilters;
    fetchProperties(); // Fetch from server with new filters
  }

  void clearFilters() {
    _currentFilters = FilterCriteria();
    fetchProperties();
  }

  Future<void> fetchProperties({String? search, String? status}) async {
    // Cancel previous request if still running
    _currentRequest?.cancel();
    _currentRequest = CancelToken();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Build query parameters from filters
      final queryParams = <String, dynamic>{};
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      if (status != null) {
        queryParams['status'] = status;
      }

      // Apply filters as server-side query parameters
      if (_currentFilters.city != null && _currentFilters.city!.isNotEmpty) {
        queryParams['city'] = _currentFilters.city;
      }

      if (_currentFilters.district != null && _currentFilters.district!.isNotEmpty) {
        queryParams['district'] = _currentFilters.district;
      }

      if (_currentFilters.type != null) {
        queryParams['type'] = _currentFilters.type;
      }

      if (_currentFilters.rentalType != null) {
        queryParams['rentalType'] = _currentFilters.rentalType;
      }

      if (_currentFilters.minPrice != null) {
        queryParams['minPrice'] = _currentFilters.minPrice.toString();
      }

      if (_currentFilters.maxPrice != null && _currentFilters.maxPrice! < 1000000) {
        queryParams['maxPrice'] = _currentFilters.maxPrice.toString();
      }

      if (_currentFilters.minArea != null) {
        queryParams['minArea'] = _currentFilters.minArea.toString();
      }

      if (_currentFilters.maxArea != null) {
        queryParams['maxArea'] = _currentFilters.maxArea.toString();
      }

      if (_currentFilters.minFloor != null) {
        queryParams['minFloor'] = _currentFilters.minFloor.toString();
      }

      if (_currentFilters.maxFloor != null) {
        queryParams['maxFloor'] = _currentFilters.maxFloor.toString();
      }

      if (_currentFilters.rooms != null && _currentFilters.rooms!.isNotEmpty) {
        queryParams['rooms'] = _currentFilters.rooms!.join(',');
      }

      if (_currentFilters.isFurnished != null) {
        queryParams['isFurnished'] = _currentFilters.isFurnished.toString();
      }

      if (_currentFilters.petsAllowed != null) {
        queryParams['petsAllowed'] = _currentFilters.petsAllowed.toString();
      }

      if (_currentFilters.withPhotos == true) {
        queryParams['withPhotos'] = 'true';
      }

      final response = await _apiService.dio.get(
        ApiConstants.properties,
        queryParameters: queryParams,
        cancelToken: _currentRequest,
      );

      final data = response.data['data'] as List;
      
      // Use Set to eliminate duplicates based on ID
      final propertyMap = <String, Property>{};
      for (var item in data) {
        final property = Property.fromJson(item);
        propertyMap[property.id] = property;
      }
      
      _properties = propertyMap.values.toList();
      _errorMessage = null;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        // Request was cancelled, don't show error
        return;
      }
      _errorMessage = e.response?.data['message'] ?? 'Ошибка загрузки объявлений';
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProperty(Map<String, dynamic> propertyData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.dio.post(ApiConstants.properties, data: propertyData);
      // Refresh list
      await fetchProperties();
      return true;
    } on DioException catch (e) {
      _errorMessage = e.response?.data['message'] ?? 'Ошибка при добавлении объявления';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  // Saved Searches
  List<SavedSearch> _savedSearches = [];
  List<SavedSearch> get savedSearches => _savedSearches;

  Future<void> fetchSavedSearches() async {
      try {
          final response = await _apiService.dio.get('/saved-searches');
          final data = response.data['data'] as List;
          _savedSearches = data.map((e) => SavedSearch.fromJson(e)).toList();
          notifyListeners();
      } catch (e) {
          print("Error fetching saved searches: $e");
      }
  }

  Future<bool> saveCurrentSearch(String name) async {
       try {
           final filtersMap = {
               'city': _currentFilters.city,
               'district': _currentFilters.district,
               'type': _currentFilters.type,
               'rentalType': _currentFilters.rentalType,
               'minPrice': _currentFilters.minPrice,
               'maxPrice': _currentFilters.maxPrice,
               // Add other fields as needed
           };
           filtersMap.removeWhere((key, value) => value == null);

           await _apiService.dio.post('/saved-searches', data: {
               'name': name,
               'filters': filtersMap,
               'notify': true
           });
           
           await fetchSavedSearches();
           return true;
       } catch (e) {
           _errorMessage = e.toString();
           notifyListeners();
           return false;
       }
  }

  Future<bool> deleteSavedSearch(String id) async {
      try {
          await _apiService.dio.delete('/saved-searches/$id');
          _savedSearches.removeWhere((s) => s.id == id);
          notifyListeners();
          return true;
      } catch (e) {
           _errorMessage = e.toString();
           notifyListeners();
           return false;
      }
  }

  void applySavedSearch(SavedSearch search) {
      final f = search.filters;
      _currentFilters = FilterCriteria(
          city: f['city'],
          district: f['district'],
          type: f['type'],
          rentalType: f['rentalType'],
          minPrice: f['minPrice'] != null ? (f['minPrice'] as num).toDouble() : null,
          maxPrice: f['maxPrice'] != null ? (f['maxPrice'] as num).toDouble() : null,
      );
      if (f['rooms'] != null) {
        _currentFilters.rooms = (f['rooms'] as List).map((e) => e as int).toList();
      }
      
      notifyListeners();
      fetchProperties();
  }

  Future<List<Property>> fetchRecentlyViewed() async {
    try {
      final response = await _apiService.dio.get('/properties/history/viewed');
      // final response = await _apiService.dio.get('/properties'); // fallback for test if needed
      
      final data = response.data['data'] as List;
      return data.map((json) => Property.fromJson(json)).toList();
    } catch (e) {
      print("History error: $e");
      return [];
    }
  }
}

class FilterCriteria {
  String? city;
  String? district;
  String? type;
  String? rentalType;
  List<int>? rooms;
  double? minPrice;
  double? maxPrice;
  double? minArea;
  double? maxArea;
  int? minFloor;
  int? maxFloor;
  bool? isFurnished;
  bool? petsAllowed;
  bool? withPhotos;
  
  FilterCriteria({
    this.city,
    this.district,
    this.type,
    this.rentalType,
    this.rooms,
    this.minPrice,
    this.maxPrice,
    this.minArea,
    this.maxArea,
    this.minFloor,
    this.maxFloor,
    this.isFurnished,
    this.petsAllowed,
    this.withPhotos,
  });
}
