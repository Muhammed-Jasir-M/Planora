import 'package:dedo/models/category_model.dart';
import 'package:flutter/material.dart';

class CategoryItem extends StatelessWidget {
  // The category data to display
  final CategoryModel category;

  // Callback function to execute when delete button is pressed
  final VoidCallback onDelete;

  const CategoryItem({
    super.key,
    required this.category,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      // Adds vertical spacing between category items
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
          // Displays the category name
          title: Text(category.name),

          // Delete icon button, triggers onDelete callback when tapped
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext dialogContext) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    title: const Text(
                      'Confirm Delete',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    content: const Text(
                      'Are you sure you want to delete this category?',
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                    actionsPadding: const EdgeInsets.only(right: 8, bottom: 8),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          onDelete();
                          Navigator.of(dialogContext).pop();
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
