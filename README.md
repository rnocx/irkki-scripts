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
| [`nowplaying`](scripts/nowplaying.lua) | /np shares the playing track; /np show previews locally | `media` |
| [`otr`](scripts/otr.lua) | Controls OTR and Signal private conversations; requires an Irkki build with OTR or Signal | `encryption` |
| [`shrug`](scripts/shrug.lua) | Typing the word shrug sends a shrug | none |
| [`slap`](scripts/slap.lua) | /slap nick: the classic trout. Add your own aliases in the table below | none |
| [`sysinfo`](scripts/sysinfo.lua) | /sysinfo shares OS, CPU, GPU, RAM and uptime; /sysinfo show previews locally | `sysinfo` |
| [`urls`](scripts/urls.lua) | Collects every link you see in a read-only window. /urls opens it, /urls clear empties it | none |
| [`weather`](scripts/weather.lua) | /weather [place] fetches a one-line forecast from wttr.in | `net` (wttr.in) |

## Now playing

[`nowplaying.lua`](scripts/nowplaying.lua) adds `/np` to share a track's artist,
title and album in the current channel or query. `/np show` previews locally,
including paused tracks. If nothing is playing, `/np` reports that locally.
It queries only when you run the command and never changes playback.

It requires a client build with `irkki.nowplaying` and the `media` permission.
Install with `/script install nowplaying`, load with `/script load nowplaying`,
then approve the permission.

| Platform | Media source |
|---|---|
| macOS | System Now Playing through MediaRemote, including participating browser players |
| Linux | MPRIS players on your desktop's D-Bus session; no playerctl dependency |
| Windows 10 (1809+) and Windows 11 | System Media Transport Controls through built-in Windows PowerShell |

The player must publish media information to the operating system. macOS uses
a private MediaRemote API through `/usr/bin/osascript`, which Apple may change;
it does not require player-specific AppleScript automation. Windows and Linux
prefer a playing session over a paused one. The query runs on the machine
running Irkki and keeps the original chat destination if you switch buffers.

## Sysinfo

[`sysinfo.lua`](scripts/sysinfo.lua) works on macOS, Linux and Windows in both
the terminal and desktop clients. It requires a client build with the
`irkki.sysinfo` API and the `sysinfo` permission; older builds cannot load it.

```
/script install sysinfo
/script load sysinfo
/sysinfo show
/sysinfo
```

Approve the permission when loading. `/sysinfo` sends one line to the channel
or query where you ran it; `/sysinfo show` displays it only to you. The summary
contains OS and architecture, CPU and logical processor count, detected GPUs,
total RAM and system uptime. Unavailable fields are omitted. Hostnames, usernames and IP
addresses are excluded. Collection happens on the machine running Irkki. Linux uses `lspci` for GPU
names, falling back to PCI identifiers when it is unavailable.

## OTR

[`otr.lua`](scripts/otr.lua) enables and controls OTR through Irkki's built-in
`irkki.otr` API. Build the matching updated client with CGO and `-tags libotr`.
The libotr library must be installed. There is no helper process.
Standard release binaries do not include this optional feature, but the
`irkki-desktop-otr` downloads do. See the
[client build instructions](https://github.com/rnocx/irkki/blob/main/docs/development.md#optional-otr-builds)
and [OTR guide](https://github.com/rnocx/irkki/blob/main/docs/otr.md).

After installing and loading the script, approve its `encryption` permission,
then open a private query:

```
/query alice
/otr start
/otr status
/otr verify <the peer's complete fingerprint>
```

Compare the 40 hex digit fingerprints over another trusted channel before
verifying. Each peer must verify the other. Once verified, ordinary messages,
`/msg`, `/me`, and script sends use OTR automatically. Channels and relay API
connections are not supported.

## Signal protocol

A client built with `-tags libsignal` can use the Signal protocol with a contact:
`/otr start signal`. Both people need that build. Verification then uses a
60-digit safety number from `/otr status`: compare it with your contact, then
`/otr trust` or `/otr verify <number>`. Each contact keeps the engine it began
with. See the [OTR guide](https://github.com/rnocx/irkki/blob/main/docs/otr.md#signal-protocol-optional-build).

`/otr stop` ends the session while keeping plaintext blocked. `/otr off`
explicitly permits plaintext again. Unloading the script, errors, and reconnects
do not remove protection; use `/otr start` again after reconnecting. Keys and
trust stay in the client's private OTR storage, outside Lua. Decrypted content
can still appear in local history, notifications, and logging scripts.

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
