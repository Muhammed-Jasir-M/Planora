import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:planora/core/constants/category_icons.dart' as app_icons;
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/widgets/all_category_list_section.dart';
import 'package:planora/shared/widgets/category_form_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  /// Backward-compatible accessor for all screens that reference CategoryScreen.categoryIcons
  static List<FaIconData> get categoryIcons => app_icons.categoryIcons;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryError) {
          DHelperFunctions.showSnackBar(
            title: 'Error',
            message: state.message,
            icon: Icons.error,
            context: context,
            bgColor: DColors.terracotta,
          );
        }
        if (state is CategorySuccess) {
          DHelperFunctions.showSnackBar(
            title: 'Success',
            message: state.message,
            icon: Icons.check_circle,
            context: context,
            bgColor: DColors.forestSage,
          );
        }
      },
      child: Scaffold(
        appBar: tabScreenAppBar(
          context,
          title: 'Categories',
          showBackArrow: true,
        ),
        body: const Padding(
          padding: EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            DSizes.sm,
            DSizes.defaultSpace,
            0,
          ),
          child: DAllCategoryListSection(),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            DSizes.sm,
            DSizes.defaultSpace,
            DSizes.md,
          ),
          child: DButton(
            btnTitle: 'New Category',
            icon: Icons.add_rounded,
            width: double.infinity,
            onTap: () => showCategoryFormSheet(context),
          ),
        ),
      ),
    );
  }
}
