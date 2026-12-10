import 'package:flutter/material.dart';
// import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../wrapper_files/padding_wrapper.dart';
import 'form_input_field.dart';

class SearchBar2 extends StatelessWidget {
  final bool isSliverItem;
  final String searchFrom;
  final ReactiveFormBuilderCreator form;
  final VoidCallback onSubmit;
  final bool showSearchField;
  final ValueChanged<bool> onSearchVisibility;
  const SearchBar2({
    Key? key,
    this.isSliverItem = true,
    this.showSearchField = true,
    this.searchFrom = '',
    required this.form,
    required this.onSubmit,
    required this.onSearchVisibility,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return isSliverItem
        ? SliverVisibility(
            visible: showSearchField,
            sliver: PaddingWrapper(
              isSliverItem: isSliverItem,
              topPadding: Get.height * 0.01,
              child: SliverToBoxAdapter(
                child: _buildSearchField(context),
              ),
            ),
          )
        : Visibility(
            visible: showSearchField,
            child: PaddingWrapper(
              isSliverItem: isSliverItem,
              topPadding: Get.height * 0.01,
              child: _buildSearchField(context),
            ),
          );
  }

  Widget _buildSearchField(BuildContext context) {
    return ReactiveFormBuilder(
      form: form,
      builder: (BuildContext context, FormGroup _form, Widget? child) {
        return FormTextInputField(
          formControlName: 'search',
          hintText: searchFrom.isEmpty ? 'Search...' : 'Seach in $searchFrom',
          onEditingComplete: () {
            _form.unfocus();
            onSubmit();
          },
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          prefixIcon: Icon(
            IconlyLight.search,
            color: Theme.of(context).iconTheme.color,
            size: 24,
          ),
          suffixIcon: ReactiveFormConsumer(
            builder:
                (BuildContext context, FormGroup _consumeForm, Widget? child) {
              return Visibility(
                visible: _consumeForm.control('search').value != null &&
                    _consumeForm.control('search').value != '',
                child: IconButton(
                  onPressed: () {
                    _consumeForm.control('search').patchValue('');
                    _form.reset();

                    onSearchVisibility(!showSearchField);
                  },
                  icon: Icon(
                    Icons.clear,
                    color: Theme.of(context).iconTheme.color,
                    size: 24,
                  ),
                ),
              );
            },
          ),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                Get.width * 0.02,
              ),
              borderSide: BorderSide(
                color: Theme.of(context).iconTheme.color!,
              )),
        );
      },
    );
  }
}
