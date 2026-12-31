using System.Collections.Concurrent;
using System.Text.Json.Nodes;
using Microsoft.Windows.Widgets;
using Microsoft.Windows.Widgets.Providers;

namespace TodoWidget;

/// <summary>
/// Lists the open todos on the Windows 11 Widgets board. Clicking a circle ticks one.
/// </summary>
sealed partial class TodoWidgetProvider : IWidgetProvider
{
    /// <summary>Also in Package.appxmanifest.</summary>
    public static readonly Guid ClassId = new("AAF93B02-4015-4BB7-9211-17635D07DC16");

    /// <summary>Set when the last widget is removed from the board.</summary>
    public ManualResetEvent Unused { get; } = new(false);

    // An Adaptive Card. See https://adaptivecards.io/explorer.
    const string Template = """
        {
          "type": "AdaptiveCard",
          "version": "1.5",
          "body": [
            {
              "type": "TextBlock",
              "$when": "${count(todos) == 0}",
              "text": "Nothing to do",
              "isSubtle": true
            },
            {
              "type": "ColumnSet",
              "$data": "${todos}",
              "spacing": "small",
              "columns": [
                {
                  "type": "Column",
                  "width": "auto",
                  "selectAction": {
                    "type": "Action.Execute",
                    "verb": "done",
                    "title": "Mark as done",
                    "data": { "id": "${id}" }
                  },
                  "items": [{ "type": "TextBlock", "text": "◯" }]
                },
                {
                  "type": "Column",
                  "width": "stretch",
                  "items": [{ "type": "TextBlock", "text": "${title}" }]
                }
              ]
            },
            {
              "type": "TextBlock",
              "$when": "${more > 0}",
              "text": "+${more} more",
              "spacing": "small",
              "isSubtle": true
            }
          ]
        }
        """;

    readonly ConcurrentDictionary<string, WidgetSize> _onScreen = new();
    readonly Timer _timer;
    DateTime _lastChanged;

    public TodoWidgetProvider() => _timer = new Timer(_ => RefreshIfChanged());

    public void CreateWidget(WidgetContext widget) => Show(widget.Id, widget.Size);

    public void Activate(WidgetContext widget)
    {
        _onScreen[widget.Id] = widget.Size;
        Show(widget.Id, widget.Size);
        // The board is open, so keep up with changes made in the app.
        _timer.Change(TimeSpan.FromSeconds(1), TimeSpan.FromSeconds(1));
    }

    public void Deactivate(string widgetId)
    {
        _onScreen.TryRemove(widgetId, out _);
        if (_onScreen.IsEmpty) _timer.Change(Timeout.Infinite, Timeout.Infinite);
    }

    public void OnWidgetContextChanged(WidgetContextChangedArgs args)
    {
        var widget = args.WidgetContext;
        if (_onScreen.ContainsKey(widget.Id)) _onScreen[widget.Id] = widget.Size;
        Show(widget.Id, widget.Size);
    }

    public void OnActionInvoked(WidgetActionInvokedArgs args)
    {
        if (args.Verb == "done") TodoFile.MarkDone((string)JsonNode.Parse(args.Data)!["id"]!);
        Show(args.WidgetContext.Id, args.WidgetContext.Size);
    }

    public void DeleteWidget(string widgetId, string customState)
    {
        Deactivate(widgetId);
        if (WidgetManager.GetDefault().GetWidgetIds() is null or []) Unused.Set();
    }

    void RefreshIfChanged()
    {
        if (TodoFile.LastChanged == _lastChanged) return;
        foreach (var (id, size) in _onScreen) Show(id, size);
    }

    void Show(string widgetId, WidgetSize size)
    {
        _lastChanged = TodoFile.LastChanged;
        WidgetManager.GetDefault().UpdateWidget(
            new WidgetUpdateRequestOptions(widgetId) { Template = Template, Data = Data(size) });
    }

    static string Data(WidgetSize size)
    {
        var fits = size switch { WidgetSize.Small => 3, WidgetSize.Medium => 8, _ => 13 };
        var todos = TodoFile.Open().ToList();
        // The last row makes way for the "+2 more" note.
        var shown = todos.Take(todos.Count > fits ? fits - 1 : fits).ToList();
        return new JsonObject
        {
            ["todos"] = new JsonArray([.. shown.Select(todo => todo.DeepClone())]),
            ["more"] = todos.Count - shown.Count,
        }.ToJsonString();
    }
}
