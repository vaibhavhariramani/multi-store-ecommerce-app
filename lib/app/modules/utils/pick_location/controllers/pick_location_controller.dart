import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo_coding;
import 'package:get/get.dart';
import 'package:google_maps_place_picker/google_maps_place_picker.dart'
    show LocationPickerType;
import 'package:location/location.dart';

import '../../../../../services/location_service.dart';

class _Coordinates {
  const _Coordinates(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

class PickLocationController extends GetxController {
  final LocationService _locationService = LocationService.to;

  late final LocationPickerType mode;

  final TextEditingController searchController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxString resolvedAddress = ''.obs;
  final RxString errorMessage = ''.obs;

  _Coordinates? _resolvedCoordinates;

  bool get isAuto => mode == LocationPickerType.Auto;

  @override
  void onInit() {
    final Map<dynamic, dynamic>? args = Get.arguments as Map<dynamic, dynamic>?;
    mode = (args?['mode'] as LocationPickerType?) ?? LocationPickerType.Manual;
    super.onInit();
    if (isAuto) {
      useCurrentLocation();
    }
  }

  Future<void> useCurrentLocation() async {
    isLoading(true);
    errorMessage('');
    await _locationService.getCurrentLocation();
    isLoading(false);
    if (_locationService.currentLocation.value != null) {
      Get.back();
    } else {
      errorMessage(
        'Could not detect your location. Please allow location access or enter it manually.'
            .tr,
      );
    }
  }

  Future<void> searchAddress() async {
    final String query = searchController.text.trim();
    if (query.isEmpty) return;

    isSearching(true);
    errorMessage('');
    _resolvedCoordinates = null;
    resolvedAddress('');

    try {
      // The `geocoding` package has no web platform implementation - it
      // throws on web instead of resolving, so this has to go through the
      // Geocoding REST API directly there.
      if (kIsWeb) {
        final Map<String, dynamic>? result =
            await _locationService.forwardGeocodeWeb(query);
        if (result == null) {
          errorMessage('No matching location found. Try a different search.'.tr);
          return;
        }
        _resolvedCoordinates =
            _Coordinates(result['latitude'] as double, result['longitude'] as double);
        resolvedAddress(result['formattedAddress'] as String);
      } else {
        final List<geo_coding.Location> locations =
            await geo_coding.locationFromAddress(query);

        if (locations.isEmpty) {
          errorMessage('No matching location found. Try a different search.'.tr);
          return;
        }

        final geo_coding.Location location = locations.first;
        _resolvedCoordinates = _Coordinates(location.latitude, location.longitude);

        final List<geo_coding.Placemark> placemarks =
            await geo_coding.placemarkFromCoordinates(
          location.latitude,
          location.longitude,
        );

        if (placemarks.isNotEmpty) {
          final geo_coding.Placemark p = placemarks.first;
          resolvedAddress(
            <String?>[
              p.name,
              p.street,
              p.subLocality,
              p.locality,
              p.administrativeArea,
              p.postalCode,
            ]
                .where((String? part) => part != null && part.isNotEmpty)
                .toSet()
                .join(', '),
          );
        } else {
          resolvedAddress(query);
        }
      }
    } catch (e) {
      errorMessage('Could not find that address. Try being more specific.'.tr);
    } finally {
      isSearching(false);
    }
  }

  void confirmManualLocation() {
    final _Coordinates? location = _resolvedCoordinates;
    if (location == null) return;

    _locationService.currentLocation(
      LocationData.fromMap(<String, dynamic>{
        'latitude': location.latitude,
        'longitude': location.longitude,
      }),
    );
    _locationService.selectedAddress(resolvedAddress.value);
    Get.back();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
