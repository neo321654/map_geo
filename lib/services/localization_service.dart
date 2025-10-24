import 'package:flutter/material.dart';

/// Service for managing localization and internationalization
class LocalizationService {
  static LocalizationService? _instance;
  static LocalizationService get instance => _instance ??= LocalizationService._();
  
  LocalizationService._();
  
  String _currentLocale = 'en';
  final Map<String, Map<String, String>> _translations = {};
  
  /// Initialize localization service with supported locales
  void initialize() {
    _loadTranslations();
  }
  
  /// Get current locale
  String get currentLocale => _currentLocale;
  
  /// Set current locale
  void setLocale(String locale) {
    if (_translations.containsKey(locale)) {
      _currentLocale = locale;
    }
  }
  
  /// Get localized string by key
  String getString(String key, {Map<String, String>? params}) {
    final translations = _translations[_currentLocale] ?? _translations['en'] ?? {};
    String text = translations[key] ?? key;
    
    // Replace parameters if provided
    if (params != null) {
      params.forEach((paramKey, paramValue) {
        text = text.replaceAll('{$paramKey}', paramValue);
      });
    }
    
    return text;
  }
  
  /// Get supported locales
  List<String> get supportedLocales => _translations.keys.toList();
  
  /// Check if locale is supported
  bool isLocaleSupported(String locale) => _translations.containsKey(locale);
  
  /// Get locale from system
  String getSystemLocale() {
    // In a real app, use Platform.localeName or similar
    return 'en';
  }
  
  void _loadTranslations() {
    // English translations
    _translations['en'] = {
      // Address search
      'address_search_placeholder': 'Enter address or coordinates',
      'address_search_loading': 'Searching...',
      'address_search_no_results': 'No results found',
      'address_search_error_network': 'Check internet connection',
      'address_search_error_timeout': 'Connection timeout',
      'address_search_error_rate_limit': 'Please wait before searching again',
      'address_search_error_server': 'Service temporarily unavailable',
      'address_search_error_invalid': 'Invalid search query',
      'address_search_error_generic': 'Search failed. Please try again.',
      
      // Location picker
      'location_picker_title': 'Select Location',
      'location_picker_confirm': 'Confirm Location',
      'location_picker_current_location': 'Use current location',
      'location_picker_selected': 'Selected: {address}',
      
      // People location
      'people_location_title': 'Set Your Location',
      'people_home_location_title': 'Set Home Location',
      'people_location_saved': 'Location saved successfully',
      'people_home_location_saved': 'Home location saved successfully',
      'people_location_error': 'Failed to save location: {error}',
      'people_current_location_error': 'Failed to get current location: {error}',
      
      // Events filter
      'events_filter_title': 'Filter Events by Location',
      'events_filter_radius': 'Search Radius',
      'events_filter_custom_radius': 'Custom radius: {radius} km',
      'events_filter_applied': 'Location filter applied successfully',
      'events_filter_cleared': 'Location filter cleared',
      'events_filter_error': 'Failed to apply filter: {error}',
      'events_filter_config': 'Filter Configuration:',
      'events_filter_location': 'Location: {address}',
      'events_filter_coordinates': 'Coordinates: {lat}, {lng}',
      'events_filter_radius_value': 'Radius: {radius} km',
      'events_filter_apply': 'Apply Location Filter',
      
      // Event creation
      'event_creation_location_title': 'Set Event Location',
      'event_creation_venue_details': 'Venue Details',
      'event_creation_venue_name': 'Venue Name',
      'event_creation_venue_name_hint': 'e.g., Conference Center, Park, etc.',
      'event_creation_venue_description': 'Venue Description (Optional)',
      'event_creation_venue_description_hint': 'Additional details about the venue',
      'event_creation_indoor_event': 'Indoor Event',
      'event_creation_indoor_subtitle': 'Check if this is an indoor event',
      'event_creation_location_saved': 'Event location set successfully',
      'event_creation_validation_error': 'Location validation failed: {error}',
      'event_creation_confirm': 'Confirm Event Location',
      'event_creation_selected_location': 'Selected Location:',
      
      // Registration
      'registration_location_title': 'Set Your Location',
      'registration_step_info': 'Step {current} of {total}',
      'registration_privacy_settings': 'Privacy Settings',
      'registration_privacy_level': 'Location Privacy Level',
      'registration_privacy_exact': 'Exact Location',
      'registration_privacy_exact_desc': 'Show your exact location to other users',
      'registration_privacy_city': 'City Only',
      'registration_privacy_city_desc': 'Show only your city to other users',
      'registration_privacy_region': 'Region Only',
      'registration_privacy_region_desc': 'Show only your region/state to other users',
      'registration_privacy_country': 'Country Only',
      'registration_privacy_country_desc': 'Show only your country to other users',
      'registration_privacy_hidden': 'Hidden',
      'registration_privacy_hidden_desc': 'Don\'t show your location to other users',
      'registration_allow_sharing': 'Allow location sharing',
      'registration_allow_sharing_desc': 'Let others see your general location',
      'registration_set_home': 'Set as home location',
      'registration_set_home_desc': 'Use this as your default location',
      'registration_location_saved': 'Location saved successfully',
      'registration_location_error': 'Failed to save location: {error}',
      'registration_continue': 'Continue Registration',
      'registration_complete': 'Complete Registration',
      'registration_location_required': 'Please select your location to continue registration',
      
      // Common
      'skip': 'Skip',
      'clear': 'Clear',
      'edit': 'Edit',
      'save': 'Save',
      'cancel': 'Cancel',
      'ok': 'OK',
      'error': 'Error',
      'loading': 'Loading...',
      'coordinates': 'Coordinates: {lat}, {lng}',
      'no_location_set': 'No location set',
      'set_location': 'Set Location',
      'change_location': 'Change Location',
      'select_location': 'Select Location',
      'location_required': 'Location is required',
    };
    
    // Russian translations
    _translations['ru'] = {
      // Address search
      'address_search_placeholder': 'Введите адрес или координаты',
      'address_search_loading': 'Поиск...',
      'address_search_no_results': 'Результаты не найдены',
      'address_search_error_network': 'Проверьте подключение к интернету',
      'address_search_error_timeout': 'Превышено время ожидания',
      'address_search_error_rate_limit': 'Подождите перед следующим поиском',
      'address_search_error_server': 'Сервис временно недоступен',
      'address_search_error_invalid': 'Неверный поисковый запрос',
      'address_search_error_generic': 'Поиск не удался. Попробуйте еще раз.',
      
      // Location picker
      'location_picker_title': 'Выбор местоположения',
      'location_picker_confirm': 'Подтвердить местоположение',
      'location_picker_current_location': 'Использовать текущее местоположение',
      'location_picker_selected': 'Выбрано: {address}',
      
      // People location
      'people_location_title': 'Установить ваше местоположение',
      'people_home_location_title': 'Установить домашнее местоположение',
      'people_location_saved': 'Местоположение успешно сохранено',
      'people_home_location_saved': 'Домашнее местоположение успешно сохранено',
      'people_location_error': 'Не удалось сохранить местоположение: {error}',
      'people_current_location_error': 'Не удалось получить текущее местоположение: {error}',
      
      // Events filter
      'events_filter_title': 'Фильтр событий по местоположению',
      'events_filter_radius': 'Радиус поиска',
      'events_filter_custom_radius': 'Пользовательский радиус: {radius} км',
      'events_filter_applied': 'Фильтр местоположения успешно применен',
      'events_filter_cleared': 'Фильтр местоположения очищен',
      'events_filter_error': 'Не удалось применить фильтр: {error}',
      'events_filter_config': 'Конфигурация фильтра:',
      'events_filter_location': 'Местоположение: {address}',
      'events_filter_coordinates': 'Координаты: {lat}, {lng}',
      'events_filter_radius_value': 'Радиус: {radius} км',
      'events_filter_apply': 'Применить фильтр местоположения',
      
      // Event creation
      'event_creation_location_title': 'Установить местоположение события',
      'event_creation_venue_details': 'Детали места проведения',
      'event_creation_venue_name': 'Название места',
      'event_creation_venue_name_hint': 'например, Конференц-центр, Парк и т.д.',
      'event_creation_venue_description': 'Описание места (необязательно)',
      'event_creation_venue_description_hint': 'Дополнительные детали о месте проведения',
      'event_creation_indoor_event': 'Мероприятие в помещении',
      'event_creation_indoor_subtitle': 'Отметьте, если это мероприятие в помещении',
      'event_creation_location_saved': 'Местоположение события успешно установлено',
      'event_creation_validation_error': 'Ошибка валидации местоположения: {error}',
      'event_creation_confirm': 'Подтвердить местоположение события',
      'event_creation_selected_location': 'Выбранное местоположение:',
      
      // Registration
      'registration_location_title': 'Установить ваше местоположение',
      'registration_step_info': 'Шаг {current} из {total}',
      'registration_privacy_settings': 'Настройки приватности',
      'registration_privacy_level': 'Уровень приватности местоположения',
      'registration_privacy_exact': 'Точное местоположение',
      'registration_privacy_exact_desc': 'Показывать ваше точное местоположение другим пользователям',
      'registration_privacy_city': 'Только город',
      'registration_privacy_city_desc': 'Показывать только ваш город другим пользователям',
      'registration_privacy_region': 'Только регион',
      'registration_privacy_region_desc': 'Показывать только ваш регион/область другим пользователям',
      'registration_privacy_country': 'Только страна',
      'registration_privacy_country_desc': 'Показывать только вашу страну другим пользователям',
      'registration_privacy_hidden': 'Скрыто',
      'registration_privacy_hidden_desc': 'Не показывать ваше местоположение другим пользователям',
      'registration_allow_sharing': 'Разрешить обмен местоположением',
      'registration_allow_sharing_desc': 'Позволить другим видеть ваше общее местоположение',
      'registration_set_home': 'Установить как домашнее местоположение',
      'registration_set_home_desc': 'Использовать это как ваше местоположение по умолчанию',
      'registration_location_saved': 'Местоположение успешно сохранено',
      'registration_location_error': 'Не удалось сохранить местоположение: {error}',
      'registration_continue': 'Продолжить регистрацию',
      'registration_complete': 'Завершить регистрацию',
      'registration_location_required': 'Пожалуйста, выберите ваше местоположение для продолжения регистрации',
      
      // Common
      'skip': 'Пропустить',
      'clear': 'Очистить',
      'edit': 'Редактировать',
      'save': 'Сохранить',
      'cancel': 'Отмена',
      'ok': 'ОК',
      'error': 'Ошибка',
      'loading': 'Загрузка...',
      'coordinates': 'Координаты: {lat}, {lng}',
      'no_location_set': 'Местоположение не установлено',
      'set_location': 'Установить местоположение',
      'change_location': 'Изменить местоположение',
      'select_location': 'Выбрать местоположение',
      'location_required': 'Местоположение обязательно',
    };
  }
}

/// Extension for easy localization access
extension LocalizationExtension on String {
  /// Get localized string
  String get tr => LocalizationService.instance.getString(this);
  
  /// Get localized string with parameters
  String trParams(Map<String, String> params) => 
      LocalizationService.instance.getString(this, params: params);
}

/// Localization keys constants
class LocalizationKeys {
  // Address search
  static const addressSearchPlaceholder = 'address_search_placeholder';
  static const addressSearchLoading = 'address_search_loading';
  static const addressSearchNoResults = 'address_search_no_results';
  static const addressSearchErrorNetwork = 'address_search_error_network';
  static const addressSearchErrorTimeout = 'address_search_error_timeout';
  static const addressSearchErrorRateLimit = 'address_search_error_rate_limit';
  static const addressSearchErrorServer = 'address_search_error_server';
  static const addressSearchErrorInvalid = 'address_search_error_invalid';
  static const addressSearchErrorGeneric = 'address_search_error_generic';
  
  // Location picker
  static const locationPickerTitle = 'location_picker_title';
  static const locationPickerConfirm = 'location_picker_confirm';
  static const locationPickerCurrentLocation = 'location_picker_current_location';
  static const locationPickerSelected = 'location_picker_selected';
  
  // People location
  static const peopleLocationTitle = 'people_location_title';
  static const peopleHomeLocationTitle = 'people_home_location_title';
  static const peopleLocationSaved = 'people_location_saved';
  static const peopleHomeLocationSaved = 'people_home_location_saved';
  static const peopleLocationError = 'people_location_error';
  static const peopleCurrentLocationError = 'people_current_location_error';
  
  // Events filter
  static const eventsFilterTitle = 'events_filter_title';
  static const eventsFilterRadius = 'events_filter_radius';
  static const eventsFilterCustomRadius = 'events_filter_custom_radius';
  static const eventsFilterApplied = 'events_filter_applied';
  static const eventsFilterCleared = 'events_filter_cleared';
  static const eventsFilterError = 'events_filter_error';
  static const eventsFilterConfig = 'events_filter_config';
  static const eventsFilterLocation = 'events_filter_location';
  static const eventsFilterCoordinates = 'events_filter_coordinates';
  static const eventsFilterRadiusValue = 'events_filter_radius_value';
  static const eventsFilterApply = 'events_filter_apply';
  
  // Event creation
  static const eventCreationLocationTitle = 'event_creation_location_title';
  static const eventCreationVenueDetails = 'event_creation_venue_details';
  static const eventCreationVenueName = 'event_creation_venue_name';
  static const eventCreationVenueNameHint = 'event_creation_venue_name_hint';
  static const eventCreationVenueDescription = 'event_creation_venue_description';
  static const eventCreationVenueDescriptionHint = 'event_creation_venue_description_hint';
  static const eventCreationIndoorEvent = 'event_creation_indoor_event';
  static const eventCreationIndoorSubtitle = 'event_creation_indoor_subtitle';
  static const eventCreationLocationSaved = 'event_creation_location_saved';
  static const eventCreationValidationError = 'event_creation_validation_error';
  static const eventCreationConfirm = 'event_creation_confirm';
  static const eventCreationSelectedLocation = 'event_creation_selected_location';
  
  // Registration
  static const registrationLocationTitle = 'registration_location_title';
  static const registrationStepInfo = 'registration_step_info';
  static const registrationPrivacySettings = 'registration_privacy_settings';
  static const registrationPrivacyLevel = 'registration_privacy_level';
  static const registrationPrivacyExact = 'registration_privacy_exact';
  static const registrationPrivacyExactDesc = 'registration_privacy_exact_desc';
  static const registrationPrivacyCity = 'registration_privacy_city';
  static const registrationPrivacyCityDesc = 'registration_privacy_city_desc';
  static const registrationPrivacyRegion = 'registration_privacy_region';
  static const registrationPrivacyRegionDesc = 'registration_privacy_region_desc';
  static const registrationPrivacyCountry = 'registration_privacy_country';
  static const registrationPrivacyCountryDesc = 'registration_privacy_country_desc';
  static const registrationPrivacyHidden = 'registration_privacy_hidden';
  static const registrationPrivacyHiddenDesc = 'registration_privacy_hidden_desc';
  static const registrationAllowSharing = 'registration_allow_sharing';
  static const registrationAllowSharingDesc = 'registration_allow_sharing_desc';
  static const registrationSetHome = 'registration_set_home';
  static const registrationSetHomeDesc = 'registration_set_home_desc';
  static const registrationLocationSaved = 'registration_location_saved';
  static const registrationLocationError = 'registration_location_error';
  static const registrationContinue = 'registration_continue';
  static const registrationComplete = 'registration_complete';
  static const registrationLocationRequired = 'registration_location_required';
  
  // Common
  static const skip = 'skip';
  static const clear = 'clear';
  static const edit = 'edit';
  static const save = 'save';
  static const cancel = 'cancel';
  static const ok = 'ok';
  static const error = 'error';
  static const loading = 'loading';
  static const coordinates = 'coordinates';
  static const noLocationSet = 'no_location_set';
  static const setLocation = 'set_location';
  static const changeLocation = 'change_location';
  static const selectLocation = 'select_location';
  static const locationRequired = 'location_required';
}

/// Localization delegate for Flutter
class AppLocalizationDelegate extends LocalizationsDelegate<LocalizationService> {
  const AppLocalizationDelegate();

  @override
  bool isSupported(Locale locale) {
    return LocalizationService.instance.isLocaleSupported(locale.languageCode);
  }

  @override
  Future<LocalizationService> load(Locale locale) async {
    LocalizationService.instance.setLocale(locale.languageCode);
    return LocalizationService.instance;
  }

  @override
  bool shouldReload(LocalizationsDelegate<LocalizationService> old) => false;
}