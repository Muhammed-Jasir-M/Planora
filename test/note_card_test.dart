import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planora/core/theme/theme.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/notes/widgets/note_card.dart';

void main() {
  const longNote = NoteModel(
    id: 1,
    title: 'This is a deliberately long note title for overflow coverage',
    body: 'A long body that needs to wrap across multiple lines while the card is narrow and the text scale is increased.',
    color: 0xFF00B2E7,
    categoryId: 'work',
    isPinned: true,
    createdAt: '2026-12-01T09:00:00.000',
    updatedAt: '2026-12-03T14:30:00.000',
  );

  const shortNote = NoteModel(
    id: 2,
    title: 'Milk',
    body: '',
    color: 0xFF4CAF50,
    isPinned: false,
    createdAt: '2026-12-01T09:00:00.000',
    updatedAt: '2026-12-03T14:30:00.000',
  );

  const category = CategoryModel(
    id: 'work',
    name: 'Professional Development',
    color: 0xFF4B68FF,
    iconIndex: 1,
  );

  Widget buildCard({
    required NoteModel note,
    required bool isGrid,
    required double width,
    double? height,
    double textScale = 1.0,
  }) {
    return MaterialApp(
      theme: DAppTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            height: height,
            child: DNoteCard(
              note: note,
              category: category,
              isGrid: isGrid,
              onTap: () {},
              onTogglePin: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('grid card does not overflow in a narrow cell at 1.5x text', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildCard(note: longNote, isGrid: true, width: 140, textScale: 1.5),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('list card does not overflow at a large text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildCard(
        note: longNote,
        isGrid: false,
        width: 320,
        height: 420,
        textScale: 1.5,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('grid card height follows its content', (tester) async {
    await tester.pumpWidget(
      buildCard(note: shortNote, isGrid: true, width: 140),
    );
    final shortHeight = tester.getSize(find.byType(DNoteCard)).height;

    await tester.pumpWidget(
      buildCard(note: longNote, isGrid: true, width: 140),
    );
    final longHeight = tester.getSize(find.byType(DNoteCard)).height;

    expect(longHeight, greaterThan(shortHeight));
  });

  testWidgets('list view shows individual pin and delete actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildCard(note: longNote, isGrid: false, width: 360),
    );

    expect(find.byTooltip('Unpin note'), findsOneWidget);
    expect(find.byTooltip('Delete note'), findsOneWidget);
  });

  testWidgets('grid view keeps a compact actions menu', (tester) async {
    await tester.pumpWidget(
      buildCard(note: longNote, isGrid: true, width: 160),
    );

    expect(find.byTooltip('Note actions'), findsOneWidget);
  });
}
