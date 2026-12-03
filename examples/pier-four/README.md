# Give the player one ferry ticket

A red-sailed cutter emerges from behind a tide gauge in an eight-second Godot scene. The first crossing earns a ferry ticket. Play the shot again and the player has watched two crossings, but still owns one ticket.

![The cutter crosses the harbour twice. The crossing counter reaches two while the ferry ticket count stays at one.](two-crossings.webp)

Both eight-second crossings are shown at double speed.

## Run it in Godot 4.5.1

1. On [The Paper Leviathan’s free downloads](https://pulsar-assets.itch.io/paper-leviathan?utm_source=github&utm_medium=tutorial&utm_campaign=pier_four_receipt&utm_content=free_project#demo), choose **Last-Light-at-Pier-Four-Godot-1.0.zip**. Extract it and open the folder containing `project.godot` and `harbour.tscn`.
2. Download the [ferry receipt example ZIP](https://raw.githubusercontent.com/pulsar-ai-uk/godot-chapter-receipts/main/examples/pier-four/pier-four-receipt.zip). Extract its contents into that same folder. Both `HarbourReceipt.tscn` and `harbour.tscn` should now sit beside `project.godot`. The ZIP includes the small receipt script it needs.
3. Import that `project.godot` in Godot. Open **HarbourReceipt.tscn** and press **F6**. Choose **Start crossing** and let the shot finish. Choose **Replay crossing**. The reading goes from **1 crossing · 1 ticket** to **2 crossings · 1 ticket**.

## Why replaying works

The harbour emits `shot_finished()` at the end of every complete crossing. The host counts each signal and passes the same chapter and reward IDs to `ReceiptBook.record()`. The ticket count changes only when the book emits `item_granted`. The [host scene](HarbourReceipt.tscn) connects both signals. A second finish advances the crossing count. The receipt book recognises the chapter and keeps the original ticket.

The receipt lasts for this play session. For a game that needs the ticket to survive a restart, the [checkpoint example](../../README.md) saves the book alongside the actual inventory.

## Change the shot

In the free harbour project, open `harbour.tscn`, select **Harbour** and set **Duration** to **2.5 s** in the Inspector. Save the harbour scene, then run **HarbourReceipt.tscn** again. The ticket now arrives at 2.5 seconds. Replay it twice and the ledger reads **3 crossings · 1 ticket**.

For a theatre with several timed cues, the [$12 Paper Leviathan kit](https://pulsar-assets.itch.io/paper-leviathan?utm_source=github&utm_medium=tutorial&utm_campaign=pier_four_receipt&utm_content=cue_editor) includes three paper plays, an offline cue editor and a reusable Godot stage. Its page shows the same boat at the same playhead before and after editing a cue.

The host scene is MIT licensed. The harbour download carries its own commercial-use art licence. Pulsar Assets used generative AI to help create the original artwork and code.
