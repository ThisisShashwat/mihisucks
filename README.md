# Choco Ball Z

**mihi, the chocolate thief, against Meghana, queen of the stick.** A completely over the top 3D anime fight for two players on one keyboard. Farts are involved.

![The best moments of a fight](demo.gif)

**[Watch the full demo with sound (1 minute)](demo.mp4)**: every scene, random event and ultimate.

Made at a Hack Club mini hackathon with Godot 4.8. *Warning: lots of flashing lights.*

## Play it

You need two people, one keyboard, and [Godot 4.8](https://godotengine.org/download) (free, one file, nothing to install).

1. On this page: green **Code** button, **Download ZIP**, then unzip it.
2. Open Godot, click **Import**, and pick `project.godot` from the folder.
3. Press **F5**. The first start takes a few seconds longer.
4. Both players press jump. A tutorial of about 15 seconds shows the rest.

| | mihi | Meghana |
|---|---|---|
| Move | A D | LEFT RIGHT |
| Jump | W | UP |
| Hit | S | DOWN |

SPACE = play again, ESC = new players, F11 = full screen.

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
- `events.gd`: the random events. `tutorial.gd`: the four lessons. `main.gd`: match, keys, rules.
- Sounds: `sfx/`, swap a WAV and keep its name. Faces: `faces/<who>_<mood>.png`, 512 x 512, see-through around the face, eyes in the middle.

## Tests

- `tests/keys.gd`: plays with real key presses and checks the rules.
- `tests/speed.gd`: frames per second and the slowest moments.
- `tests/bots.gd -- 3`: bots play 3 matches, prints length and what happened.
- `tests/look.gd`: contact sheet of animations. `tests/shots.gd`: pictures of one scene. `tests/trailer.gd`: the best bits in a row.

## Why it is like this

- Everything is drawn flat (two tones, ink line, no real lights), so it looks like a cartoon and runs on a laptop without a graphics card. Light moods are only colours, so the whole world can change in a blink.
- Poses change 20 times a second while movement is smooth. That is the anime look, do not "fix" it.
- Calm between hits, crazy only on launches, clashes, ultimates and knock outs. Otherwise nobody sees what happens.
- Damage grows after 15 seconds in a round, so a match stays short.
