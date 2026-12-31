import AppIntents
import SwiftUI
import WidgetKit

/// Lists the open todos. Clicking a circle ticks one, clicking elsewhere opens
/// the app. The same code runs on iOS and macOS.
@main
struct TodoWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodoWidget", provider: TodoProvider()) { entry in
      TodoWidgetView(todos: entry.todos)
        .containerBackground(.background, for: .widget)
    }
    .configurationDisplayName("Todo")
    .description("Your open todos.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}

struct MarkDone: AppIntent {
  static let title: LocalizedStringResource = "Mark todo as done"
  static let isDiscoverable = false

  @Parameter(title: "Todo") var id: String

  init() {}
  init(id: String) { self.id = id }

  // WidgetKit reloads the widget when this returns.
  func perform() async throws -> some IntentResult {
    try TodoFile.markDone(id: id)
    return .result()
  }
}

struct TodoEntry: TimelineEntry {
  let date = Date()
  let todos: [Todo]

  static var current: TodoEntry { TodoEntry(todos: TodoFile.load().filter { !$0.done }) }
}

struct TodoProvider: TimelineProvider {
  func placeholder(in context: Context) -> TodoEntry {
    TodoEntry(todos: [
      Todo(id: "1", title: "Buy milk", done: false),
      Todo(id: "2", title: "Walk the dog", done: false),
    ])
  }

  func getSnapshot(in context: Context, completion: @escaping (TodoEntry) -> Void) {
    completion(context.isPreview ? placeholder(in: context) : .current)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<TodoEntry>) -> Void) {
    // The app asks for a new timeline whenever the todos change.
    completion(Timeline(entries: [.current], policy: .never))
  }
}

struct TodoWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let todos: [Todo]

  private var fits: Int { family == .systemLarge ? 9 : 4 }

  // The last row makes way for the "+2 more" note.
  private var shown: ArraySlice<Todo> { todos.prefix(todos.count > fits ? fits - 1 : fits) }

  var body: some View {
    if todos.isEmpty {
      Text("Nothing to do").foregroundStyle(.secondary)
    } else {
      VStack(alignment: .leading, spacing: 8) {
        ForEach(shown) { todo in
          HStack(spacing: 8) {
            Button(intent: MarkDone(id: todo.id)) {
              Image(systemName: "circle")
                .foregroundStyle(.secondary)
                .padding(6)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            // Lets the padding make the circle easier to hit, not the row taller.
            .padding(-6)
            .accessibilityLabel("Mark “\(todo.title)” as done")
            Text(todo.title).lineLimit(1)
          }
        }
        if todos.count > shown.count {
          Text("+\(todos.count - shown.count) more")
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
      }
      .font(.callout)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
  }
}
