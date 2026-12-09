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
| [`otr`](scripts/otr.lua) | Controls OTR and Signal private conversations; requires an Irkki build with OTR or Signal | `encryption` |
| [`shrug`](scripts/shrug.lua) | Typing the word shrug sends a shrug | none |
| [`slap`](scripts/slap.lua) | /slap nick: the classic trout. Add your own aliases in the table below | none |
| [`urls`](scripts/urls.lua) | Collects every link you see in a read-only window. /urls opens it, /urls clear empties it | none |
| [`weather`](scripts/weather.lua) | /weather [place] fetches a one-line forecast from wttr.in | `net` (wttr.in) |

## OTRv4 and OTRv3

[`otr.lua`](scripts/otr.lua) enables and controls OTR through Irkki's built-in
`irkki.otr` API. Build the matching updated client with CGO and `-tags libotrng`
to prefer v4 and allow v3, or `-tags libotr` for v3 alone. The native libraries
must be installed; there is no helper process. OTRv4 support is experimental
while its specification remains a draft.
Standard release binaries do not include this optional feature. See the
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

Compare fingerprints over another trusted channel before verifying: 112 hex
digits for v4, 40 for v3. Each peer must verify the other. `/otr status` shows
the negotiated version. Trust is separate for each version. Once
verified, ordinary messages, `/msg`, `/me`, and script sends use OTR automatically. Channels and relay API connections are not
supported. An active v4 session rejects v3 traffic until explicitly restarted.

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
