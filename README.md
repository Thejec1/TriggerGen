# TriggerGen

TriggerGen is a small Windows text-expansion utility written entirely in
x86-64 assembly. It stays in the notification area and replaces saved trigger
commands with static Unicode text when Enter is pressed.

For example, saving `!test` as a trigger with `this is a text test!` as its
replacement makes typing `!test` followed by Enter erase the trigger and insert
the replacement.

## Features

- Native Windows 10/11 x64 executable with no runtime dependencies
- Background operation through a notification-area icon
- Global, case-sensitive trigger detection
- Unicode trigger and replacement text
- Bold, italic, and underlined replacement text
- Tray editor for adding, changing, and deleting entries
- Atomic local persistence under `%APPDATA%\TriggerGen\triggers.dat`
- Longest matching trigger wins when trigger names overlap

The current limits are 32 entries, 64 UTF-16 code units per trigger, and 1,024
UTF-16 code units per replacement.

## Build

The build requires NASM and a MinGW-w64 x86-64 linker:

```sh
make
```

This creates `build/TriggerGen.exe`. On Debian or Ubuntu, the required packages
are:

```sh
sudo apt-get install nasm gcc-mingw-w64-x86-64
```

All application behavior is implemented in `src/triggergen.asm`. The Makefile
only invokes the assembler and PE linker.

## Use

1. Run `TriggerGen.exe`. It starts hidden in the Windows notification area.
2. Right-click its tray icon and choose **Edit triggers**.
3. Choose **New**, enter a trigger and replacement, then choose **Save**.
   In the replacement field, select text and press **Ctrl+B**, **Ctrl+I**, or
   **Ctrl+U** to toggle bold, italic, or underline.
4. In another application, type the trigger and press Enter.
5. Use **Delete** to remove the selected entry, or choose **Exit** from the tray
   menu to stop TriggerGen.

Closing the editor hides it without stopping the background process.

Rich-text applications receive the saved formatting through RTF paste.
Plain-text applications receive the same replacement without formatting.
Expanding a trigger places that replacement on the Windows clipboard.

## Windows input limitation

Windows User Interface Privilege Isolation prevents a normal process from
injecting text into an elevated process. TriggerGen must itself be run elevated
to expand text in an application that is running as administrator.
