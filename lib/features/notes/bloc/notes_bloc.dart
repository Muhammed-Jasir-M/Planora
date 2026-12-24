import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/data/repositories/notes_repository.dart';

part 'notes_event.dart';
part 'notes_state.dart';

/// BLoC responsible for loading and mutating user notes.
///
/// It never mutates a list or model that has already been emitted.
class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc(this.notesRepo) : super(NotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<AddNote>(_onAddNote);
    on<UpdateNote>(_onUpdateNote);
    on<DeleteNote>(_onDeleteNote);
    on<ToggleNotePin>(_onToggleNotePin);
    on<DuplicateNote>(_onDuplicateNote);
    on<ClearNotes>(_onClearNotes);
  }

  final NotesRepository notesRepo;

  List<NoteModel> _currentNotes = const [];
  bool _includeDailyNotes = false;

  Future<void> _onLoadNotes(LoadNotes event, Emitter<NotesState> emit) async {
    _includeDailyNotes = event.includeDailyNotes;
    emit(NotesLoading());
    try {
      final notes = await notesRepo.getAllNotes(
        includeDailyNotes: _includeDailyNotes,
      );
      _currentNotes = List.unmodifiable(notes);
      emit(NotesLoaded(_currentNotes));
    } catch (_) {
      emit(const NotesError('Could not load notes. Please try again.'));
    }
  }

  Future<void> _reloadNotes() async {
    final notes = await notesRepo.getAllNotes(
      includeDailyNotes: _includeDailyNotes,
    );
    _currentNotes = List.unmodifiable(notes);
  }

  Future<void> _onAddNote(AddNote event, Emitter<NotesState> emit) async {
    emit(NotesLoading());
    try {
      await notesRepo.insertNote(event.note);
      await _reloadNotes();
      emit(NotesSuccess(notes: _currentNotes, message: 'Note added'));
    } catch (_) {
      emit(const NotesError('Could not add the note. Please try again.'));
    }
  }

  Future<void> _onUpdateNote(UpdateNote event, Emitter<NotesState> emit) async {
    emit(NotesLoading());
    try {
      await notesRepo.updateNote(event.note);
      await _reloadNotes();
      emit(NotesSuccess(notes: _currentNotes, message: 'Note updated'));
    } catch (_) {
      emit(const NotesError('Could not save the note. Please try again.'));
    }
  }

  Future<void> _onDeleteNote(DeleteNote event, Emitter<NotesState> emit) async {
    emit(NotesLoading());
    try {
      await notesRepo.deleteNote(event.noteId);
      await _reloadNotes();
      emit(NotesSuccess(notes: _currentNotes, message: 'Note deleted'));
    } catch (_) {
      emit(const NotesError('Could not delete the note. Please try again.'));
    }
  }

  /// Toggles the pin state without showing a loading state.
  Future<void> _onToggleNotePin(
    ToggleNotePin event,
    Emitter<NotesState> emit,
  ) async {
    try {
      final note = _currentNotes.firstWhere((n) => n.id == event.noteId);
      final updated = note.copyWith(
        isPinned: !note.isPinned,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await notesRepo.updateNote(updated);
      await _reloadNotes();
      emit(
        NotesSuccess(
          notes: _currentNotes,
          message: updated.isPinned ? 'Note pinned' : 'Note unpinned',
        ),
      );
    } catch (_) {
      emit(const NotesError('Could not update the note. Please try again.'));
    }
  }

  Future<void> _onDuplicateNote(
    DuplicateNote event,
    Emitter<NotesState> emit,
  ) async {
    try {
      final note = _currentNotes.firstWhere((n) => n.id == event.noteId);
      final nowIso = DateTime.now().toIso8601String();
      final copy = NoteModel(
        title: note.title.trim().isEmpty
            ? 'Copy of note'
            : '${note.title} (Copy)',
        body: note.body,
        color: note.color,
        categoryId: note.categoryId,
        isPinned: false,
        createdAt: nowIso,
        updatedAt: nowIso,
      );
      await notesRepo.insertNote(copy);
      await _reloadNotes();
      emit(NotesSuccess(notes: _currentNotes, message: 'Note duplicated'));
    } catch (_) {
      emit(const NotesError('Could not duplicate the note. Please try again.'));
    }
  }

  Future<void> _onClearNotes(ClearNotes event, Emitter<NotesState> emit) async {
    emit(NotesLoading());
    try {
      await notesRepo.clearAllNotes();
      _currentNotes = const [];
      emit(const NotesSuccess(notes: [], message: 'All notes cleared'));
    } catch (_) {
      emit(const NotesError('Could not clear notes. Please try again.'));
    }
  }
}
