part of 'checklists_bloc.dart';

abstract class ChecklistsEvent extends Equatable {
  const ChecklistsEvent();

  @override
  List<Object?> get props => [];
}

class LoadChecklists extends ChecklistsEvent {
  const LoadChecklists();
}

class AddChecklist extends ChecklistsEvent {
  const AddChecklist(this.checklist);

  final ChecklistModel checklist;

  @override
  List<Object?> get props => [checklist];
}

class UpdateChecklist extends ChecklistsEvent {
  const UpdateChecklist(this.checklist);

  final ChecklistModel checklist;

  @override
  List<Object?> get props => [checklist];
}

class DeleteChecklist extends ChecklistsEvent {
  const DeleteChecklist(this.checklistId);

  final int checklistId;

  @override
  List<Object?> get props => [checklistId];
}

class ToggleChecklistPin extends ChecklistsEvent {
  const ToggleChecklistPin(this.checklistId);

  final int checklistId;

  @override
  List<Object?> get props => [checklistId];
}

class AddChecklistItem extends ChecklistsEvent {
  const AddChecklistItem(this.item);

  final ChecklistItemModel item;

  @override
  List<Object?> get props => [item];
}

class UpdateChecklistItem extends ChecklistsEvent {
  const UpdateChecklistItem(this.item);

  final ChecklistItemModel item;

  @override
  List<Object?> get props => [item];
}

class DeleteChecklistItem extends ChecklistsEvent {
  const DeleteChecklistItem(this.itemId);

  final int itemId;

  @override
  List<Object?> get props => [itemId];
}

class ToggleChecklistItem extends ChecklistsEvent {
  const ToggleChecklistItem(this.itemId);

  final int itemId;

  @override
  List<Object?> get props => [itemId];
}

class ClearCheckedItems extends ChecklistsEvent {
  const ClearCheckedItems(this.checklistId);

  final int checklistId;

  @override
  List<Object?> get props => [checklistId];
}

class UncheckAllItems extends ChecklistsEvent {
  const UncheckAllItems(this.checklistId);

  final int checklistId;

  @override
  List<Object?> get props => [checklistId];
}

class ReorderChecklistItems extends ChecklistsEvent {
  const ReorderChecklistItems({
    required this.checklistId,
    required this.oldIndex,
    required this.newIndex,
  });

  final int checklistId;
  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [checklistId, oldIndex, newIndex];
}

class DuplicateChecklist extends ChecklistsEvent {
  const DuplicateChecklist(this.source);

  final ChecklistModel source;

  @override
  List<Object?> get props => [source];
}

class ClearChecklists extends ChecklistsEvent {
  const ClearChecklists();
}
