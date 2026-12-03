# Turn a room signal into one quest reward

A stage can finish without naming a reward. A radio can send a station, an item and a line of dialogue. The receipt book needs two stable IDs: one for the chapter and one for the inventory item. These Godot 4.5 examples connect the signals from three optional scene kits. The free Chapter Receipts example in `example/demo.tscn` works on its own.

Put a Node named `ReceiptBook` under a host that stays alive between rooms and attach `receipt_book.gd` to it. Instance the chosen chapter under that same host using the node name shown below. Put the corresponding snippet on the host. If you use several chapters, combine their connection lines in one `_ready()`. Connect `$ReceiptBook.item_granted` to your inventory as shown in the [integration notes](README.md#use-a-receipt-book).

## Paper Leviathan · when the stage finishes

Instance `paper_stage/PaperStage.tscn` as `PaperStage` and keep the starting act set to `sea`. The stage emits `finished()` with no arguments. Supply IDs for this act and its reward. If you change acts on one stage instance, pick the chapter ID for the act that just finished.

```gdscript
extends Node

func _ready() -> void:
    $PaperStage.finished.connect($ReceiptBook.record.bind(&"paper/sea", &"route_key"))
```

Let the act finish, then play it again. The second finish leaves the route key in the inventory once. [Play the free theatre scene](https://pulsar-assets.itch.io/paper-leviathan?utm_source=chapter_receipts&utm_medium=integration_guide&utm_campaign=scene_signals).

## Vesper Glass · when the moth is restored

Instance `vesper_glass/window.tscn` as `VesperWindow`. Its `restored(plate_id)` signal identifies the plate. This example awards the same route key for restoring the moth, so either route can unlock the same door.

```gdscript
extends Node

func _ready() -> void:
    $VesperWindow.restored.connect(_on_plate_restored)

func _on_plate_restored(plate_id: String) -> void:
    if plate_id == "moth":
        $ReceiptBook.record(&"glass/moth", &"route_key")
```

Finish the sea act and restore the moth in the same save. The book now holds both chapter receipts and grants just one route key. [Play the free moth puzzle](https://pulsar-assets.itch.io/vesper-glass?utm_source=chapter_receipts&utm_medium=integration_guide&utm_campaign=scene_signals).

## Dead Air Postcards · when a station locks

Instance `dead_air/receiver.tscn` as `DeadAirReceiver`. Its `transmission_received(station_id, reward_id, message)` signal already includes the inventory item from the station schedule. Prefix the station ID to keep it distinct from chapter IDs used by other rooms.

```gdscript
extends Node

func _ready() -> void:
    $DeadAirReceiver.transmission_received.connect(_on_transmission)

func _on_transmission(station_id: String, reward_id: String, _message: String) -> void:
    $ReceiptBook.record(StringName("radio/" + station_id), StringName(reward_id))
```

Tune to 6.570 MHz and hold the signal. Lower Mere adds `radio/lower-mere` to the book and emits `item_granted` for `railway_ticket`. Save the book snapshot alongside your inventory. On a later visit, restore both before accepting input. Receiving that station again keeps the ticket count at one. [Play the free radio scene](https://pulsar-assets.itch.io/dead-air-postcards?utm_source=chapter_receipts&utm_medium=integration_guide&utm_campaign=scene_signals).

The browser scenes are free to play. To instance their art and Godot components in your own game, use the corresponding kit and its licence. Chapter Receipts itself is MIT licensed.
