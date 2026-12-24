import 'package:flutter_test/flutter_test.dart';
import 'package:planora/data/models/note_model.dart';

void main() {
  group('NoteModel dailyDate', () {
    test(
      'serializes and deserializes dailyDate via toMap/fromMap/copyWith',
      () {
        const note = NoteModel(
          id: 1,
          title: '24 Dec 2026',
          body: 'Daily reflection',
          color: NoteModel.defaultColor,
          isPinned: false,
          dailyDate: '2026-12-24',
          createdAt: '2026-12-24T10:00:00Z',
          updatedAt: '2026-12-24T10:00:00Z',
        );

        final map = note.toMap();
        expect(map['dailyDate'], '2026-12-24');

        final restored = NoteModel.fromMap(map);
        expect(restored.dailyDate, '2026-12-24');
        expect(restored, note);

        final cleared = restored.copyWith(dailyDate: null);
        expect(cleared.dailyDate, isNull);
      },
    );
  });
}
