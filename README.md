# irkki-scripts

The official Lua scripts for [Irkki](https://github.com/rnocx/irkki), the IRC client.

Each file in [`scripts/`](scripts/) is a complete script. [`index.json`](index.json) lists them with their version, the permissions they ask for and a SHA-256 of the file, so Irkki can show what a script does before loading it and check that what it downloaded is what was published.

## Using a script

In Irkki, `/script available` lists these, and `/script install name` downloads one into your scripts folder after checking it against the SHA-256 in `index.json`. Installing does not load it. `/script load name` shows what it asks for and waits for your approval. `/script update name` fetches a newer version.

## Scripts

| Script | What it does | Permissions |
|---|---|---|
| [`autoreply`](scripts/autoreply.lua) | Answers !ping with pong, at most once every 10 seconds per buffer | none |
| [`hello`](scripts/hello.lua) | Adds /hello, which greets you in the current buffer | none |
| [`hide-spam`](scripts/hide-spam.lua) | Hides lines containing words from a list, and squeezes runs of spaces | none |
| [`mention-log`](scripts/mention-log.lua) | Appends every line that mentions you to logs/mention-log/mentions.log | `log` |
| [`shrug`](scripts/shrug.lua) | Typing the word shrug sends a shrug | none |
| [`slap`](scripts/slap.lua) | /slap nick: the classic trout. Add your own aliases in the table below | none |
| [`urls`](scripts/urls.lua) | Collects every link you see in a read-only window. /urls opens it, /urls clear empties it | none |
| [`weather`](scripts/weather.lua) | /weather [place] fetches a one-line forecast from wttr.in | `net` (wttr.in) |

## Adding a script

1. Put `name.lua` in `scripts/`. It starts with a header block, and `name` must match the file name:

   ```lua
   --[[irkki
   name = "name"
   version = "1.0"
   description = "One line about what it does"
   permissions = []
   ]]
   ```

2. Ask for the fewest permissions that work. A script that needs `net` lists the hosts it talks to in `hosts`.
3. Run `tools/index.py` to refresh `index.json`, and add a row to the table above.
4. Change `version` whenever the script changes, so the index and the file move together.

`tools/index.py --check` fails when `index.json` is stale or a header is wrong, and runs on every push.

How scripts are written is covered in Irkki's [scripting guide](https://github.com/rnocx/irkki/blob/main/docs/scripting.md) and [writing scripts](https://github.com/rnocx/irkki/blob/main/docs/writing-scripts.md).

## License

MIT, see [LICENSE](LICENSE).
