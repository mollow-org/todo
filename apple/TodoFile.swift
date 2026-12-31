import Foundation

struct Todo: Codable, Identifiable {
  let id: String
  let title: String
  var done: Bool
}

/// The todos.json that lib/storage_io.dart keeps the todos in, in a folder that
/// the app and the widget share. Compiled into both, on iOS and macOS.
enum TodoFile {
  /// Also listed in the .entitlements files.
  static let appGroup = "group.org.mollow.todo"

  static var directory: URL {
    let files = FileManager.default
    // Without a provisioning profile for the app group there is no shared
    // folder. The app still works then, but the widget stays empty.
    return files.containerURL(forSecurityApplicationGroupIdentifier: appGroup)
      ?? files.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
  }

  private static var url: URL { directory.appendingPathComponent("todos.json") }

  static func load() -> [Todo] {
    guard let data = try? Data(contentsOf: url) else { return [] }
    return (try? JSONDecoder().decode([Todo].self, from: data)) ?? []
  }

  static func markDone(id: String) throws {
    var todos = load()
    guard let index = todos.firstIndex(where: { $0.id == id }) else { return }
    todos[index].done = true
    try JSONEncoder().encode(todos).write(to: url, options: .atomic)
  }
}
