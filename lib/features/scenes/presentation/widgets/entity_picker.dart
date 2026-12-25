import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/l10n_extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../studios/presentation/providers/studio_list_provider.dart';
import '../../../performers/presentation/providers/performer_list_provider.dart';
import '../../../tags/presentation/providers/tag_list_provider.dart';
import '../providers/scene_list_provider.dart';
import '../../../galleries/presentation/providers/gallery_list_provider.dart';
import '../../../studios/domain/entities/studio.dart';
import '../../../performers/domain/entities/performer.dart';
import '../../../tags/domain/entities/tag.dart';
import '../../domain/entities/scene.dart';
import '../../../galleries/domain/entities/gallery.dart';
import '../../../groups/domain/entities/group.dart';
import '../../../groups/presentation/providers/group_list_provider.dart';

class EntityPicker<T> extends ConsumerStatefulWidget {
  final String title;
  final String providerType; // 'studio', 'performer', 'tag'
  final bool multiSelect;
  final List<String>? initialSelection;

  const EntityPicker({
    required this.title,
    required this.providerType,
    this.multiSelect = false,
    this.initialSelection,
    super.key,
  });

  @override
  ConsumerState<EntityPicker<T>> createState() => _EntityPickerState<T>();
}

class _EntityPickerState<T> extends ConsumerState<EntityPicker<T>> {
  final _searchController = TextEditingController();
  final Set<String> _selectedIds = {};
  final Map<String, T> _selectedEntities = {};
  late Future<List<dynamic>> _itemsFuture;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialSelection != null) {
      _selectedIds.addAll(widget.initialSelection!);
    }
    _itemsFuture = _loadItems('');
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: SizedBox(
        width: double.maxFinite,
        // Using MediaQuery.sizeOf(context) instead of MediaQuery.of(context).size
        // to prevent unnecessary rebuilds when unrelated MediaQueryData properties change.
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              textInputAction: TextInputAction.next,
              controller: _searchController,
              decoration: InputDecoration(
                hintText: context.l10n.common_search_placeholder,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: context.l10n.common_clear,
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _updateQuery('');
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (query) {
                _searchDebounce?.cancel();
                _searchDebounce = Timer(
                  const Duration(milliseconds: 250),
                  () => _updateQuery(query),
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: _itemsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        context.l10n.common_error(snapshot.error.toString()),
                      ),
                    );
                  }
                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return Center(child: Text(context.l10n.common_no_items));
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final String id = entityPickerId(item);
                      final String name = _getName(item);
                      final isSelected = _selectedIds.contains(id);

                      return CheckboxListTile(
                        title: Text(name),
                        value: isSelected,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              if (!widget.multiSelect) {
                                _selectedIds.clear();
                                _selectedEntities.clear();
                              }
                              _selectedIds.add(id);
                              _selectedEntities[id] = item as T;
                            } else {
                              _selectedIds.remove(id);
                              _selectedEntities.remove(id);
                            }
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.common_cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (widget.multiSelect) {
              Navigator.of(context).pop(
                _selectedIds
                    .map((id) => _selectedEntities[id])
                    .whereType<T>()
                    .toList(),
              );
              return;
            }
            Navigator.of(context).pop(_selectedEntity);
          },
          child: Text(context.l10n.common_done),
        ),
      ],
    );
  }

  T? get _selectedEntity {
    for (final id in _selectedIds) {
      final entity = _selectedEntities[id];
      if (entity != null) return entity;
    }
    return null;
  }

  void _updateQuery(String query) {
    _searchDebounce?.cancel();
    setState(() {
      _itemsFuture = _loadItems(query);
    });
  }

  Future<List<dynamic>> _loadItems(String query) {
    final filter = query.isEmpty ? null : query;
    switch (widget.providerType) {
      case 'studio':
        return _loadWithSelection(
          () => ref.read(studioRepositoryProvider).findStudios(filter: filter),
        );
      case 'performer':
        return _loadWithSelection(
          () => ref
              .read(performerRepositoryProvider)
              .findPerformers(filter: filter),
        );
      case 'tag':
        return _loadWithSelection(
          () => ref.read(tagRepositoryProvider).findTags(filter: filter),
        );
      case 'scene':
        return _loadWithSelection(
          () => ref.read(sceneRepositoryProvider).findScenes(filter: filter),
        );
      case 'gallery':
        return _loadWithSelection(
          () =>
              ref.read(galleryRepositoryProvider).findGalleries(filter: filter),
        );
      case 'group':
        return _loadWithSelection(
          () => ref.read(groupRepositoryProvider).findGroups(filter: filter),
        );
      default:
        return Future.value([]);
    }
  }

  Future<List<dynamic>> _loadWithSelection(
    Future<List<dynamic>> Function() load,
  ) async {
    await _loadSelectedEntities();
    final loaded = await load();
    for (final item in loaded) {
      final id = entityPickerId(item);
      if (_selectedIds.contains(id)) {
        _selectedEntities[id] = item as T;
      }
    }
    return [
      ..._selectedIds.map((id) => _selectedEntities[id]).whereType<T>(),
      ...loaded.where((item) => !_selectedIds.contains(entityPickerId(item))),
    ];
  }

  Future<void> _loadSelectedEntities() async {
    final missing = [
      for (final id in _selectedIds)
        if (!_selectedEntities.containsKey(id)) id,
    ];
    if (missing.isEmpty) return;
    final entities = switch (widget.providerType) {
      'performer' =>
        await ref
            .read(performerRepositoryProvider)
            .findPerformers(ids: missing),
      'tag' => await ref.read(tagRepositoryProvider).findTags(ids: missing),
      _ => await Future.wait(missing.map(_getById)),
    };
    for (final entity in entities) {
      final id = entityPickerId(entity);
      if (_selectedIds.contains(id)) _selectedEntities[id] = entity as T;
    }
  }

  Future<T?> _getById(String id) async {
    switch (widget.providerType) {
      case 'studio':
        return await ref.read(studioRepositoryProvider).getStudioById(id) as T;
      case 'scene':
        return await ref.read(sceneRepositoryProvider).getSceneById(id) as T;
      case 'gallery':
        return await ref.read(galleryRepositoryProvider).getGalleryById(id)
            as T;
      case 'group':
        return await ref.read(groupRepositoryProvider).getGroupById(id) as T;
      default:
        return null;
    }
  }

  String _getName(dynamic item) {
    if (item is Studio) return item.name;
    if (item is Performer) return item.name;
    if (item is Tag) return item.name;
    if (item is Scene) return item.title;
    if (item is Gallery) return item.displayName;
    if (item is Group) return item.name;
    return '';
  }
}

/// ID of an entity returned by [EntityPicker], or an empty string when the
/// type is not pickable.
String entityPickerId(Object? item) => switch (item) {
  Studio(:final id) ||
  Performer(:final id) ||
  Tag(:final id) ||
  Scene(:final id) ||
  Gallery(:final id) ||
  Group(:final id) => id,
  _ => '',
};
