# MIHITOWN

**mihi, the chocolate thief, against Meghana, queen of the stick.** A completely over the top 3D anime fight for two players. **Scan the QR code and your phone is the controller.** Farts are involved.

![The best moments of a fight](demo.gif)

**[Watch the full demo with sound (1 minute)](demo.mp4)**: every scene, random event and ultimate.

Made at a Hack Club mini hackathon with Godot 4.8. *Warning: lots of flashing lights.*

## Play it with phones

On Windows, with [uv](https://docs.astral.sh/uv/), [cloudflared](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/) and Godot 4.8:

```
play.bat "C:\path\to\godot.exe"
```

Play it alone or with two on one keyboard in the browser: https://shashwuut.itch.io/choco-ball-z (no phones there).

The title shows a QR code after 10 to 30 seconds, as soon as the link really works. Two people scan it, each gets a fighter, both press JUMP. Nobody has to install anything on the phone. A third phone waits in line and gets the next free seat.

On the laptop: **SWITCH ROLES** (F6) swaps the two fighters, **KICK ALL PHONES** (F7) frees both seats for new players, **END MATCH** (F8) ends a fight early and asks first. F5 starts the game again and keeps the phones and the QR code.

## Play it on one keyboard

You need [Godot 4.8](https://godotengine.org/download) (free, one file, nothing to install).

1. On this page: green **Code** button, **Download ZIP**, then unzip it.
2. Open Godot, click **Import**, and pick `project.godot` from the folder.
3. Press **F5**. The first start takes a few seconds longer.
4. Pick 2 PLAYERS and both press jump, or pick VS DUMMY to fight the training dummy alone. Two dummies show the moves first, in about 12 seconds.

| | mihi | Meghana |
|---|---|---|
| Move | A D | LEFT RIGHT |
| Jump | W | UP |
| Hit | S | DOWN |

SPACE = play again, ESC = menu (asks first in a match), F11 = full screen.

## How to win

First to 2 knock outs. A match takes 1 to 2 minutes.

- **Combo:** hit three times, the third one launches. Hit in the air to dive.
- **Block:** hold away from the other one.
- **Chocolate:** life and energy, but it makes you fat: you hit harder and run slower.
- **Ultimate:** when your bar is full, press hit. Then both mash, the loser of the mash is in trouble.
  - mihi: *Hidden Technique, FINAL FART*
  - Meghana: *Domain Expansion, MEGHACLUB*
- **Clash:** both hit at the same moment, so mash.
- **Random stuff:** chocolate rain, big heads, moon gravity, turbo, giant mihi, giant Meghana, a chocolate meteor.

## Files, from the bottom up

- `build.gd`: turns simple shapes into one mesh. No modelling program, the characters are code.
- `poses.gd`: every animation. A pose is a list of joint angles, a clip is a list of `[second, pose, ease]`. Start here to change or add moves.
- `body.gd`: one character: shapes, joints, faces (`faces/*.png`, swap them freely), hair that swings.
- `fighter.gd`: moving, hitting, getting hit. Numbers for damage and reach are in `KIT`.
- `fx.gd`, `stage.gd`, `camera.gd`, `screen.gd`, `sound.gd`: stars and puffs, arena and light moods, camera, words and bars, sounds.
- `director.gd`: the scripted scenes, written like a storyboard: cut, pose, sound, wait.
- `events.gd`: the random events. `tutorial.gd`: two dummies show the moves. `menu.gd`: the first screen. `host.gd`: the laptop buttons. `dummy.gd`: how the training dummy fights. `main.gd`: match, keys, rules.
- `phones/server.py`: serves the controller page (`phones/pad.html`), opens the tunnel, starts the game. `phones.gd` is the game's side of it.
- Sounds: `sfx/`, swap a WAV and keep its name. Faces: `faces/<who>_<mood>.png`, 512 x 512, see-through around the face, eyes in the middle.

## Tests

- `tests/keys.gd`: plays with real key presses and checks the rules.
- `uv run phones/test.py <godot>`: three fake phones play the real game through the real tunnel.
- `tests/speed.gd`: frames per second and the slowest moments.
- `tests/bots.gd -- 3`: bots play 3 matches, prints length and what happened.
- `tests/look.gd`: contact sheet of animations. `tests/shots.gd`: pictures of one scene. `tests/trailer.gd`: the best bits in a row.

## Why it is like this

- Everything is drawn flat (two tones, ink line, no real lights), so it looks like a cartoon and runs on a laptop without a graphics card. Light moods are only colours, so the whole world can change in a blink.
- Poses change 20 times a second while movement is smooth. That is the anime look, do not "fix" it.
- Calm between hits, crazy only on launches, clashes, ultimates and knock outs. Otherwise nobody sees what happens.
- Damage grows after 15 seconds in a round, so a match stays short.
