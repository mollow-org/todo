using System.Text.Json.Nodes;

namespace TodoWidget;

/// <summary>The todos.json that lib/storage_io.dart keeps the todos in.</summary>
static class TodoFile
{
    static readonly string FilePath = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
        "org.mollow.todo",
        "todos.json");

    public static DateTime LastChanged => File.GetLastWriteTimeUtc(FilePath);

    public static IEnumerable<JsonNode> Open() => Read().Where(todo => !(bool)todo["done"]!);

    public static void MarkDone(string id)
    {
        var todos = Read();
        foreach (var todo in todos.Where(todo => (string?)todo["id"] == id)) todo["done"] = true;
        File.WriteAllText(FilePath + ".tmp", new JsonArray([.. todos.Select(t => t.DeepClone())]).ToJsonString());
        File.Move(FilePath + ".tmp", FilePath, overwrite: true);
    }

    static List<JsonNode> Read()
    {
        if (!File.Exists(FilePath)) return [];
        // Share everything, so that the app can replace the file meanwhile.
        using var file = new FileStream(
            FilePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
        return [.. JsonNode.Parse(file)!.AsArray().Select(todo => todo!)];
    }
}
