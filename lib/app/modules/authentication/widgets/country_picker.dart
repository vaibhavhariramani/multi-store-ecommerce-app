import 'package:country_pickers/country.dart';
import 'package:country_pickers/country_pickers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/location_service.dart';
import '../../utils/locales/messages.dart';

class CountryPicker {
  static Map languagefilter = {
    "GB": "English",
    "AR": "Arabic",
    "DK": "Danish",
    "FI": "Finnish",
    "GE": "German",
    "IS": "Icelandic",
    "NO": "Norwegian",
    "SE": "Swedish",
  };

  static final Messages languages = Messages();
  static final LocationService _locationService = LocationService.to;

  static void pick(
    BuildContext context, {
    String title = 'Select your Language',
    required ValueChanged<Country?> onContryPicked,
  }) {
    Get.dialog(
      CountryPickerDialog(
        titlePadding: EdgeInsets.zero,
        title: Padding(
          padding: EdgeInsets.only(bottom: Get.height * 0.02),
          child: Text(title),
        ),
        searchCursorColor: Theme.of(context).textSelectionTheme.cursorColor,
        searchInputDecoration: InputDecoration(
          hintText: 'Search...',
          hintStyle: Theme.of(context).inputDecorationTheme.hintStyle,
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: Get.isDarkMode
                  ? Theme.of(context).indicatorColor.withOpacity(0.5)
                  : Theme.of(context).indicatorColor,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Get.isDarkMode
                  ? Theme.of(context).indicatorColor.withOpacity(0.5)
                  : Theme.of(context).indicatorColor,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Get.isDarkMode
                  ? Theme.of(context).indicatorColor.withOpacity(0.5)
                  : Theme.of(context).indicatorColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Get.isDarkMode
                  ? Theme.of(context).indicatorColor.withOpacity(0.5)
                  : Theme.of(context).indicatorColor,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Get.isDarkMode
                  ? Theme.of(context).indicatorColor.withOpacity(0.5)
                  : Theme.of(context).indicatorColor,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Get.isDarkMode
                  ? Theme.of(context).indicatorColor.withOpacity(0.5)
                  : Theme.of(context).indicatorColor,
            ),
          ),
          contentPadding: const EdgeInsets.all(16.0),
        ),
        isSearchable: true,
        onValuePicked: onContryPicked,
        itemFilter: (c) => [
          'GB',
          languages.keys.containsKey(_locationService.currentCountryCode)
              ? _locationService.currentCountryCode
              : "",
        ].contains(c.isoCode),
        // itemFilter: (c) => _locationService.availableCountryList
        //     .map(
        //       (Country element) => element.isoCode,
        //     )
        //     .contains(c.isoCode),
        itemBuilder: (Country _country) {
          return Row(
            children: <Widget>[
              CountryPickerUtils.getDefaultFlagImage(_country),
              SizedBox(
                width: Get.width * 0.03,
              ),
              Text(languagefilter[_country.isoCode].toString()),
            ],
          );
        },
      ),
    );
  }
}
