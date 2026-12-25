# Password Generator for Tinycast

Generate random passwords and memorable passphrases from Tinycast on macOS.
The app runs offline and uses Swift, AppKit, and SwiftUI. It requires an Apple
silicon Mac running macOS 14 or later. Your Mac must also meet the system
requirements for your version of Tinycast.

## Installation

1. Download the ZIP from [Releases](https://github.com/gonzariosm/tinycast-password-generator/releases/latest)
   or [build the app from source](#build-and-test).
2. Unzip the archive and move **Password Generator.app** to `~/Applications`
   or `/Applications`. Keep both helper apps inside the app bundle.
3. Search Tinycast for any of the names below. If a result is missing, check
   that Tinycast's application search scopes include the folder you chose.
   You can add each result to your favorites or assign it a keyboard shortcut.

| Search in Tinycast | What it does |
| --- | --- |
| Password Generator or Generate Random Password | Opens the random password generator. Choose a length from 5 to 64 characters and whether to include numbers and symbols. |
| Copy Random Password | Generates a password and copies it immediately using separate quick copy settings. |
| Generate Memorable Password | Opens the format editor with the original English word list. |

This standalone app uses Tinycast's [app launcher](https://tinycast.dev/docs/launcher/),
which also indexes the helpers in `Contents/Applications`. You can leave Raycast
extensions and shell commands disabled. TinycastKit is on the
[Tinycast roadmap](https://tinycast.dev/roadmap/). The app installs directly
in your Applications folder, outside the Extensions panel.

The app uses ad hoc signing. Apple has not notarized it, so macOS may block
a downloaded copy. You can also build it locally from source.

To uninstall, move **Password Generator.app** to the Trash.

## Usage

Click the eye icon to show or hide the password. Press **⌘R** to generate a
new one and **Return** to copy it.

Press **⌘,** to configure quick copy, close the window after copying, or choose
whether to remember the length, character options, and custom format. The app
saves these preferences locally. Avoid putting secrets in a custom format
because the app can save its literal text along with the placeholders.

### Memorable passwords

Combine placeholders with separators to create a template such as
`{word:capitalize}-{word}-{word}-{word}-{number:4}{symbol}`.

| Placeholder | Output |
| --- | --- |
| `{word}` | A word in randomly chosen uppercase or lowercase. Words never repeat within a single password. |
| `{word:uppercase}`, `{word:lowercase}`, `{word:capitalize}` | A word in uppercase, lowercase, or with the first letter capitalized. |
| `{number:4}` | Four digits from 2 to 9. |
| `{symbol:2}` | Two symbols from the original extension's symbol set. |
| `{random:8}` | Eight characters drawn from letters, digits, and symbols. |

Omitting the count from `{number}`, `{symbol}`, or `{random}` produces one
character. Templates can contain up to 256 UTF-8 bytes and produce up to
1,024 characters. The editor rejects unknown placeholders, invalid counts,
and templates without a random component.

## Privacy

The app uses Swift's [SystemRandomNumberGenerator](https://developer.apple.com/documentation/swift/systemrandomnumbergenerator).
It never saves generated passwords in preferences or displays them in
notifications. It marks clipboard entries as [confidential](https://nspasteboard.org/)
and limits copying to the current Mac. Other apps with clipboard access may
still read the password. It stays on the clipboard until you replace it.
Tests use a separate clipboard.

## Build and test

On an Apple silicon Mac with the full Xcode installation and Swift 6, run
these commands from the repository root.

```sh
./scripts/build.sh
./scripts/test.sh
```

The build writes the ZIP archive and its SHA-256 checksum to `release/`.
Tests cover generator options, the word list, invalid templates, confidential
clipboard handling, and preferences. They also verify all three app bundles
after extraction.

## Credits and license

This is an independent fork of [Password Generator](https://github.com/raycast/extensions/tree/f84dbbf4808bfbd5c1f2bb814326d2317e539a41/extensions/password-generator)
by Joshua Iz and contributors. The `upstream` branch preserves the history of
the original Raycast extension directory. Each commit message includes the
original commit SHA.

The `main` branch contains the Swift port, the original icon, and all 370,104
words from the original dictionary as plain text. See the
[upstream changelog](UPSTREAM-CHANGELOG.md) and [MIT license](LICENSE).
