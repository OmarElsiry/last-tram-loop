# Last Tram Loop

Two trams leave the same pier at the same time. You only get to drive one of them. The other follows a route you recorded on your last attempt.

[Play in your browser](https://omar-motion.itch.io/last-tram-loop) · [Download the HTML5 ZIP](dist/LastTramLoop.zip) · [Learn how an echo works](docs/echoes.md)

![A night shift in progress, with three trams approaching a signal and a drawbridge](docs/night.png)

## Start with the west line

In the second shift, four riders are waiting and your tram has two seats. Try `1 2 1 0`, then **Run route**. Keep the tram as an echo. The first four bells play again, this time with a second tram under your control. Pick up the other two riders and bring them back to the pier while the first car retraces its route.

Twelve short timetables introduce shared platforms, limited capacity and drawbridges. A signal opens a crossing on the bell **after** an echo arrives. Once an echo reaches the end of its route it stays put. Leaving a tram at the signal can be just as useful as driving it home.

| Action | Keyboard | Pointer or touch |
| --- | --- | --- |
| Visit a stop | 1–8 | Tap a connected number |
| Return to the pier | 0 | Tap the pier |
| Wait one bell | W | Wait or tap the current stop |
| Correct a route | Backspace | Undo, or Edit echo when the route is empty |
| Run, skip playback, accept result | Enter or Space | Run route, Finish, then the main result button |
| Review the timetable | P or Escape | Menu or Pause |
| Open the guide or request a hint | H or I | Help or Hint |
| Restart routes, choose a shift | R or L | Menu, then Reset routes or All shifts |
| Change speed or toggle sound | F or M | Speed during playback, or Sound |
| Open the workshop or type a code | T, then C | Workshop, then Enter code |

Every planned destination or wait costs one bell. The three-mark target counts the total across every tram. Meeting or beating the target earns three marks, going one over earns two, and any other successful route earns one. Try to collect all 36.

Use landscape orientation on a phone. Tab opens HTML controls and a status region announces routes and passenger counts. The game honors reduced-motion preferences for tram movement. Scores, the recent shift and settings stay in local storage when available. The game has no network calls beyond its own bundled files, account requirement, ads or purchases.

## Make a timetable

In **Workshop**, choose any layout and tap a numbered stop to cycle its crowd from zero to three. The game tests the example routes against your new crowds. If they fail, you can still play and prove your own solution.

**Try code `0121`.** Two riders at stop 1, one at stop 2, two seats and four bells. The example route falls short. Can one tram make two trips?

A share code contains the two-digit map number and a digit per stop. It carries only the crowds. The verification route stays in the current session, so a friend can solve the same challenge without seeing your answer. A manually entered code can describe an impossible puzzle. Workshop play leaves campaign marks alone.

## Run and rebuild

Use any static host that serves WebAssembly with the `application/wasm` MIME type. Serve the contents of `dist/` together. Opening the HTML directly from a file manager can block the asset requests.

```sh
python3 -m http.server 8000 --directory dist
```

Visit [localhost](http://localhost:8000/). The prebuilt version works without Python on any compatible web host. Rebuilding the game uses only Python 3.10+ and the files in this repository.

```sh
python3 src/timetable.py
python3 -m unittest discover -s tests
python3 src/build.py
```

The timetable script checks all twelve example solutions and writes MiniScript data. The packer combines the game, fonts, sound effects and rendered images, then writes the standalone site and ZIP. Optional Blender renders use the separate instructions in [the media inventory](packs/README.md).

## Find your way through the code

- [dispatch.ms](src/dispatch.ms) checks track adjacency and signals and produces a fresh snapshot per bell.
- [service.ms](src/service.ms) runs the campaign, grades results and retains earlier routes.
- [workshop.ms](src/workshop.ms) handles editable shifts and non-executable share codes.
- [paint.ms](src/paint.ms), [menus.ms](src/menus.ms) and [loop.ms](src/loop.ms) draw the timetable, handle input and announce changes.
- [timetable.py](src/timetable.py) contains the maps and an independent reference simulation. The [echo lesson](docs/echoes.md) traces an example one bell at a time.

Built with [MiniScript](https://miniscript.org/), [Soda](https://github.com/JoeStrout/soda) and [raylib-miniscript](https://github.com/JoeStrout/raylib-miniscript). The pinned runtime files and licenses are in [vendor](vendor/).

## Credits and reuse

Game by Omar Motion. OpenAI Codex assisted with design, code, writing, testing and review. The tram, city and dock models and sound samples come from Kenney's CC0 packs. Guus Vermeulen and Tony Schaer are also credited on Train Kit. The renders use those models in Blender. The fonts are Nunito and Lilita One.

Omar Motion's code is under [MIT](LICENSE). Original scene composition and arrangement are under [CC BY 4.0](LICENSE-CC-BY-4.0). Credit **Omar Motion, Last Tram Loop**, link to [this project](https://github.com/OmarElsiry/last-tram-loop) and [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and note changes. The underlying models and sounds remain CC0. Fonts and software keep their own licenses. See [third-party notices](THIRD_PARTY_NOTICES.md) and [pack credits](packs/README.md).

## Watch a shift

[Download the 36-second gameplay clip](https://raw.githubusercontent.com/OmarElsiry/last-tram-loop/main/docs/LastTramLoop-gameplay.mp4). It shows the two branches of shift 2, the three trams in shift 8 and the final bridge on shift 12. A browser stepped through the release at 30 frames per second for capture. The edit skips menus and some route setup. The audio uses the game's Kenney samples aligned to their cue times, with the mix level adjusted. The clip uses the same credits and media terms as the game.
