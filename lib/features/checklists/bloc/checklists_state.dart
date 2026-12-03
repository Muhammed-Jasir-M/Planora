part of 'checklists_bloc.dart';

abstract class ChecklistsState extends Equatable {
  const ChecklistsState();

  @override
  List<Object?> get props => [];
}

class ChecklistsInitial extends ChecklistsState {
  const ChecklistsInitial();
}

class ChecklistsLoading extends ChecklistsState {
  const ChecklistsLoading();
}

class ChecklistsLoaded extends ChecklistsState {
  const ChecklistsLoaded(this.checklists);

  final List<ChecklistModel> checklists;

  @override
  List<Object?> get props => [checklists];
}

class ChecklistsSuccess extends ChecklistsState {
  const ChecklistsSuccess({required this.checklists, required this.message});

  final List<ChecklistModel> checklists;
  final String message;

  @override
  List<Object?> get props => [checklists, message];
}

class ChecklistsError extends ChecklistsState {
  const ChecklistsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
