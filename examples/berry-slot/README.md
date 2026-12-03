# Keep a spent berry out of a Godot inventory slot

Finish a chapter while the inventory is open and a berry appears in the slot. Use it, save, then load the checkpoint in a fresh run. The frame stays on screen, the berry is gone, and playing the chapter again leaves the slot empty.

![Four captures of the Godot slot. It reads ×0 before harvest, ×1 after collecting the berry, ×0 after use and ×0 on a revisit.](verification/berry-receipt.png)

## Try it in Godot 4.5.1

1. Download **Moss-and-Linen-Inventory-Sample.zip** from [the free downloads on itch.io](https://pulsar-assets.itch.io/moss-and-linen?utm_source=github&utm_medium=tutorial&utm_campaign=spent_berry&utm_content=free_slot#demo). Extract it and find the folder containing `project.godot` and `assets/`.
2. Extract the [berry receipt example ZIP](https://raw.githubusercontent.com/pulsar-ai-uk/godot-chapter-receipts/main/examples/berry-slot/berry-receipt.zip) into that folder. You should see `assets/`, `addons/` and `receipt-slot/` beside `project.godot`. The ZIP includes the receipt component.
3. Import `project.godot` in Godot. Open **receipt-slot/BerryReceipt.tscn** in the FileSystem dock and press **F6**. F5 opens the inventory sample’s original scene.
4. Choose **Finish chapter**. The counter changes from ×0 to ×1 and the berry appears. Choose **Use berry**, then **Save**. Stop the scene and press **F6** again.
5. Choose **Load**, then **Revisit chapter**. The slot still reads ×0 and the gate has a receipt. **Reset demo** clears the example’s checkpoint so you can try again.

## Why the berry stays spent

The receipt answers “Has this chapter already awarded its berry?” The inventory count answers “Does the player still have it?” Consuming the berry changes the count to zero. It leaves the receipt in place.

The host saves the count and receipt together. On load it restores both and redraws the slot from the count. On a revisit the receipt already exists, so no grant signal fires. The slot keeps its frame even when the item is gone. Use a distinct reward ID for each chapter that should grant another berry.

The three art textures come from the free sample. For a full menu using the same artwork, the [$2.99 Moss & Linen kit](https://pulsar-assets.itch.io/moss-and-linen?utm_source=github&utm_medium=tutorial&utm_campaign=spent_berry&utm_content=botanical_ui) includes eight slot designs, six botanical item illustrations and editable SVGs.

The example code is MIT licensed. The art uses the licence in the Moss sample. Pulsar Assets used AI assistance for the original art, code and guide.
