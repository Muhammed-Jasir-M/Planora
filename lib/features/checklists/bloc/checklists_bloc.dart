import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planora/data/models/checklist_item_model.dart';
import 'package:planora/data/models/checklist_model.dart';
import 'package:planora/data/repositories/checklists_repository.dart';

part 'checklists_event.dart';
part 'checklists_state.dart';

/// BLoC responsible for reusable quick lists and their checklist items.
///
/// Item toggles emit [ChecklistsLoaded] so the list reorders without a
/// skeleton flash; structural changes emit [ChecklistsSuccess] with a message.
class ChecklistsBloc extends Bloc<ChecklistsEvent, ChecklistsState> {
  ChecklistsBloc(this.checklistsRepo) : super(ChecklistsInitial()) {
    on<LoadChecklists>(_onLoadChecklists);
    on<AddChecklist>(_onAddChecklist);
    on<UpdateChecklist>(_onUpdateChecklist);
    on<DeleteChecklist>(_onDeleteChecklist);
    on<ToggleChecklistPin>(_onToggleChecklistPin);
    on<AddChecklistItem>(_onAddChecklistItem);
    on<UpdateChecklistItem>(_onUpdateChecklistItem);
    on<DeleteChecklistItem>(_onDeleteChecklistItem);
    on<ToggleChecklistItem>(_onToggleChecklistItem);
    on<ClearCheckedItems>(_onClearCheckedItems);
    on<UncheckAllItems>(_onUncheckAllItems);
    on<ReorderChecklistItems>(_onReorderChecklistItems);
    on<DuplicateChecklist>(_onDuplicateChecklist);
    on<ClearChecklists>(_onClearChecklists);
  }

  final ChecklistsRepository checklistsRepo;

  List<ChecklistModel> _currentChecklists = const [];

  Future<void> _reload() async {
    final lists = await checklistsRepo.getAllChecklists();
    _currentChecklists = List.unmodifiable(lists);
  }

  Future<void> _onLoadChecklists(
    LoadChecklists event,
    Emitter<ChecklistsState> emit,
  ) async {
    emit(const ChecklistsLoading());
    try {
      await _reload();
      emit(ChecklistsLoaded(_currentChecklists));
    } catch (_) {
      emit(const ChecklistsError('Could not load quick lists. Try again.'));
    }
  }

  Future<void> _onAddChecklist(
    AddChecklist event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.insertChecklist(event.checklist);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Quick list created',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not create the list. Try again.'));
    }
  }

  Future<void> _onUpdateChecklist(
    UpdateChecklist event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.updateChecklist(event.checklist);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Quick list updated',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not update the list. Try again.'));
    }
  }

  Future<void> _onDeleteChecklist(
    DeleteChecklist event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.deleteChecklist(event.checklistId);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Quick list deleted',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not delete the list. Try again.'));
    }
  }

  Future<void> _onToggleChecklistPin(
    ToggleChecklistPin event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      final checklist = _currentChecklists.firstWhere(
        (list) => list.id == event.checklistId,
      );
      final updated = checklist.copyWith(
        isPinned: !checklist.isPinned,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await checklistsRepo.updateChecklist(updated);
      await _reload();
      emit(ChecklistsLoaded(_currentChecklists));
    } catch (_) {
      emit(const ChecklistsError('Could not update the list. Try again.'));
    }
  }

  Future<void> _onAddChecklistItem(
    AddChecklistItem event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.insertItem(event.item);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Item added',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not add the item. Try again.'));
    }
  }

  Future<void> _onUpdateChecklistItem(
    UpdateChecklistItem event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.updateItem(event.item);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Item updated',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not update the item. Try again.'));
    }
  }

  Future<void> _onDeleteChecklistItem(
    DeleteChecklistItem event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.deleteItem(event.itemId);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Item removed',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not remove the item. Try again.'));
    }
  }

  Future<void> _onToggleChecklistItem(
    ToggleChecklistItem event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      final item = _findItem(event.itemId);
      if (item == null) return;
      final updated = item.copyWith(
        isChecked: !item.isChecked,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await checklistsRepo.updateItem(updated);
      await _reload();
      emit(ChecklistsLoaded(_currentChecklists));
    } catch (_) {
      emit(const ChecklistsError('Could not update the item. Try again.'));
    }
  }

  Future<void> _onClearCheckedItems(
    ClearCheckedItems event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.clearCheckedItems(event.checklistId);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Checked items cleared',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not clear checked items. Try again.'));
    }
  }

  Future<void> _onUncheckAllItems(
    UncheckAllItems event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.uncheckAllItems(event.checklistId);
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'All items unchecked',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not uncheck items. Try again.'));
    }
  }

  Future<void> _onReorderChecklistItems(
    ReorderChecklistItems event,
    Emitter<ChecklistsState> emit,
  ) async {
    final listIndex = _currentChecklists.indexWhere(
      (c) => c.id == event.checklistId,
    );
    if (listIndex == -1) return;

    final checklist = _currentChecklists[listIndex];
    final items = List<ChecklistItemModel>.from(checklist.items);
    if (event.oldIndex < 0 || event.oldIndex >= items.length) return;
    final targetIndex = event.newIndex.clamp(0, items.length - 1);
    if (targetIndex < 0 || targetIndex >= items.length) return;

    final moved = items.removeAt(event.oldIndex);
    items.insert(targetIndex, moved);
    final reindexed = [
      for (var i = 0; i < items.length; i++) items[i].copyWith(position: i),
    ];

    final nextChecklists = List<ChecklistModel>.from(_currentChecklists);
    nextChecklists[listIndex] = checklist.copyWith(items: reindexed);
    _currentChecklists = List.unmodifiable(nextChecklists);
    emit(ChecklistsLoaded(_currentChecklists));

    try {
      final orderedIds = reindexed.map((i) => i.id).whereType<int>().toList();
      await checklistsRepo.reorderItems(orderedIds);
    } catch (_) {
      emit(const ChecklistsError('Could not reorder items. Try again.'));
    }
  }

  Future<void> _onDuplicateChecklist(
    DuplicateChecklist event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      final now = DateTime.now().toIso8601String();
      final source = event.source;
      final copy = ChecklistModel(
        title: '${source.title} (Copy)',
        note: source.note,
        color: source.color,
        categoryId: source.categoryId,
        isPinned: false,
        createdAt: now,
        updatedAt: now,
      );
      final newId = await checklistsRepo.insertChecklist(copy);
      for (var i = 0; i < source.items.length; i++) {
        final item = source.items[i];
        await checklistsRepo.insertItem(
          ChecklistItemModel(
            checklistId: newId,
            title: item.title,
            quantity: item.quantity,
            unit: item.unit,
            groupName: item.groupName,
            categoryId: item.categoryId,
            isChecked: false,
            position: i,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      await _reload();
      emit(
        ChecklistsSuccess(
          checklists: _currentChecklists,
          message: 'Quick list duplicated',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not duplicate quick list. Try again.'));
    }
  }

  Future<void> _onClearChecklists(
    ClearChecklists event,
    Emitter<ChecklistsState> emit,
  ) async {
    try {
      await checklistsRepo.clearAllChecklists();
      _currentChecklists = const [];
      emit(
        const ChecklistsSuccess(
          checklists: [],
          message: 'All quick lists cleared',
        ),
      );
    } catch (_) {
      emit(const ChecklistsError('Could not clear quick lists. Try again.'));
    }
  }

  ChecklistItemModel? _findItem(int itemId) {
    for (final checklist in _currentChecklists) {
      for (final item in checklist.items) {
        if (item.id == itemId) return item;
      }
    }
    return null;
  }
}
