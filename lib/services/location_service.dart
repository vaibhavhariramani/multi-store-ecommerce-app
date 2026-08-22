import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:country_pickers/country.dart';
import 'package:country_pickers/country_pickers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sim_country_code/flutter_sim_country_code.dart';
import 'package:geocoding/geocoding.dart' as geo_coding;
import 'package:geolocator/geolocator.dart' as geo_locator;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_maps_place_picker/google_maps_place_picker.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';

import '../app/routes/app_pages.dart';
import '../models/PhonePin.dart';

class LocationService extends GetxService {
  static LocationService get to => Get.find<LocationService>();

  // final UserService _userService = UserService.to;
  final GetStorage _getStorage = GetStorage();

  // final AmplifyServices _amplifyServices = AmplifyServices.to;

  final Location _locationTracker = Location();

  final Rx<LocationData?> currentLocation = Rx<LocationData?>(null);

  final Rx<PickResult?> pickedLocation = Rx<PickResult?>(null);

  final Rx<Country?> selectedCountry = Rx<Country?>(null);

  final RxList<PhonePin> availablePhonePinList = RxList<PhonePin>();

  final RxList<Country> availableCountryList = RxList<Country>();

  final RxString selectedAddress = ''.obs;

  final RxString currentCountryCode = 'IN'.obs;

  final RxInt locationRadius = 5.obs;

  @override
  void onInit() async {
    print(_getStorage.read("currentLanguageCode") ?? "IN");
    ever(locationRadius, (int? _locationRadius) {
      if (_locationRadius != null) {
        _getStorage.write('locationRadius', _locationRadius.toString());
      }
    });

    int storedRadius =
        int.tryParse(_getStorage.read("locationRadius") ?? "") ?? 5;

    locationRadius(storedRadius);

    //

    // double storedlon =
    //     double.tryParse(_getStorage.read("currentlot") ?? "") ?? 0;

    // double storedlat =
    //     double.tryParse(_getStorage.read("currentlat") ?? "") ?? 0;

    // if (storedlon != 0 || storedlat != 0) {
    //   currentLocation(LocationData.fromMap(
    //       {"latitude": storedlat, "longitude": storedlon}));
    // }

    // if (storedlang != "") {
    //   Get.updateLocale(Locale(storedlang));
    // }

    ever(currentLocation, (LocationData? _location) {
      if (_location != null) {
        final Map<String, dynamic> _data = {
          "latitude": _location.latitude ?? 0.0,
          "longitude": _location.longitude ?? 0.0,
        };
        _getStorage.write('currentLocation', jsonEncode(_data));
      }
    });

    if (!kIsWeb) {
      // No SIM to read on web - this plugin only has native implementations,
      // and would otherwise throw a MissingPluginException that aborts the
      // rest of this method (skipping getCurrentLocation() etc. below).
      try {
        currentCountryCode(await FlutterSimCountryCode.simCountryCode);
      } catch (e) {
        Get.log('simCountryCode unavailable: $e');
      }
    }

    ever(selectedCountry, (Country? _country) {
      if (_country != null) {
        // print(_country.isoCode);
        Get.updateLocale(Locale(_country.isoCode));
        _getStorage.write('currentLanguageCode', _country.isoCode);
      }
    });

    // ever(availablePhonePinList, (List<PhonePin> _allPins) {

    // for (var item in _allPins) {
    //   final Country _country = CountryPickerUtils.getCountryByIsoCode("GB");

    //   if (!availableCountryList.contains(_country)) {
    //     Get.log(_country.isoCode);
    //     print(availablePhonePinList.length);
    //     availableCountryList.add(_country);
    //   }
    // }
    // });

    // ever(currentLocation, (LocationData? locationData) {
    //   if (locationData != null && _amplifyServices.isAmlifyConfigured.value) {}
    // });

    ever(pickedLocation, (PickResult? _result) {
      final LocationData _selectedtedLocationData = LocationData.fromMap({
        "latitude": _result?.geometry?.location.lat ?? 0.0,
        "longitude": _result?.geometry?.location.lng ?? 0.0,
      });

      print("Picker result : ${_result?.geometry?.location}");

      currentLocation(_selectedtedLocationData);
    });

    _getAllCountriesList();
    getCurrentLocation();
    super.onInit();
  }

  Future<double> getShopDistance(
      {required double latitude, required double longitude}) async {
    double distanceImMeter = geo_locator.Geolocator.distanceBetween(
      currentLocation.value!.latitude!,
      currentLocation.value!.longitude!,
      latitude,
      longitude,
    );
    double distanceInKM = ((distanceImMeter.round().toInt()) / 1000);
    return distanceInKM;
  }

  void _getAllCountriesList() {
    // once(_amplifyServices.isAmlifyConfigured,
    (bool _isAmplifyConfigured) async {
      if (_isAmplifyConfigured) {
        // _amplifyServices.dataStore
        //     .observeQuery(PhonePin.classType)
        //     .listen((event) {
        //   for (var _item in event.items) {
        //     if (!availablePhonePinList.contains(_item)) {
        //       availablePhonePinList.add(_item);
        //     }
        //   }
        // });
        // try {
        //   final queryPhonePinList = _amplifyServices.api.query(
        //     request: GraphQLRequest(
        //       document: CustomQueries.getAvailableCountryList,
        //     ),
        //   );
        //   final response = await queryPhonePinList.response;
        //   List _items = jsonDecode(response.data)['syncPhonePins']['items'];
        //   for (var _item in _items) {
        //     final PhonePin _phonePinItem = PhonePin.fromJson(_item);
        //     if (!availablePhonePinList.contains(_phonePinItem)) {
        //       availablePhonePinList.add(_phonePinItem);
        //     }
        //   }
        // } on ApiException catch (e) {
        //   print('Avalable Country List Query Failed: $e');
        // } catch (e) {
        //   print(e);
        // }
      }
    };
    // });
  }

  Future<void> getCurrentLocation() async {
    final String _storedLocation = _getStorage.read('currentLocation') ?? '';

    Map<String, dynamic> _locationData = {};

    if (_storedLocation.isNotEmpty) {
      _locationData = jsonDecode(_storedLocation);
    }

    try {
      await _locationTracker.hasPermission().then(
        (PermissionStatus _permissionStatus) async {
          if (_permissionStatus == PermissionStatus.granted ||
              _permissionStatus == PermissionStatus.grantedLimited) {
            await _locationTracker.getLocation().then(
              (LocationData _location) async {
                if (_locationData.isNotEmpty) {
                  currentLocation(LocationData.fromMap(_locationData));
                } else {
                  currentLocation(_location);
                }
                await _getAddressDetailsFromCoordinate();
              },
            );
          } else if (_permissionStatus == PermissionStatus.denied) {
            BotToast.showText(
              text: 'Location permission must be allowed'.tr,
            );
            await _locationTracker.requestPermission().then(
              (PermissionStatus _permissionStatus) async {
                if (_permissionStatus == PermissionStatus.granted ||
                    _permissionStatus == PermissionStatus.grantedLimited) {
                  await _locationTracker.getLocation().then(
                    (LocationData _location) async {
                      if (_locationData.isNotEmpty) {
                        currentLocation(LocationData.fromMap(_locationData));
                      } else {
                        currentLocation(_location);
                      }
                      await _getAddressDetailsFromCoordinate();
                    },
                  );
                } else {
                  BotToast.showText(
                    text: 'Location permission must be allowed'.tr,
                  );
                }
              },
            );
          } else {
            BotToast.showText(
              text: 'Location permission must be allowed'.tr,
            );
            await Future.delayed(600.milliseconds, () {
              Get.toNamed(Routes.PICK_LOCATION);
            });
          }
        },
      );
    } catch (e) {
      print(e);
    }
  }

  Future<void> _getAddressDetailsFromCoordinate() async {
    try {
      if (kIsWeb) {
        // The `geocoding` package has no web platform implementation - it
        // throws on web instead of resolving, so reverse-geocoding here has
        // to go through the Geocoding REST API directly.
        final String? address = await reverseGeocodeWeb(
          currentLocation.value!.latitude!,
          currentLocation.value!.longitude!,
        );
        if (address != null) {
          selectedAddress(address);
        }
      } else {
        final List<geo_coding.Placemark> _result =
            await geo_coding.placemarkFromCoordinates(
          currentLocation.value!.latitude!,
          currentLocation.value!.longitude!,
        );
        selectedAddress(
            '${_result[0].name == null || _result[0].name == '' ? "" : "${_result[0].name}, "}${_result[0].street == null || _result[0].street == '' ? "" : _result[0].name == _result[0].street ? "" : "${_result[0].street}, "}${_result[0].subLocality == null || _result[0].subLocality == '' ? "" : "${_result[0].subLocality}, "}${_result[0].locality == null || _result[0].locality == '' ? "" : "${_result[0].locality}, "}${_result[0].subAdministrativeArea == null || _result[0].subAdministrativeArea == '' ? "" : "${_result[0].subAdministrativeArea}, "}${_result[0].administrativeArea == null || _result[0].administrativeArea == '' ? "" : "${_result[0].administrativeArea}, "}${_result[0].postalCode == null || _result[0].postalCode == '' ? "" : "${_result[0].postalCode}"}');
      }

      String currentLanguageCode =
          _getStorage.read("currentLanguageCode") ?? "GB";
      selectedCountry(
        CountryPickerUtils.getCountryByIsoCode(currentLanguageCode),
      );
    } catch (e) {
      print(e);
    }
  }

  // The project's Google Maps API key's billing account isn't active, so
  // the Geocoding REST API rejects requests with "must enable billing" -
  // that's an external Google Cloud console fix, not something the app can
  // work around. Nominatim (OpenStreetMap) needs no key/billing and covers
  // this feature (manual location search on web) in the meantime. Browsers
  // forbid scripts from overriding the User-Agent header, so the request
  // just goes out with the browser's own default one.
  /// Forward geocoding (address text -> coordinates) via Nominatim. Used on
  /// web, where the `geocoding` package has no implementation.
  Future<Map<String, dynamic>?> forwardGeocodeWeb(String address) async {
    final Uri uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': address,
      'format': 'json',
      'limit': '1',
    });
    final http.Response response = await http.get(uri);
    final List<dynamic> results = jsonDecode(response.body) as List<dynamic>;
    if (results.isEmpty) return null;

    final Map<String, dynamic> result = results.first as Map<String, dynamic>;
    return {
      'latitude': double.parse(result['lat'] as String),
      'longitude': double.parse(result['lon'] as String),
      'formattedAddress': result['display_name'] as String,
    };
  }

  /// Reverse geocoding (coordinates -> address text) via Nominatim. Used on
  /// web, where the `geocoding` package has no implementation.
  Future<String?> reverseGeocodeWeb(double latitude, double longitude) async {
    final Uri uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'lat': '$latitude',
      'lon': '$longitude',
      'format': 'json',
    });
    final http.Response response = await http.get(uri);
    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;
    return body['display_name'] as String?;
  }
}
