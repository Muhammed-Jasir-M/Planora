# BLoC & State Management Standards — Planora (Dedo)

This project uses `flutter_bloc: ^9.1.0` with `bloc: ^9.0.0` and `equatable: ^2.0.7` for predictable, reactive, and testable state management.

---

## 1. Feature BLoC Structure

Each feature maintains its own BLoC trio inside `lib/features/<feature>/bloc/`:
```
lib/features/<feature>/bloc/
├── <feature>_bloc.dart
├── <feature>_event.dart
└── <feature>_state.dart
```

Active BLoCs:
- `TaskBloc`: Manages task loading, addition, updates, deletion, completion toggling, and date filtering.
- `CategoryBloc`: Manages category loading, creation, deletion, and selection.
- `ThemeBloc`: Manages light/dark theme state transitions.

---

## 2. Event Standards

- **Class Definition**:
  - All events must extend `Equatable` with an abstract base event:
    ```dart
    abstract class TaskEvent extends Equatable {
      const TaskEvent();
      @override
      List<Object?> get props => [];
    }
    ```
- **Naming Convention**:
  - Name events imperatively using `<Verb><Subject>` (e.g. `LoadTasks`, `AddTask`, `UpdateTask`, `DeleteTask`, `ToggleTaskStatus`).
  - Events must contain immutable payload data (e.g. `final TaskModel task;`).

---

## 3. State Standards

- **Class Definition**:
  - All states must extend `Equatable` and accurately implement `List<Object?> get props`:
    ```dart
    abstract class TaskState extends Equatable {
      const TaskState();
      @override
      List<Object?> get props => [];
    }
    ```
- **Canonical Lifecycle States**:
  Every feature BLoC should define standard lifecycle states:
  - `<Feature>Initial`: Default state before data is requested.
  - `<Feature>Loading`: Emitted while an asynchronous operation is in flight.
  - `<Feature>Loaded`: Emitted on successful resolution with the strongly typed payload.
  - `<Feature>Error`: Emitted on failure, containing a descriptive error message (`final String message`).
- **Immutability**:
  - States and their nested collections must be immutable. Use `List.unmodifiable` or create new list copies when updating.

---

## 4. BLoC Logic Implementation

- **Handler Registration**:
  - Register handlers in the constructor via `on<Event>(_handler)`:
    ```dart
    class TaskBloc extends Bloc<TaskEvent, TaskState> {
      TaskBloc({required TaskRepository repository})
          : _repository = repository,
            super(TaskInitial()) {
        on<LoadTasks>(_onLoadTasks);
        on<AddTask>(_onAddTask);
      }
      final TaskRepository _repository;
      ...
    }
    ```
- **Error Handling**:
  - All async handlers must be wrapped in `try-catch`:
    ```dart
    Future<void> _onLoadTasks(
      LoadTasks event,
      Emitter<TaskState> emit,
    ) async {
      emit(TaskLoading());
      try {
        final tasks = await _repository.getTasks();
        emit(TaskLoaded(tasks));
      } catch (e) {
        emit(TaskError(e.toString()));
      }
    }
    ```
- **Zero UI Knowledge**:
  - BLoCs must never import `BuildContext`, `MaterialApp`, or UI widgets.
  - BLoCs must never query SQLite directly; they consume repositories.

---

## 5. UI Integration & Rebuild Prevention

- **`BlocBuilder`**: Use for rebuilding UI widgets based on state. Always provide `buildWhen` when only a sub-property triggers the rebuild:
  ```dart
  BlocBuilder<TaskBloc, TaskState>(
    buildWhen: (previous, current) => previous.tasks != current.tasks,
    builder: (context, state) {
      if (state is TaskLoading) return const Center(child: CircularProgressIndicator());
      if (state is TaskLoaded) return TaskListView(tasks: state.tasks);
      return const SizedBox.shrink();
    },
  )
  ```
- **`BlocListener`**: Use strictly for side-effects (navigation, dialogs, SnackBars).
- **`BlocConsumer`**: Use only when both rebuilding and side-effects are needed simultaneously.
