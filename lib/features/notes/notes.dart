import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/notes/note_editor_screen.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';
import 'package:planora/features/notes/widgets/note_card.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/section_heading.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';

enum _NotesViewMode { list, grid }

/// Dedicated notes screen with search, grid/list views and pinned notes first.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.categories});

  final List<CategoryModel> categories;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _isSearchVisible = false;
  _NotesViewMode _viewMode = _NotesViewMode.list;

  @override
  void initState() {
    super.initState();
    // Always reload so notes seeded or restored elsewhere are fresh.
    context.read<NotesBloc>().add(const LoadNotes());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<NoteModel> _matchingNotes(List<NoteModel> notes) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return notes;

    return notes.where((note) {
      if (note.title.toLowerCase().contains(query)) return true;
      if (NoteRichText.plainPreview(note.body).toLowerCase().contains(query)) {
        return true;
      }
      final category = widget.categories
          .where((c) => c.id == note.categoryId)
          .toList();
      return category.isNotEmpty &&
          category.first.name.toLowerCase().contains(query);
    }).toList();
  }

  CategoryModel? _categoryFor(String? id) {
    final matches = widget.categories.where((c) => c.id == id).toList();
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> _openForm({NoteModel? note}) async {
    final result = await Navigator.push<NoteEditorResult>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            NoteEditorScreen(categories: widget.categories, note: note),
      ),
    );
    if (result == null || !mounted) return;

    final bloc = context.read<NotesBloc>();
    if (result.deleted && note?.id != null) {
      bloc.add(DeleteNote(note!.id!));
      return;
    }
    final saved = result.saved;
    if (saved == null) return;
    if (saved.id == null) {
      bloc.add(AddNote(saved));
    } else {
      bloc.add(UpdateNote(saved));
    }
  }

  Future<void> _confirmDelete(NoteModel note) async {
    final id = note.id;
    if (id == null) return;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete this note?',
      message: '"${note.title}" will be permanently removed.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed && mounted) {
      context.read<NotesBloc>().add(DeleteNote(id));
    }
  }

  Widget _searchField() {
    final isDark = DHelperFunctions.isDarkMode(context);
    return TextField(
      controller: _searchController,
      autofocus: true,
      onChanged: (value) => setState(() => _query = value),
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Search notes...',
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: DSizes.iconSm,
          color: isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
        ),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: Icon(
                  Icons.clear_rounded,
                  size: DSizes.iconSm,
                  color: isDark
                      ? DColors.darkInkSecondary
                      : DColors.lightInkSecondary,
                ),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
        filled: true,
        fillColor: isDark ? DColors.cardDark : DColors.cardLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DSizes.md,
          vertical: DSizes.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
          borderSide: BorderSide(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: DSizes.hairlineBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
          borderSide: BorderSide(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: DSizes.hairlineBorder,
          ),
        ),
      ),
    );
  }

  Widget _noteCard(NoteModel note, {required bool isGrid}) {
    return DNoteCard(
      note: note,
      category: _categoryFor(note.categoryId),
      isGrid: isGrid,
      onTap: () => _openForm(note: note),
      onTogglePin: () {
        final id = note.id;
        if (id != null) {
          context.read<NotesBloc>().add(ToggleNotePin(id));
        }
      },
      onDelete: () => _confirmDelete(note),
    );
  }

  List<Widget> _noteSlivers(List<NoteModel> notes, {required bool isGrid}) {
    return [
      if (isGrid)
        SliverToBoxAdapter(
          child: _NotesUniformGrid(
            notes: notes,
            cardBuilder: (note) => _noteCard(note, isGrid: true),
          ),
        )
      else
        SliverList.builder(
          itemCount: notes.length,
          itemBuilder: (context, index) =>
              _noteCard(notes[index], isGrid: false),
        ),
    ];
  }

  Widget _notesContent(List<NoteModel> notes) {
    final isSearching = _query.trim().isNotEmpty;
    if (notes.isEmpty) {
      return DEmptyState(
        icon: isSearching ? Icons.search_off_rounded : Icons.notes_rounded,
        title: isSearching ? 'No matching notes' : 'No notes yet',
        subtitle: isSearching
            ? 'Try a different title, body text, or category.'
            : 'Create your first note using the button below.',
        actionLabel: isSearching ? 'Clear search' : 'Create note',
        onAction: isSearching
            ? () {
                _searchController.clear();
                setState(() => _query = '');
              }
            : () => _openForm(),
      );
    }

    final pinned = notes.where((n) => n.isPinned).toList();
    final others = notes.where((n) => !n.isPinned).toList();

    return Padding(
      padding: const EdgeInsets.only(top: DSizes.xs),
      child: CustomScrollView(
        slivers: [
          if (pinned.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: DSizes.xs),
                child: DSectionHeading(
                  title: 'Pinned',
                  showActionbutton: false,
                ),
              ),
            ),
            ..._noteSlivers(pinned, isGrid: _viewMode == _NotesViewMode.grid),
            const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
          ],
          if (others.isNotEmpty) ...[
            if (pinned.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: DSizes.xs),
                  child: DSectionHeading(
                    title: 'All notes',
                    showActionbutton: false,
                  ),
                ),
              ),
            ..._noteSlivers(others, isGrid: _viewMode == _NotesViewMode.grid),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: DSizes.md)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Notes',
        showBackArrow: true,
        actions: [
          IconButton(
            tooltip: _isSearchVisible ? 'Hide search' : 'Search notes',
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  _searchController.clear();
                  _query = '';
                }
              });
            },
            icon: Icon(
              _isSearchVisible ? Icons.search_rounded : Icons.search_outlined,
              color: _isSearchVisible ? DColors.primary : null,
            ),
          ),
          IconButton(
            tooltip: _viewMode == _NotesViewMode.grid
                ? 'Switch to list view'
                : 'Switch to grid view',
            onPressed: () {
              setState(() {
                _viewMode = _viewMode == _NotesViewMode.grid
                    ? _NotesViewMode.list
                    : _NotesViewMode.grid;
              });
            },
            icon: Icon(
              _viewMode == _NotesViewMode.grid
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
          ),
        ],
      ),
      body: BlocListener<NotesBloc, NotesState>(
        listenWhen: (previous, current) =>
            current is NotesError || current is NotesSuccess,
        listener: (context, state) {
          if (state is NotesError) {
            DHelperFunctions.showSnackBar(
              title: 'Notes',
              message: state.message,
              icon: Icons.error_outline_rounded,
              context: context,
              bgColor: DColors.terracotta,
            );
          } else if (state is NotesSuccess) {
            DHelperFunctions.showSnackBar(
              title: 'Notes',
              message: state.message,
              icon: Icons.check_circle_outline_rounded,
              context: context,
              bgColor: DColors.forestSage,
            );
          }
        },
        child: BlocBuilder<NotesBloc, NotesState>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, state) {
            if (state is NotesInitial || state is NotesLoading) {
              return const _NotesSkeleton();
            }
            if (state is NotesError) {
              return DEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load notes',
                subtitle: state.message,
                actionLabel: 'Try again',
                onAction: () =>
                    context.read<NotesBloc>().add(const LoadNotes()),
              );
            }

            final notes = state is NotesLoaded
                ? state.notes
                : state is NotesSuccess
                ? state.notes
                : const <NoteModel>[];

            return SafeArea(
              child: Column(
                children: [
                  if (_isSearchVisible)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DSizes.defaultSpace,
                        DSizes.sm,
                        DSizes.defaultSpace,
                        DSizes.xs,
                      ),
                      child: _searchField(),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DSizes.defaultSpace,
                      ),
                      child: _notesContent(_matchingNotes(notes)),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.sm,
          DSizes.defaultSpace,
          DSizes.md,
        ),
        child: DButton(
          btnTitle: 'New note',
          icon: Icons.add_rounded,
          width: double.infinity,
          onTap: () => _openForm(),
        ),
      ),
    );
  }
}

/// Uniform two-column grid where paired cards in each row match height
/// cleanly without leaving uneven empty space.
class _NotesUniformGrid extends StatelessWidget {
  const _NotesUniformGrid({required this.notes, required this.cardBuilder});

  final List<NoteModel> notes;
  final Widget Function(NoteModel note) cardBuilder;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < notes.length; i += 2) {
      final first = notes[i];
      final second = i + 1 < notes.length ? notes[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: DSizes.sm),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cardBuilder(first)),
                const SizedBox(width: DSizes.sm),
                Expanded(
                  child: second == null
                      ? const SizedBox.shrink()
                      : cardBuilder(second),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _NotesSkeleton extends StatelessWidget {
  const _NotesSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    return DShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.sm,
          DSizes.defaultSpace,
          DSizes.defaultSpace,
        ),
        itemCount: 5,
        itemBuilder: (context, index) => Container(
          margin: const EdgeInsets.only(bottom: DSizes.sm),
          padding: const EdgeInsets.all(DSizes.md),
          decoration: BoxDecoration(
            color: isDark ? DColors.cardDark : DColors.cardLight,
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: DSizes.hairlineBorder,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DSkeletonBox(
                width: DSizes.buttonWidth + DSizes.sm,
                height: DSizes.iconXs,
              ),
              SizedBox(height: DSizes.sm),
              DSkeletonBox(height: DSizes.sm),
              SizedBox(height: DSizes.xs),
              DSkeletonBox(width: DSizes.buttonWidth * 1.5, height: DSizes.sm),
            ],
          ),
        ),
      ),
    );
  }
}
