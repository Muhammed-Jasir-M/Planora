part of 'notes_bloc.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotes extends NotesEvent {
  const LoadNotes({this.includeDailyNotes = false});

  final bool includeDailyNotes;

  @override
  List<Object?> get props => [includeDailyNotes];
}

class AddNote extends NotesEvent {
  const AddNote(this.note);

  final NoteModel note;

  @override
  List<Object?> get props => [note];
}

class UpdateNote extends NotesEvent {
  const UpdateNote(this.note);

  final NoteModel note;

  @override
  List<Object?> get props => [note];
}

class DeleteNote extends NotesEvent {
  const DeleteNote(this.noteId);

  final int noteId;

  @override
  List<Object?> get props => [noteId];
}

class ToggleNotePin extends NotesEvent {
  const ToggleNotePin(this.noteId);

  final int noteId;

  @override
  List<Object?> get props => [noteId];
}

class DuplicateNote extends NotesEvent {
  const DuplicateNote(this.noteId);

  final int noteId;

  @override
  List<Object?> get props => [noteId];
}

class ClearNotes extends NotesEvent {
  const ClearNotes();
}
