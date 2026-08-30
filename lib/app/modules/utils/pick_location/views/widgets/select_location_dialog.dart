import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconly/iconly.dart';

import '../../../../../routes/app_pages.dart';
import '../../controllers/pick_location_controller.dart';

class SelectLocationDialog extends StatelessWidget {
  const SelectLocationDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: Get.width * 0.7,
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Get.width * 0.1),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: Get.width * 0.05,
              right: Get.width * 0.05,
              top: Get.height * 0.02,
              bottom: Get.height * 0.02,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  IconlyLight.location,
                  color: Theme.of(context).iconTheme.color,
                ),
                const Divider(),
                Center(
                  child: Text(
                    'Select your Location',
                    textScaleFactor: 1.0,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontFamily: GoogleFonts.roboto().fontFamily,
                          fontWeight: FontWeight.normal,
                        ),
                  ),
                ),
                const Divider(),
                Center(
                  child: Text(
                    'Please select preferred location picker mode',
                    textScaleFactor: 1.0,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontFamily: GoogleFonts.roboto().fontFamily,
                          // color: AppTheme.light_text,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.normal,
                          letterSpacing: 0.25,
                        ),
                  ),
                ),
                const Divider(),
                _buildButton(
                  onPressed: () {
                    _pickLocation(mode: LocationPickerType.Auto);
                  },
                  text: 'Automatically Locate',
                ),
                _buildButton(
                  onPressed: () {
                    _pickLocation(mode: LocationPickerType.Manual);
                  },
                  text: 'Enter Location Manually',
                ),
                _buildButton(
                  onPressed: () {
                    _pickLocation(mode: LocationPickerType.Map);
                  },
                  text: 'Pick on Map',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pickLocation({required LocationPickerType mode}) {
    if (Get.isDialogOpen != null) {
      if (Get.isDialogOpen!) {
        Get.back();
      }
    }
    Get.toNamed(
      Routes.PICK_LOCATION,
      arguments: {
        'mode': mode,
      },
    );
  }

  Widget _buildButton({
    required VoidCallback onPressed,
    required String text,
  }) {
    return MaterialButton(
      onPressed: onPressed,
      color: Theme.of(Get.context!).cardTheme.color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
      height: Get.height * 0.05,
      child: Center(
        child: Text(
          text,
          textScaleFactor: 1.0,
          textAlign: TextAlign.center,
          style: Theme.of(Get.context!).textTheme.titleLarge!.copyWith(
                fontFamily: GoogleFonts.roboto().fontFamily,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.normal,
                letterSpacing: 0.1,
              ),
        ),
      ),
    );
  }
}
