import 'package:widgetbook/widgetbook.dart';

/// The Widgetbook tree of [componentsByFolder], whose keys are folder paths
/// such as `ui_kit/lib/src/pill`.
///
/// The first segment of a path is a category and the others are folders,
/// in the order the paths come.
List<WidgetbookNode> directoryTree(
  Map<String, List<WidgetbookComponent>> componentsByFolder,
) {
  final root = _Folder();
  for (final MapEntry(key: path, value: components)
      in componentsByFolder.entries) {
    var folder = root;
    for (final name in path.split('/')) {
      folder = folder.folders.putIfAbsent(name, _Folder.new);
    }
    folder.components.addAll(components);
  }

  return [
    for (final MapEntry(key: name, value: category) in root.folders.entries)
      WidgetbookCategory(name: name, children: category.children),
  ];
}

final class _Folder {
  final Map<String, _Folder> folders = {};
  final List<WidgetbookComponent> components = [];

  List<WidgetbookNode> get children => [
    for (final MapEntry(key: name, value: folder) in folders.entries)
      WidgetbookFolder(name: name, children: folder.children),
    ...components,
  ];
}
