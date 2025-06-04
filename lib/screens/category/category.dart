import 'package:dedo/bloc/category/category_bloc.dart';
import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/models/category_model.dart';
import 'package:dedo/screens/category/widgets/category_item.dart';
import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:dedo/widgets/appbar.dart';
import 'package:dedo/widgets/button.dart';
import 'package:dedo/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _nameController = TextEditingController();

  Color _selectedColor = DColors.categoryColors.first;

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryError) {
          DHelperFunctions.showSnackBar(
            title: "Error",
            message: state.message,
            icon: Icons.error,
            context: context,
            bgColor: Colors.red,
          );
        } else if (state is CategorySuccess) {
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
        appBar: DAppBar(
          showBackArrow: true,
          title: Text(
            'Categories',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),

        body: Padding(
          padding: const EdgeInsets.all(DSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DTextFormField(
                title: "Title",
                hintText: "Enter your title",
                prefixIcon: Icons.title,
                controller: _nameController,
                suffixIcon: Icons.clear,
                onIconPressed: () {
                  _nameController.clear();
                  setState(() => _selectedColor = DColors.categoryColors.first);
                },
              ),

              const SizedBox(height: DSizes.spaceBtwItems),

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
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: DSizes.sm),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: color,
                            child:
                                _selectedColor.value == color.value
                                    ? Icon(
                                      Icons.done,
                                      color: Colors.black,
                                      size: DSizes.iconSm,
                                    )
                                    : null,
                          ),
                        ),
                      );
                    }).toList(),
              ),

              const SizedBox(height: DSizes.spaceBtwSections),

              Center(
                child: DButton(
                  btnTitle: 'Add Category',
                  width: 150,
                  height: 50,
                  onTap: () => _addCategory(),
                ),
              ),

              const SizedBox(height: DSizes.spaceBtwSections),

              Center(
                child: const Text(
                  'Your Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: DSizes.sm),

              Expanded(
                child: BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    // Handle loading state
                    if (state is CategoryLoading) {
                      return const SizedBox(
                        height: 100,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    // Handle error state
                    if (state is CategoryError) {
                      return SizedBox(
                        height: 100,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error, color: Colors.red),
                              SizedBox(height: 8),
                              Text(state.message),
                            ],
                          ),
                        ),
                      );
                    }

                    // Get categories from either CategoryLoaded or CategorySuccess state
                    List<dynamic> categories = [];
                    if (state is CategoryLoaded) {
                      categories = state.categories;
                    } else if (state is CategorySuccess) {
                      categories = state.categories;
                    }

                    // Handle empty categories
                    if (categories.isEmpty) {
                      return SizedBox(
                        height: 100,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 32,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No categories available',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return CategoryItem(
                          category: category,
                          onDelete: () {
                            final taskState = context.read<TaskBloc>().state;

                            if (taskState is TaskDataLoaded) {
                              final hasTasks = taskState.tasks.any(
                                (task) => task.categoryId == category.id,
                              );

                              if (hasTasks) {
                                DHelperFunctions.showSnackBar(
                                  title: "Cannot Delete",
                                  message: "Category has associated tasks",
                                  icon: Icons.error,
                                  context: context,
                                  bgColor: Colors.red,
                                );
                                return;
                              }
                            }

                            context.read<CategoryBloc>().add(
                              DeleteCategory(category.id),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addCategory() {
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

    final category = CategoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      color: _selectedColor.value,
    );

    context.read<CategoryBloc>().add(AddCategory(category));

    _nameController.clear();
  }
}
