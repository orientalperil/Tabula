# SimpleExpander — ready-to-run Xcode project

A tiny TextExpander clone. Type a trigger like `addr` in any app, press **Tab**, and it expands.

## Run it (that's basically it)

1. Unzip this folder.
2. Double-click **SimpleExpander.xcodeproj** — it opens in Xcode.
3. Press the **▶︎ Run** button (top-left), or hit **⌘R**.

The app launches with a **window** and shows up in your **Dock** like any normal Mac app. The window is the snippet editor.

## One required step the first time: permission

Because the app watches your keyboard, macOS requires Accessibility permission.

1. On first launch a dialog appears — click **Open System Settings**.
2. Go to **Privacy & Security → Accessibility**.
3. Turn the switch **ON** for **SimpleExpander** (when you run from Xcode it may be listed as **Xcode** — turn that on too).
4. **Stop and Run again** (⌘R). Permissions only take effect after a relaunch.

## Use it

- The app window is the editor. Press **+** to add a snippet; select one to edit its trigger and expansion.
- In ANY app, type a trigger (e.g. `addr`) and then press **Tab**. The trigger is deleted and replaced with the expansion.
- Use `{{date}}` inside an expansion to insert today's date.
- Default examples: `addr`, `sig`, `date`. (A trigger is just plain text — whatever you type must match it exactly, then Tab.)

## Where your snippets are stored

Snippets are saved as a plain JSON file on your Mac at:

    ~/Library/Application Support/SimpleExpander/snippets.json

- `~` means your home folder (e.g. `/Users/yourname`).
- The `Library` folder is hidden by default in Finder. To open it: in Finder choose **Go → Go to Folder…** (⇧⌘G) and paste the path above, or hold **Option** while clicking the **Go** menu to reveal **Library**.
- The file is written every time you add, edit, or delete a snippet (see `SnippetStore.swift`). It's just text — you can open it in any editor, back it up, or copy it to another Mac.
- Format is a JSON array of objects: `[{ "id": "...", "trigger": "addr", "expansion": "..." }, ...]`.
- If the file is missing or empty on launch, the app recreates it with the three default snippets.

## How the Tab expansion works (under the hood)

As you type, the app keeps a small buffer of the current "word" — it resets on any space, return, or Tab. When you press **Tab**, it checks whether the buffer exactly equals one of your triggers. If it does, it swallows the Tab (so focus doesn't jump), backspaces over the trigger, and types the expansion. If nothing matches, Tab behaves normally.

## If Xcode complains about signing

- Select the blue **SimpleExpander** project → **Signing & Capabilities** tab.
- Under **Team**, pick your name (or "Add an Account…" and sign in with any free Apple ID). Xcode auto-manages a local signing certificate; no paid developer account needed to run on your own Mac.

## Notes

- The App Sandbox is intentionally **off** (see `SimpleExpander.entitlements`) — a system-wide keyboard tap cannot run sandboxed.
- Minimum macOS: 13.0 (Ventura).

## Troubleshooting

- **Nothing expands:** permission not granted, or you didn't relaunch after granting it. Also make sure you pressed **Tab** (not space) right after the trigger, with no characters in between.
- **"Failed to create event tap" in the console:** same — Accessibility permission missing.
- **Tab moves focus instead of expanding:** the buffer didn't match a trigger exactly. Triggers are case-sensitive and must be typed with no spaces since the last word boundary.
