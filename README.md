# Chapter Receipts for Godot 4

A player can revisit a chapter and trigger its completion signal again. This small GDScript component records each chapter once and grants each **named item** once across chapters. Two different chapters can both finish and still yield a single route key.

Try it in a painted harbour in [Give the player one ferry ticket](examples/pier-four/README.md). Watch the boat make two crossings and the ledger issue one ticket. The scene and the code are free.

Clone the repository or extract the [standalone demo ZIP](https://github.com/pulsar-ai-uk/godot-chapter-receipts/releases/download/v1.1.0/chapter-receipts-demo-1.1.zip). Import the folder containing `project.godot` into Godot 4.5 and press **F5**. To use the [add-on ZIP](https://github.com/pulsar-ai-uk/godot-chapter-receipts/releases/download/v1.1.0/chapter-receipts-addon-1.1.zip), copy `addons/chapter_receipts/` into your game and run `example/demo.tscn` with **F6**. The node works without an autoload or editor plug-in.

## Try the spent key

1. Choose **Complete archive**. The archive ticket is punched and a route key appears in your inventory.
2. Choose **Unlock gate**, then **Save checkpoint**. Stop the running game and start it again.
3. Choose **Load checkpoint**. The gate opens with an empty inventory. Complete the dispatch desk, then revisit the archive. Both desks now have receipts. Neither can issue another copy of the spent key.

The example writes `user://chapter_receipts_example_v1.json` only when you choose **Save checkpoint**. A fresh run starts empty until you explicitly load it. Saving again replaces that example file. An unreadable or inconsistent checkpoint leaves the running game intact.

![The restored departure gate is open. Both desks have receipts, the route key is spent, and loading granted no extra item.](demo-screenshot.png)

## Use a receipt book

Attach `receipt_book.gd` to a Node that outlives your individual chapters. Connect your chapter to the book and listen to the signals you need.

```gdscript
@onready var receipts = $ReceiptBook
var inventory: Array[StringName] = []

func _ready() -> void:
    $Archive.completed.connect(receipts.record)
    receipts.item_granted.connect(_grant_item)

func _grant_item(item_id: StringName) -> void:
    inventory.append(item_id)  # One entry even when two chapters offer the same key.
```

The example chapter’s `completed` signal carries two arguments, a stable chapter ID and a stable item ID. If your chapter emits a dictionary, adapt its payload before calling `record`. A successful first receipt returns true. Replaying a recorded chapter returns false, even if it now supplies a different reward. The book records its state before signalling, so a listener that retries the same event cannot grant it twice.

`item_granted(item_id)` fires once per named item. `chapter_recorded(chapter_id, item_id)` fires once per chapter. Connect inventory increments to `item_granted`. The book models unique keys and unlocks. Use a separate item ID for rewards that should each count independently.

For a chapter that sends a different number of arguments, [connect a theatre, glass puzzle or radio signal](addons/chapter_receipts/SCENE-SIGNALS.md). Each example uses the emitted values from its scene.

Save `snapshot()` with your host’s game state and pass the decoded dictionary back to `restore`. Loading a valid save restores the book silently. Invalid data preserves the current state. Save the receipt book and any real inventory together. The example host saves the book, inventory and gate together. The reusable node leaves the save file format and persistence to your game.

MIT licensed. Pulsar Assets used OpenAI Codex to write and test the code and documentation. The standalone demo uses Godot’s standard controls. Both release ZIPs work with Godot alone. The optional ferry tutorial uses the separately downloadable harbour scene.

## Play the scenes

These three free browser demos show the kinds of chapter events you can connect to the receipt book. The commercial game art and kits are available separately.

- **The Paper Leviathan.** Crank the paper theatre until the whale surfaces. [Play the demo](https://pulsar-assets.itch.io/paper-leviathan?utm_source=github&utm_medium=readme&utm_campaign=chapter_receipts)
- **Vesper Glass.** Restore a stained-glass moth by turning its three rings. [Play the demo](https://pulsar-assets.itch.io/vesper-glass?utm_source=github&utm_medium=readme&utm_campaign=chapter_receipts)
- **Dead Air Postcards.** Tune to 6.570 MHz to receive a photograph from a flooded station. [Play the demo](https://pulsar-assets.itch.io/dead-air-postcards?utm_source=github&utm_medium=readme&utm_campaign=chapter_receipts)
