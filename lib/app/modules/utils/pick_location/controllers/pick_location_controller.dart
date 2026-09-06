import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo_coding;
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';

import '../../../../../services/location_service.dart';

enum LocationPickerType { Auto, Manual, Map }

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
  bool get isMap => mode == LocationPickerType.Map;

  // Default to Murlipura, Jaipur (this app's seeded market area) rather than
  // an arbitrary city, so a first-time picker starts somewhere relevant
  // instead of Delhi.
  final Rx<LatLng> mapCenter = const LatLng(26.9720704, 75.7629849).obs;
  final RxString mapAddress = ''.obs;
  Timer? _mapDebounce;

  @override
  void onInit() {
    final Map<dynamic, dynamic>? args = Get.arguments as Map<dynamic, dynamic>?;
    mode = (args?['mode'] as LocationPickerType?) ?? LocationPickerType.Manual;
    super.onInit();
    if (isAuto) {
      useCurrentLocation();
    } else if (isMap) {
      // Always starts at Murlipura (the default above), not the device's
      // live GPS fix - a customer picking a delivery address on the map
      // wants to start from this app's actual market area and drag/search
      // from there, not wherever their phone happens to be right now.
      _reverseGeocodeMapCenter();
    }
  }

  // Nominatim's usage policy caps free/unauthenticated use at ~1 request per
  // second - this debounce must stay above that even under continuous
  // dragging, or the app risks getting rate-limited/blocked.
  void onMapPositionChanged(LatLng center) {
    mapCenter.value = center;
    _mapDebounce?.cancel();
    _mapDebounce = Timer(const Duration(milliseconds: 1200), _reverseGeocodeMapCenter);
  }

  Future<void> _reverseGeocodeMapCenter() async {
    final LatLng center = mapCenter.value;
    try {
      if (kIsWeb) {
        final String? address =
            await _locationService.reverseGeocodeWeb(center.latitude, center.longitude);
        if (address != null) mapAddress(address);
      } else {
        final List<geo_coding.Placemark> placemarks =
            await geo_coding.placemarkFromCoordinates(center.latitude, center.longitude);
        if (placemarks.isNotEmpty) {
          final geo_coding.Placemark p = placemarks.first;
          mapAddress(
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
        }
      }
    } catch (e) {
      // Keep the previously resolved address (if any) rather than blanking it.
    }
  }

  void confirmMapLocation() {
    final LatLng center = mapCenter.value;
    _locationService.currentLocation(
      LocationData.fromMap(<String, dynamic>{
        'latitude': center.latitude,
        'longitude': center.longitude,
      }),
    );
    _locationService.selectedAddress(
      mapAddress.value.isNotEmpty
          ? mapAddress.value
          : '${center.latitude}, ${center.longitude}',
    );
    Get.back();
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
