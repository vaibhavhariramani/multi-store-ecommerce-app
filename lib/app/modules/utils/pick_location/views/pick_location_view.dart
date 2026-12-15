import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../controllers/pick_location_controller.dart';

class PickLocationView extends GetView<PickLocationController> {
  const PickLocationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          controller.isAuto
              ? 'Locating you'.tr
              : controller.isMap
                  ? 'Pick on map'.tr
                  : 'Enter your location'.tr,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: controller.isAuto
            ? _buildAutoBody(context)
            : controller.isMap
                ? _buildMapBody(context)
                : _buildManualBody(context),
      ),
    );
  }

  Widget _buildMapBody(BuildContext context) {
    final MapController mapController = MapController();
    return Obx(
      () => Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: controller.mapCenter.value,
              initialZoom: 16,
              onPositionChanged: (MapCamera camera, bool hasGesture) {
                if (hasGesture) controller.onMapPositionChanged(camera.center);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.vaibhav.localbazaar.shop',
              ),
            ],
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Icon(
                  IconlyBold.location,
                  size: 44,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      controller.mapAddress.value.isEmpty
                          ? 'Move the map to set your pin'.tr
                          : controller.mapAddress.value,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: controller.confirmMapLocation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('Confirm this location'.tr),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoBody(BuildContext context) {
    return Obx(
      () => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (controller.isLoading.value) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                Text(
                  'Detecting your current location...'.tr,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ] else ...[
                Icon(
                  IconlyLight.location,
                  size: 56,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: controller.useCurrentLocation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                    child: Text('Try again'.tr),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManualBody(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Search for your address, locality or landmark'.tr,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => controller.searchAddress(),
              decoration: InputDecoration(
                hintText: 'e.g. MG Road, Bengaluru'.tr,
                prefixIcon: const Icon(IconlyLight.search),
                suffixIcon: controller.isSearching.value
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: controller.searchAddress,
                      ),
              ),
            ),
            if (controller.errorMessage.value.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                controller.errorMessage.value,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (controller.resolvedAddress.value.isNotEmpty) ...[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        IconlyBold.location,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          controller.resolvedAddress.value,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: controller.confirmManualLocation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Confirm this location'.tr),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
