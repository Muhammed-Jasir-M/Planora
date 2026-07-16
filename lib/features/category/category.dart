import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/features/category/widgets/all_category_list_section.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/button.dart';
import 'package:dedo/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  static const List<IconData> categoryIcons = [
    Icons.folder_outlined,
    Icons.work_outline_rounded,
    Icons.person_outline_rounded,
    Icons.favorite_outline_rounded,
    Icons.shopping_cart_outlined,
    Icons.book_outlined,
    Icons.fitness_center_rounded,
    Icons.flight_takeoff_rounded,
    Icons.sports_esports_outlined,
    Icons.home_outlined,
  ];

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // Controller for the category name input field
  final _nameController = TextEditingController();

  // Initially selected color for the category, default to first color
  Color _selectedColor = DColors.categoryColors.first;
  int _selectedIconIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load existing categories when screen initializes
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    // Dispose the controller to free resources
    _nameController.dispose();
    super.dispose();
  }

  void _showAddCategorySheet({CategoryModel? category}) {
    if (category != null) {
      _nameController.text = category.name;
      _selectedColor = Color(category.color);
      _selectedIconIndex = category.iconIndex;
    } else {
      _nameController.clear();
      _selectedColor = DColors.categoryColors.first;
      _selectedIconIndex = 0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor:
          Theme.of(context).brightness == Brightness.dark
              ? DColors.dark
              : DColors.light,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                DSizes.md,
                DSizes.md,
                DSizes.md,
                MediaQuery.of(context).viewInsets.bottom + DSizes.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    category != null ? "Edit Category" : "Add New Category",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: DSizes.md),
                  DTextFormField(
                    title: "Title",
                    hintText: "Enter category title",
                    prefixIcon: Icons.title,
                    controller: _nameController,
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    'Color',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: DSizes.sm),
                  Wrap(
                    spacing: 8,
                    children:
                        DColors.categoryColors.map((color) {
                          final isSelected =
                              _selectedColor.toARGB32() == color.toARGB32();
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                setState(() {
                                  _selectedColor = color;
                                });
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(right: DSizes.sm),
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: color,
                                child:
                                    isSelected
                                        ? const Icon(
                                          Icons.done,
                                          color: Colors.black,
                                          size: 16,
                                        )
                                        : null,
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    'Icon',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: DSizes.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(CategoryScreen.categoryIcons.length, (index) {
                      final icon = CategoryScreen.categoryIcons[index];
                      final isSelected = _selectedIconIndex == index;
                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            setState(() {
                              _selectedIconIndex = index;
                            });
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? _selectedColor.withValues(alpha: 0.2)
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? _selectedColor : Colors.grey.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            icon,
                            color: isSelected ? _selectedColor : (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black87),
                            size: 20,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: DSizes.lg),
                  Center(
                    child: DButton(
                      btnTitle:
                          category != null ? 'Update Category' : 'Add Category',
                      width: double.infinity,
                      height: 50,
                      onTap: () {
                        if (_nameController.text.isEmpty) {
                          DHelperFunctions.showSnackBar(
                            title: "Error",
                            message: "Category name is required",
                            icon: Icons.error,
                            context: context,
                            bgColor: Colors.red,
                          );
                          return;
                        }
                        if (category != null) {
                          final updated = CategoryModel(
                            id: category.id,
                            name: _nameController.text.trim(),
                            color: _selectedColor.toARGB32(),
                            iconIndex: _selectedIconIndex,
                          );
                          context.read<CategoryBloc>().add(
                            UpdateCategory(updated),
                          );
                        } else {
                          _addCategory();
                        }
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(height: DSizes.sm),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _nameController.clear();
      setState(() {
        _selectedColor = DColors.categoryColors.first;
        _selectedIconIndex = 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        // Show snackbar on error state
        if (state is CategoryError) {
          DHelperFunctions.showSnackBar(
            title: "Error",
            message: state.message,
            icon: Icons.error,
            context: context,
            bgColor: Colors.red,
          );
        }
        // Show snackbar on success state
        if (state is CategorySuccess) {
          DHelperFunctions.showSnackBar(
            title: "Success",
            message: state.message,
            icon: Icons.check_circle,
            context: context,
            bgColor: Colors.green,
          );
        }
      },
      child: Scaffold(
        // Custom app bar with back arrow, title, and action to add category
        appBar: DAppBar(
          showBackArrow: true,
          title: Text(
            'Categories',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(
            DSizes.md,
            DSizes.sm,
            DSizes.md,
            DSizes.md,
          ),
          child: DButton(
            btnTitle: 'Add Category',
            icon: Icons.add_rounded,
            width: double.infinity,
            height: 52,
            textColor: Colors.white,
            iconColor: Colors.white,
            onTap: () => _showAddCategorySheet(),
          ),
        ),

        body: Padding(
          padding: const EdgeInsets.all(DSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Expanded widget to hold the categories list
              Expanded(
                child: DAllCategoryListSection(
                  onEditCategory:
                      (category) => _showAddCategorySheet(category: category),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Function to add a new category after validating input
  void _addCategory() {
    // Create new category model
    final category = CategoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      color: _selectedColor.toARGB32(),
      iconIndex: _selectedIconIndex,
    );

    // Dispatch event to add category
    context.read<CategoryBloc>().add(AddCategory(category));

    // Clear the input field after adding
    _nameController.clear();
  }
}
