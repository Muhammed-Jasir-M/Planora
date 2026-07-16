import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

class CategoryItem extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const CategoryItem({
    super.key,
    required this.category,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 6,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [
              Color(category.color),
              Color(category.color),
              Colors.white,
            ],
          ),
        ),
        child: ListTile(
          title: Text(
            category.name,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final confirm = await DHelperFunctions.showConfirmDialog(
                    context: context,
                    title: 'Confirm Delete',
                    message: 'Are you sure you want to delete this category?',
                    confirmText: 'Delete',
                    isDestructive: true,
                  );
                  if (confirm) {
                    onDelete();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
