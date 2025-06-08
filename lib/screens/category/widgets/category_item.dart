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

      child: ListTile(
        // Circular colored dot representing the category color
        leading: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Color(category.color), // Color from category model
            shape: BoxShape.circle,
          ),
        ),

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
                  title: const Text('Confirm Delete'),
                  content: const Text(
                    'Are you sure you want to delete this category?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop(); // Close dialog
                      },
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        // Trigger the deletion
                        onDelete();

                        Navigator.of(dialogContext).pop(); // Close dialog
                      },
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
