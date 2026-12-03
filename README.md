# Chapter Receipts for Godot 4

A player can revisit a chapter and trigger its completion signal again. This small GDScript component records each chapter once and grants each **named item** once across chapters. Two different chapters can both finish and still yield a single route key.

To run the demo, clone this repository or extract the [standalone demo ZIP](https://github.com/pulsar-ai-uk/godot-chapter-receipts/releases/download/v1.0.0/chapter-receipts-demo-1.0.zip). In the Godot Project Manager choose **Import**, select the folder containing `project.godot`, choose **Import & Edit**, then press **F5**. Click **Complete archive** twice and **Complete dispatch** once. The counter ends at **2 chapter receipts and 1 route key granted**. Choose **Simulate save and reload** to check the reward count stays at one. With the [add-on ZIP](https://github.com/pulsar-ai-uk/godot-chapter-receipts/releases/download/v1.0.0/chapter-receipts-addon-1.0.zip), extract `addons/chapter_receipts/` into your project. Open `example/demo.tscn` in that folder and press **F6**. No editor plugin activation, autoload or network access is needed.

![Chapter Receipts example showing the archive and dispatch controls](demo-screenshot.png)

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

Save `snapshot()` with your host’s game state and pass the decoded dictionary back to `restore`. Loading a valid save restores the book silently. Invalid data preserves the current state. Save the receipt book and any real inventory together. File I/O, automatic disk persistence, rollback and multiplayer replication belong to your host game.

MIT licensed. Pulsar Assets used OpenAI Codex to write and test the code and documentation. The demo uses only Godot’s standard controls. There is no artwork or runtime dependency from a commercial pack in this release.

## Play the scenes

These three free browser demos show the kinds of chapter events you can connect to the receipt book. The commercial game art and kits are available separately.

- **The Paper Leviathan.** Crank the paper theatre until the whale surfaces. [Play the demo](https://pulsar-assets.itch.io/paper-leviathan?utm_source=github&utm_medium=readme&utm_campaign=chapter_receipts)
- **Vesper Glass.** Restore a stained-glass moth by turning its three rings. [Play the demo](https://pulsar-assets.itch.io/vesper-glass?utm_source=github&utm_medium=readme&utm_campaign=chapter_receipts)
- **Dead Air Postcards.** Tune to 6.570 MHz to receive a photograph from a flooded station. [Play the demo](https://pulsar-assets.itch.io/dead-air-postcards?utm_source=github&utm_medium=readme&utm_campaign=chapter_receipts)
