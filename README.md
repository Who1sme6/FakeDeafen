# Fake Deafen

Vencord userplugin. The normal Discord **Deafen** button still sends a real Voice State `self_deaf`, so everyone else sees the usual deafened headphones. Locally the plugin keeps incoming voice audio playing.

> Fake Deafen сохраняет Discord Voice State `self_deaf`, но меняет только локальное воспроизведение входящего голоса.

This is **not** a server mute/deafen bypass. Permissions, bans, and moderator **Server Deafen** still apply. Audio is not recorded and is not sent anywhere.

**Not affiliated with Discord or Vencord.** Client mods can break after Discord updates and may be against Discord’s Terms of Service. Use at your own risk.

## Install

You need Vencord [built from source](https://docs.vencord.dev/installing/). The regular installer does not load userplugins.

1. In your Vencord folder create `src/userplugins` if it does not exist.
2. Clone this repository **as** `fakeDeafen` (Vencord expects camelCase folder names):

```bash
cd src/userplugins
git clone https://github.com/USERNAME/FakeDeafen.git fakeDeafen
```

The plugin entry file must be `src/userplugins/fakeDeafen/index.tsx`.

3. From the Vencord root:

```bash
pnpm build
pnpm inject
```

4. Fully restart Discord.
5. Settings → Vencord → Plugins → enable **FakeDeafen**.

The same path works for Equicord: clone into `src/userplugins/fakeDeafen`.

### Update

```bash
cd src/userplugins/fakeDeafen
git pull
cd ../../..
pnpm build
```

Then restart Discord.

## Usage

Use Discord’s own Deafen button.

- Deafen on: others see crossed headphones; you still hear the channel.
- Deafen off: Discord behaves as usual.
- If a moderator applies **Server Deafen**, the plugin does not intervene.

## Settings

| Setting | Default | Meaning |
| --- | --- | --- |
| Enable Fake Deafen | on | Master switch for the local override without disabling the plugin |
| Keep hearing while deafened | on | Leave incoming playback on while `self_deaf` is set |
| Show notification when override is active | off | Toast when the local override turns on |

## If it stops working after a Discord update

Vencord console will show:

```text
[FakeDeafen] Unable to locate Discord audio playback handler.
Fake Deafen audio override disabled.
```

Voice chat then falls back to stock Discord behaviour, without a local override.

## License

[GPL-3.0-or-later](LICENSE). Required because this plugin is a Vencord userplugin.

Copyright (C) 2026 ilyau and contributors.
