part of 'notes_bloc.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object?> get props => [];
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  const NotesLoaded(this.notes);

  final List<NoteModel> notes;

  @override
  List<Object?> get props => [notes];
}

class NotesSuccess extends NotesState {
  const NotesSuccess({required this.notes, required this.message});

  final List<NoteModel> notes;
  final String message;

  @override
  List<Object?> get props => [notes, message];
}

class NotesError extends NotesState {
  const NotesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
