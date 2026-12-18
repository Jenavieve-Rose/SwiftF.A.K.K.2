<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
<p align="center">
  <img src="Docs/readme/hero-banner.jpg" alt="Heavy Metal: F.A.K.K.2 key art" width="100%">
</p>

<h1 align="center">SwiftF.A.K.K.²</h1>

<p align="center">
  <b>A native Swift port of Ritual Entertainment's <i>Heavy Metal: F.A.K.K.2</i> (2000) for Apple Silicon Macs</b><br>
  Ritual's game rewritten in Swift 6.4 on SwiftQuake3's engine, with Metal 4, PHASE spatial audio and nothing but Apple's frameworks.
</p>

<p align="center">
  <img alt="phase" src="https://img.shields.io/badge/roadmap-Phase%200%20of%2018-e67e22">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6.4%20strict-F05138">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-27%2C%20Apple%20Silicon-black">
  <img alt="renderer" src="https://img.shields.io/badge/renderer-Metal%204-2980b9">
  <img alt="audio" src="https://img.shields.io/badge/audio-PHASE-8e44ad">
  <img alt="licence" src="https://img.shields.io/badge/licence-GPL--2.0--or--later-27ae60">
</p>

<p align="center">
  <img src="Docs/readme/port-main-menu.png" alt="The F.A.K.K.2 main menu" width="49%">
  <img src="Docs/readme/port-cliff1.jpg" alt="Julie on cliff1" width="49%">
</p>
<p align="center"><sub>Left: the main menu, drawn from the retail <code>.urc</code> layout. Right: the first frame of <code>cliff1</code>. These are the pictures SwiftF.A.K.K.² is built to reproduce.</sub></p>

> **You need your own copy of the game.** No game data is included in this repository, and none may be committed. The port reads the `fakk` folder from a retail install, from the Windows or the Mac release.

> **Nothing plays yet.** SwiftF.A.K.K.² is at Phase 0 of 18: the repository, the package, the scripts and the reference build are in place. The plan, phase by phase, is the design document, [Docs/DesignDoc.html](Docs/DesignDoc.html).

---

## Contents

1. [At a glance](#at-a-glance)
2. [Build](#build)
3. [Play](#play)
4. [The game](#the-game)
5. [Ritual Entertainment](#ritual-entertainment)
6. [How Ritual made F.A.K.K.2](#how-ritual-made-fakk2)
7. [Why port it, and how](#why-port-it-and-how)
8. [Architecture](#architecture)
9. [Where the code comes from](#where-the-code-comes-from)
10. [Roadmap and progress](#roadmap-and-progress)
11. [The renderer](#the-renderer)
12. [Sound](#sound)
13. [Asset formats](#asset-formats)
14. [Testing](#testing)
15. [Changes to Ritual's code](#changes-to-rituals-code)
16. [Test](#test)
17. [Tools](#tools)
18. [Repository layout](#repository-layout)
19. [Gallery](#gallery)
20. [Credits and licence](#credits-and-licence)

---

## At a glance

| | |
| --- | --- |
| **Version** | None yet: 1.0 is the end of Phase 18 |
| **Status** | Phase 0, project foundation: an empty package holding every module of the plan, the game and editor apps, `fakktool`, the gate scripts, the test support library and the reference build. Nothing plays yet |
| **Platform** | macOS 27 on Apple Silicon only (arm64), built with Xcode 27 and Swift 6.4 |
| **Renderer** | Metal 4 |
| **Audio** | Apple PHASE, with wall occlusion and reverb; MP3 decoded with AudioToolbox |
| **Game code** | Ritual's `fgame` and `cgame` (SDK version 1.02), ported to Swift by hand; a translator generates the regular parts (classes, events, response tables, archive skeletons) |
| **Engine** | Forked from [SwiftQuake3](https://github.com/Jenavieve-Rose/SwiftQuake3) at `4fb5502` |
| **Language rules** | Swift 6 language mode, strict concurrency and memory safety, warnings as errors, no force unwraps, actors for every subsystem |
| **Dependencies** | Apple's frameworks only; nothing is downloaded |
| **Tests** | Swift Testing; 17 tests in 4 suites at Phase 0. Each phase tests only what it completed |

---

## Build

You need a Mac with Apple silicon, macOS 27, Xcode 27 with Swift 6.4, and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The reference build also needs CMake and Ninja.

The gate script lints, checks every import against the Apple-only allow-list, checks the Xcode project is current, builds Debug and Release from nothing with no warnings, and runs the current phase's tests:

```bash
Scripts/verify.sh
```

The Xcode project is generated from `project.yml`; it holds the `SwiftFAKK2` game app, the `FAKKEditor` app and `fakktool`:

```bash
xcodegen generate
```

```bash
open SwiftFAKK2.xcodeproj
```

The engine is a Swift package and builds on its own:

```bash
swift build --package-path Engine
```

---

## Play

Nothing plays yet: the first level runs end to end at Phase 10, and the game is playable at Phase 17.

The game plays from the Windows or the Mac release, installed or straight from the disc's `fakk` folder:

| Release | What the `fakk` folder must hold |
| --- | --- |
| Windows | `pak0.pk3`, and `pak1.pk3` (the menus) in `fakk` or in a language folder: `enu`, `deu`, `fra`, `ita`, `esp` or `rus` |
| Mac | `pak0.pk3`, holding the menus (`ui/main.urc`) itself |

Until the app has its launcher, the tests find the game through `SWIFTFAKK2_DATA`, the path of a `fakk` folder, or a `Heavy Metal - FAKK 2/fakk` folder beside this one. The port never writes into the player's data.

```bash
SWIFTFAKK2_DATA="../Heavy Metal - FAKK 2/fakk" Scripts/verify.sh
```

---

## The game

<img src="Docs/readme/keyart-julie.jpg" alt="Julie, F.A.K.K.2 key art" align="right" width="340">

*Heavy Metal: F.A.K.K.2* is a third-person action game set in the *Heavy Metal* universe. It was made by Ritual Entertainment in Dallas, published by Gathering of Developers, and went gold on 31 July 2000 for Windows 95, 98 and NT. Loki Software later brought it to Linux.

The game is a sequel to the animated film *Heavy Metal 2000*. Julie, the film's heroine, lives on the planet F.A.K.K.², whose name stands for *Federation-Assigned Ketogenic Killzone*, level 2. When the alien warlord Gith raids the town of Eden, he harvests its people, whose bodies carry the water of life, to resurrect Lord Tyler, the film's villain. Julie takes up sword, shield and guns to stop him.

The game was built on an early snapshot of id Software's Quake III Arena engine, which Ritual extended with skeletal animation, a scripting language, a particle system, an in-game cinematic camera and sound tools. Critics praised it as one of the best-looking games of 2000.

<br clear="right">

<table>
  <tr>
    <td><img src="Docs/readme/shot-1.jpg" alt="Julie in a cavern with crystals"></td>
    <td><img src="Docs/readme/shot-2.jpg" alt="A creature in the swamp"></td>
    <td><img src="Docs/readme/shot-3.jpg" alt="A Gith soldier with a rifle"></td>
  </tr>
  <tr>
    <td><img src="Docs/readme/shot-4.jpg" alt="Julie in combat in Eden"></td>
    <td><img src="Docs/readme/shot-5.jpg" alt="A beast breathing green fire"></td>
    <td><img src="Docs/readme/shot-6.jpg" alt="Julie facing a giant pod"></td>
  </tr>
</table>
<p align="center"><sub>Ritual's press screenshots of the retail game.</sub></p>

### From film to game

<table>
  <tr>
    <td width="25%"><img src="Docs/readme/movie-ha0071.jpg" alt="Heavy Metal 2000 still"></td>
    <td width="25%"><img src="Docs/readme/movie-hg0292.jpg" alt="Heavy Metal 2000 still"></td>
    <td width="25%"><img src="Docs/readme/movie-hr0060.jpg" alt="Heavy Metal 2000 still"></td>
    <td width="25%"><img src="Docs/readme/movie-hx009.jpg" alt="Heavy Metal 2000 still"></td>
  </tr>
</table>
<p align="center"><sub>Stills from <i>Heavy Metal 2000</i>, the animated film the game continues.</sub></p>

Kevin Eastman, owner of *Heavy Metal* magazine and co-creator of the *Teenage Mutant Ninja Turtles*, approached Ritual in the summer of 1997 through his agent. The film was then called *Heavy Metal: F.A.K.K. 2*. It was renamed *Heavy Metal 2000* before release, but the game kept the old name: it already had two magazine covers. Ritual proposed a sequel rather than a film adaptation, and Eastman gave the team control of the story, including the return of Lord Tyler. The team received a crate holding every issue of the magazine for reference.

<table>
  <tr>
    <td width="33%"><img src="Docs/readme/royo-julie.jpg" alt="Luis Royo painting of Julie"></td>
    <td width="33%"><img src="Docs/readme/heavy-metal-cd-cover.jpg" alt="Heavy Metal bonus CD special cover"></td>
    <td width="33%"><img src="Docs/readme/pm-comic.png" alt="An excerpt from the F.A.K.K.2 comic"></td>
  </tr>
  <tr>
    <td><sub>Julie, painted by Luis Royo.</sub></td>
    <td><sub><i>Heavy Metal</i>'s Summer 2000 bonus CD special.</sub></td>
    <td><sub>From the F.A.K.K.2 comic by Joel Thompson, printed in <i>Heavy Metal</i> magazine.</sub></td>
  </tr>
</table>

### The cast

<table>
  <tr>
    <td><img src="Docs/readme/sketch-1.jpg" alt="Concept sketch" width="150"></td>
    <td><img src="Docs/readme/sketch-2.jpg" alt="Concept sketch" width="150"></td>
    <td><img src="Docs/readme/sketch-3.jpg" alt="Concept sketch" width="150"></td>
    <td><img src="Docs/readme/sketch-4.jpg" alt="Concept sketch" width="150"></td>
    <td><img src="Docs/readme/sketch-5.jpg" alt="Concept sketch" width="150"></td>
    <td><img src="Docs/readme/sketch-6.jpg" alt="Concept sketch" width="150"></td>
  </tr>
</table>
<p align="center"><sub>Ritual's character sheets for the Gith army and the creatures of F.A.K.K.², including the Fleshbinder, the Almighty Gith, the Soul Harvester and Sawyer Noggin.</sub></p>

---

## Ritual Entertainment

<p align="center">
  <img src="Docs/readme/ritualcom-top.png" alt="ritual.com header, 1998" width="373"><br>
  <img src="Docs/readme/ritualcom-bottom.png" alt="ritual.com navigation totems" width="373">
</p>
<p align="center"><sub>The ritual.com front page as it looked in 1998–2000: carved wood, vines and tiki totems.</sub></p>

Ritual Entertainment was a game developer in Dallas, Texas. It began in 1996 as **Hipnotic Interactive**, founded by developers who had worked on *Duke Nukem 3D* at 3D Realms, among them level designer Richard "Levelord" Gray. Its first game was *Scourge of Armagon*, the first official mission pack for id Software's *Quake*. The studio renamed itself Ritual in 1997 and went on to build *SiN*, *Heavy Metal: F.A.K.K.2*, *Star Trek: Elite Force II* and the *SiN Episodes*. The casual-games publisher MumboJumbo bought it in January 2007, and the Ritual studio as it was is gone.

```mermaid
timeline
    title Ritual Entertainment, 1996 to 2007
    1996 : Hipnotic Interactive founded in Dallas
    1997 : Quake Mission Pack 1 - Scourge of Armagon
         : Renamed Ritual Entertainment
         : Heavy Metal deal with Kevin Eastman
    1998 : SiN (Activision), on a modified Quake II engine
         : SinCTF, a free multiplayer add-on
    1999 : Quake III code snapshot arrives (February)
         : F.A.K.K.2 technology demo at E3 (May)
    2000 : Heavy Metal - F.A.K.K.2 goes gold (31 July)
         : Its engine work is licensed on as the UberTools
    2003 : Star Trek - Elite Force II (Activision)
    2004 : Counter-Strike - Condition Zero, Deleted Scenes campaign
    2006 : SiN Episodes - Emergence (Steam)
    2007 : Acquired by MumboJumbo
```

<table>
  <tr>
    <td width="33%"><img src="Docs/readme/sin-thrall-battle.jpg" alt="SiN"></td>
    <td width="33%"><img src="Docs/readme/sin-sined.jpg" alt="SinEd level editor"></td>
    <td width="33%" align="center"><img src="Docs/readme/uberengine-coming.png" alt="UberEngine logo" height="110"> <img src="Docs/readme/ritualcom-gith-wants.png" alt="Gith wants you" height="110"><br><img src="Docs/readme/ritualcom-hilites.png" alt="Ritual hi-lites" height="110"></td>
  </tr>
  <tr>
    <td><sub><i>SiN</i> (1998), where Ritual built the systems F.A.K.K.2 inherited: the scripting language, the model definitions and the spline camera.</sub></td>
    <td><sub>SinEd, Ritual's level editor for <i>SiN</i>.</sub></td>
    <td><sub>Graphics from ritual.com: the ÜberEngine teaser, the "Gith wants you" recruiting poster, and the "Ritual Hi-Lites" news banner.</sub></td>
  </tr>
</table>

### Ritual's engine family

F.A.K.K.2's engine work did not stay with F.A.K.K.2. Ritual licensed its tools and Quake III modifications as the **ÜberTools**; Rogue Entertainment built *American McGee's Alice* on them, 2015, Inc. built *Medal of Honor: Allied Assault* on the same lineage, and Ritual's own *Star Trek: Elite Force II* shipped the last ÜberRadiant. SwiftF.A.K.K.² goes back to the root instead: F.A.K.K.2 began as a Quake III snapshot, so the port builds on [SwiftQuake3](https://github.com/Jenavieve-Rose/SwiftQuake3), a Swift port of id's GPL Quake III engine, and adds Ritual's systems to it in Swift. Its map editor follows [TrenchBroom](https://trenchbroom.github.io)'s design with ÜberRadiant's F.A.K.K.2 features.

```mermaid
flowchart TB
    Q1["id Quake engine<br/>(1996)"] --> SOA["Scourge of Armagon<br/>(1997)"]
    Q1 --> SIN0["SiN, early<br/>(Quake 1 base)"]
    Q2["id Quake II engine<br/>(1997)"] --> SIN["SiN (1998)<br/>Morpheus scripts, DEF models,<br/>spline cameras"]
    SIN0 --> SIN
    SIN --> UBE["UberEngine<br/>(unfinished)"]
    Q3["id Quake III snapshot<br/>(February 1999)"] --> FAKK["Heavy Metal: F.A.K.K.2 (2000)<br/>TIKI, skeletal animation, Ghost,<br/>Zound, cinematic camera"]
    SIN --> FAKK
    FAKK --> UT["ÜberTools<br/>(licensed engine)"]
    UT --> ALICE["American McGee's Alice<br/>(2000)"]
    UT --> MOHAA["Medal of Honor:<br/>Allied Assault (2002)"]
    UT --> EF2["Star Trek:<br/>Elite Force II (2003)<br/>the last ÜberRadiant"]
    Q3GPL["Quake III Arena<br/>GPL source (2005)"] --> SQ3["SwiftQuake3<br/>(Swift 6.4)"]
    SQ3 -. "engine, forked" .-> PORT["SwiftF.A.K.K.²"]
    FAKK -. "game code 1.02,<br/>ported to Swift" .-> PORT
    EF2 -. "editor features" .-> PORT
    style PORT fill:#c0392b,color:#fff,stroke:#7b241c
    style FAKK fill:#e67e22,color:#fff,stroke:#a04000
```

---

## How Ritual made F.A.K.K.2

Most of this section comes from **Scott Alden's postmortem** of the game, published on Gamasutra on 20 December 2000.

<img src="Docs/readme/pm-hm-cover.png" alt="Heavy Metal: F.A.K.K.2 box art" align="right" width="160">

| Fact sheet | |
| --- | --- |
| Publisher | Gathering of Developers |
| Release | 31 July 2000 (gold) |
| Project length | 18 months of full production, from March 1999 |
| Team | 18 at the start, 11 at the finish |
| Budget | about US$2 million |
| Engine | id Software's Quake III engine, snapshot of February 1999 |
| Source | 364,825 lines of code in 11,519 files |
| Scripts | nearly 10,000 lines of Morpheus script |
| Development PCs | 450 MHz Pentium II, 256 MB RAM, TNT2 Ultra, 13 GB disk |
| Software | Visual C++ 6.0, Photoshop 5.0, 3D Studio Max 3.1, Deep Paint 3D, Miles Sound System |

<br clear="right">

### A team that turned over

Preproduction started in 1997 with two programmers and two level designers, alongside the *SiN* crunch. When *SiN* shipped in late 1998, the full team formed with eighteen people. By the time the game went gold, eleven were left, and only one person, art director Robert Atkins, had been on the project from the first day to the last.

```mermaid
xychart-beta
    title "F.A.K.K.2 team by discipline: start of production (bars) vs. gold (line)"
    x-axis ["Programmers", "Artists", "Level designers", "Sound", "Support", "Project manager"]
    y-axis "People" 0 --> 6
    bar [5, 5, 5, 1, 1, 1]
    line [3, 3, 3, 1, 1, 0]
```

### The engine choice

Ritual first meant to use its own **UberEngine** (the Quake II code from *SiN* with a new renderer and network layer), but it was not ready. The team weighed LithTech and Unreal, then took a limited Quake III licence when an early snapshot of the code became available at the last moment. Alden called it the best decision of the project: the team knew the Quake family, the level designers kept their editor, and the *SiN* game code dropped straight in, scripting language included. The code arrived in late February 1999 and a technology demo was ready for E3 in early May.

<table>
  <tr>
    <td width="25%"><img src="Docs/readme/e3-1.jpg" alt="E3 1999 build"></td>
    <td width="25%"><img src="Docs/readme/e3-2.jpg" alt="E3 1999 build"></td>
    <td width="25%"><img src="Docs/readme/e3-3.jpg" alt="E3 1999 build"></td>
    <td width="25%"><img src="Docs/readme/e3-4.jpg" alt="E3 1999 build"></td>
  </tr>
</table>
<p align="center"><sub>Screens from Ritual's E3 1999 technology demo, three months after the Quake III code arrived.</sub></p>

### The systems Ritual added to Quake III

Nearly every system Ritual built was driven by plain text files, so artists and designers could change the game without a recompile, and most could be edited inside the running game.

| System | What it did | Where it will live in this port |
| --- | --- | --- |
| **Skeletal animation and LOD** | Bones instead of vertex animation, with level of detail. Lead animator Darrin Hart hand-animated 11,000 frames; about 6,500 shipped | `FAKKTiki` (`.skb`, `.ska` readers, Phase 5), GPU skinning in `FAKKMetalRenderer` (Phase 14) |
| **TIKI** | Text definitions of every model, with events fired on chosen animation frames (sounds, effects). Ported from *SiN*'s DEF system | `FAKKTiki` (`.tik`, `.cik`, Phase 5) |
| **Morpheus** | The scripting language, named after *The Matrix*. About 500 commands in *SiN*, about 700 in F.A.K.K.2 | The script engine in `FAKKGameShared` (Phase 8); the 100 retail scripts run unmodified |
| **Ghost** | A particle system written from scratch, about 50 commands. The Uzi alone fires five systems: smoke, shells, muzzle flash, tracer and debris | `FAKKClientGame`, drawn by `FAKKMetalRenderer` (Phase 14) |
| **Cinematic camera** | *SiN*'s spline cameras, extended with in-game path editing, actor tracking and field-of-view control | `FAKKGame` (Phase 9), `.cam` files |
| **Zound** | An in-game tool to place sound and music triggers and mood changes without rebuilding the level | `FAKKAudio` (Phase 15), `.mus` soundtracks |

```mermaid
pie showData
    title Darrin Hart's hand-made animation frames
    "Shipped in the game" : 6500
    "Made but not used" : 4500
```

<table>
  <tr>
    <td width="33%"><img src="Docs/readme/pm-ghost-menu.png" alt="The Ghost particle system menu"></td>
    <td width="33%"><img src="Docs/readme/pm-ghost-action.png" alt="The Ghost particle system in action"></td>
    <td width="33%"><img src="Docs/readme/pm-q3radiant-shield.png" alt="Q3Radiant showing the Shield Generator puzzle"></td>
  </tr>
  <tr>
    <td><sub>The Ghost particle editor, inside the game.</sub></td>
    <td><sub>Ghost effects in a fight.</sub></td>
    <td><sub>Q3Radiant, the level editor, on the Shield Generator puzzle.</sub></td>
  </tr>
  <tr>
    <td><img src="Docs/readme/pm-3dsmax-julie.png" alt="3D Studio Max showing Julie in the battlesuit"></td>
    <td align="center"><img src="Docs/readme/pm-julie-flightsuit.png" alt="Julie in her flightsuit" height="256"> <img src="Docs/readme/pm-gith-recruiter.png" alt="The Gith Recruiter" height="256"></td>
    <td><img src="Docs/readme/pm-julies-house.png" alt="Julie's house"></td>
  </tr>
  <tr>
    <td><sub>3D Studio Max: Julie in the battlesuit, with its armour attachments.</sub></td>
    <td><sub>Julie in her flightsuit, and the Gith Recruiter.</sub></td>
    <td><sub>Julie's house in Eden.</sub></td>
  </tr>
</table>

### Bosses and concept art

<table>
  <tr>
    <td align="center"><img src="Docs/readme/pm-lord-tyler-concept.png" alt="Lord Tyler" height="300"></td>
    <td align="center"><img src="Docs/readme/pm-lord-tyler-sketch.png" alt="Concept sketch of Lord Tyler" height="300"></td>
    <td align="center"><img src="Docs/readme/pm-soul-harvester-sketch.png" alt="Concept sketch of the Soul Harvester" height="300"></td>
  </tr>
  <tr>
    <td><sub>Lord Tyler, the final boss, "on a good day".</sub></td>
    <td><sub>Concept sketch of Lord Tyler.</sub></td>
    <td><sub>Concept sketch of the Soul Harvester, a mini-boss.</sub></td>
  </tr>
</table>

### What went right, what went wrong

```mermaid
quadrantChart
    title Alden's postmortem: what helped and what hurt
    x-axis Small effect --> Large effect
    y-axis Went wrong --> Went right
    quadrant-1 Biggest wins
    quadrant-2 Helped
    quadrant-3 Minor problems
    quadrant-4 Biggest problems
    Quake III engine: [0.92, 0.94]
    In-game tools: [0.78, 0.84]
    Creative control: [0.55, 0.72]
    Single-player focus: [0.48, 0.64]
    Graphics focus: [0.70, 0.78]
    No project manager: [0.88, 0.10]
    Team turnover: [0.84, 0.16]
    Short game no multiplayer: [0.62, 0.24]
    No demo before release: [0.40, 0.30]
    Complex systems: [0.58, 0.34]
```

<sub>The positions are this README's reading of the postmortem's emphasis, not numbers from it. The postmortem lists five things that went right and five that went wrong; the worst was a stretch of twelve months without a project manager, which ended in a five-month crunch and one month of seven-day, 12- to 16-hour weeks.</sub>

### The 1999 trailer

<table>
  <tr>
    <td width="25%"><img src="Docs/readme/trailer-ritual-logo.jpg" alt="Ritual logo"></td>
    <td width="25%"><img src="Docs/readme/trailer-book.jpg" alt="The Heavy Metal book"></td>
    <td width="25%"><img src="Docs/readme/trailer-swing.jpg" alt="Julie on the cliffs"></td>
    <td width="25%"><img src="Docs/readme/trailer-dome.jpg" alt="A temple dome"></td>
  </tr>
  <tr>
    <td><img src="Docs/readme/trailer-town.jpg" alt="The pool of the water of life"></td>
    <td><img src="Docs/readme/trailer-dialogue.jpg" alt="Dialogue in Eden"></td>
    <td><img src="Docs/readme/trailer-creature.jpg" alt="A painted creature"></td>
    <td><img src="Docs/readme/trailer-boss.jpg" alt="Animated Julie"></td>
  </tr>
</table>
<p align="center"><sub>Frames from Ritual's official 1999 trailer, made from an early build.</sub></p>

---

## Why port it, and how

The retail game is a 32-bit Windows program from 2000. It needs the OpenGL drivers of its day, the Miles Sound System and an x86 CPU. None of that exists on an Apple Silicon Mac, and Ritual's engine source was never released: only the **game code** (`fgame`, `cgame`) came out, as part of the F.A.K.K.2 SDK, version 1.02.

F.A.K.K.2 has **no bytecode**. Quake III ran its game as portable QVM bytecode; F.A.K.K.2 shipped its game as native `gamex86.dll` and `cgamex86.dll`, and its menus are `.urc` layout files drawn by the engine. What ships as data, and runs unmodified, is the Morpheus scripts, the TIKI model files and the menus. So SwiftF.A.K.K.² ports the whole game to Swift:

1. **Keep the game exactly as Ritual wrote it.** Ritual's code is ported file by file, not redesigned. The regular parts (212 classes, 1,212 events, 1,406 response entries, 176 archive functions) are generated by a translator and committed; behaviour is ported by hand.
2. **One language, one platform.** Swift 6.4 in strict mode, Apple's frameworks only, no C or C++ in any build. Every subsystem is an actor; parallel work must give the same answer as serial work.
3. **Build on an engine that already follows the rules.** The engine is forked from SwiftQuake3, where F.A.K.K.2 shares Quake III's design: files, commands, collision, networking structure, the Metal renderer's core and the PHASE audio actor.
4. **Prove it bit for bit.** A reference build of Ritual's game code, kept outside this repository, records each run. The port's game state must match it bit for bit, its frames and sound within stated tolerances, and its saves must load both ways with the retail game's.
5. **Nothing hidden.** Every file taken from SwiftQuake3 is listed in [Docs/UPSTREAM.md](Docs/UPSTREAM.md) with a drift check, and each phase closes with a written audit record.

| | Retail F.A.K.K.2 (2000) | SwiftF.A.K.K.² |
| --- | --- | --- |
| Language | C and C++ | Swift 6.4, strict |
| CPU | 32-bit x86 | 64-bit arm64 |
| Operating system | Windows 95, 98, NT | macOS 27 on Apple Silicon |
| Graphics API | OpenGL 1.x | Metal 4 |
| Audio | Miles Sound System | Apple PHASE, AudioToolbox for MP3 |
| Platform layer | Win32 | AppKit, Game Controller, SwiftUI launcher |
| Build | Visual C++ 6.0 projects | Swift package and XcodeGen |
| Saves | `.sav`, `.ssv`, `.spv` | The same files, byte for byte |

---

## Architecture

The game runs as one app, `SwiftFAKK2`, holding a local server and a client that talk over loopback. Ritual's `fgame`, in Swift, runs inside the server and its `cgame` inside the client, exactly as on Windows; they talk to the engine only through the `GameModule` and `GameEngine` protocols, which replace Ritual's export and import tables.

```mermaid
flowchart TB
    subgraph APPS["Apps"]
        GAMEAPP["SwiftFAKK2<br/>the game, SwiftUI launcher"]
        EDITOR["FAKKEditor<br/>map editor, compiler,<br/>TIKI viewer, lip-sync"]
        TOOL["fakktool<br/>command-line tools"]
    end
    HOST["FAKKHost<br/>main loop, window, input"]
    subgraph GAME["Ritual's game, in Swift"]
        FGAME["FAKKGame<br/>gameplay, AI, cinematics, saves"]
        CGAME["FAKKClientGame<br/>HUD, Ghost particles,<br/>view effects, lip-sync"]
        UI["FAKKInterface<br/>uilib, URC menus"]
    end
    SHARED["FAKKGameShared<br/>class registry, events, archiver,<br/>Morpheus scripts, player movement"]
    subgraph ENGINE["Engine (forked from SwiftQuake3)"]
        SERVER["FAKKServer<br/>ServerActor: world, snapshots"]
        CLIENT["FAKKClient<br/>ClientActor: prediction"]
        REND["FAKKMetalRenderer<br/>RenderActor: Metal 4"]
        AUDIO["FAKKAudio<br/>AudioActor: PHASE"]
    end
    subgraph DATA["Data"]
        COLL["FAKKCollision<br/>BSP12, terrain"]
        TIKI["FAKKTiki<br/>TIKI, SKB/SKA, TAN"]
        ASSETS["FAKKAssets<br/>BSP12, shaders, sounds, URC"]
        NET["FAKKNetworking<br/>loopback"]
    end
    subgraph BASE["Base"]
        FS["FAKKFileSystem<br/>paks, search path"]
        CMD["FAKKCommands<br/>cvars, commands"]
        FOUND["FAKKFoundation<br/>binary reading, maths, errors"]
    end
    PAK[("Retail data<br/>fakk/*.pk3")]

    APPS --> HOST
    HOST --> SERVER
    HOST --> CLIENT
    FGAME <--> SERVER
    CGAME <--> CLIENT
    UI --> REND
    FGAME --> SHARED
    CGAME --> SHARED
    SERVER <--> NET
    CLIENT <--> NET
    CLIENT --> REND
    CLIENT --> AUDIO
    SERVER --> COLL
    SERVER --> TIKI
    REND --> ASSETS
    AUDIO --> ASSETS
    COLL --> FS
    TIKI --> FS
    ASSETS --> FS
    FS --> PAK
    FS --> FOUND
    CMD --> FOUND

    style GAME fill:#e67e22,color:#fff
    style FGAME fill:#f39c12,color:#000
    style CGAME fill:#f39c12,color:#000
    style UI fill:#f39c12,color:#000
    style SHARED fill:#c0392b,color:#fff
    style REND fill:#2c3e50,color:#fff
    style AUDIO fill:#2c3e50,color:#fff
```

Module names carry the prefix `FAKK`, so none clashes with Apple's frameworks. Target dependencies enforce the layers: a module can import only the layers below it.

### One frame

```mermaid
sequenceDiagram
    autonumber
    participant H as FAKKHost
    participant CL as ClientActor
    participant SV as ServerActor
    participant FG as FAKKGame
    participant CG as FAKKClientGame
    participant R as RenderActor (Metal 4)
    participant S as AudioActor (PHASE)
    H->>CL: keys, mouse, controller, window events
    CL->>SV: user command (loopback)
    SV->>FG: client think, run frame
    FG-->>SV: entity states, sounds, music moods
    SV-->>CL: snapshot
    CL->>CG: draw the active frame
    CG->>R: scene, TIKI models, Ghost particles, HUD (an immutable frame)
    CG->>S: positioned sounds, lip-sync amplitudes
    CL->>R: menus and console
    R-->>H: present the drawable
    S-->>S: mix, occlude by the level's walls, stream music
```

---

## Where the code comes from

At Phase 0 the repository holds 1,234 lines of Swift: the package, the apps' entry points and the test support library. The work ahead comes from two places: the SwiftQuake3 engine it was forked from, and Ritual's game code, which it ports.

```mermaid
pie showData
    title SwiftQuake3's modules, in thousands of lines
    "Kept and extended" : 72.2
    "Not used (bytecode, bots, Quake III's game)" : 87.4
```

```mermaid
pie showData
    title Ritual's game code to port to Swift (lines of C++)
    "fgame (the game)" : 134562
    "cgame (the client game)" : 25168
    "shared" : 21015
```

| SwiftQuake3 module (lines) | In SwiftF.A.K.K.² |
| --- | --- |
| Foundation (2.7k), Commands (2.2k) | Kept; F.A.K.K.2 cvars and commands added (Phase 1) |
| FileSystem (2.6k) | Kept; F.A.K.K.2 search path and both disc layouts (Phase 2) |
| Assets (6.9k) | Images and ZIP kept; BSP12, shaders, TIKI, sound and URC formats new (Phases 3, 5) |
| Collision (2.8k) | Structure kept; BSP12 and terrain new (Phase 4) |
| Networking (3.7k) | Bit stream and Huffman kept; loopback only (Phase 6) |
| Server (10.8k), Client (10.0k) | Structure kept; F.A.K.K.2 game and cgame boundaries (Phases 7, 11) |
| MetalRenderer (24.8k) | Device, pacing, materials kept; Ritual's shaders, terrain, skeletal models, Ghost new (Phases 12–14) |
| Audio (3.9k) | `AudioActor` and PHASE kept; aliases, moods, lip-sync new (Phase 15) |
| Host (1.8k) | Kept; launcher in SwiftUI (Phases 16, 17) |
| VM (3.8k), BotLibrary (22.9k), Game (60.7k) | **Not used.** F.A.K.K.2 has no bytecode and no bots; its game is Ritual's |

| Source | Version | What the port takes | Licence |
| --- | --- | --- | --- |
| [SwiftQuake3](https://github.com/Jenavieve-Rose/SwiftQuake3) | `4fb5502` | The engine, the package layout, the gate scripts, the test support | GPL-2.0-or-later |
| Ritual F.A.K.K.2 SDK | game 1.02 | `fgame`, `cgame` and shared game code, translated to Swift | Ritual's limited licence (see [NOTICE](NOTICE)) |
| id Software's q3map | GPL release | The map compiler, ported to Swift and extended for BSP12 (Track C) | GPL-2.0 |
| [TrenchBroom](https://trenchbroom.github.io) | 2026.2 | The editor's design only; no code | — |

Every file taken from SwiftQuake3 is listed in [Docs/UPSTREAM.md](Docs/UPSTREAM.md), and `Scripts/check-upstream.sh` fails the gate if a file copied unchanged is edited, or a copy is not listed.

---

## Roadmap and progress

The port is planned in nineteen phases, 0 to 18, and five tool tracks. Each phase has its own chunks, its own tests (T*n*), its own audit rows (A*n*) and the ten standard audit items (S1 to S10). A phase closes only when its gate passes, and its record is kept in `Docs/audit-phaseN.md`. The renderer, audio and interface phases run alongside the game phases by replaying draw and sound calls recorded from the reference build. No phase of 0 to 18 waits on a tool track.

```mermaid
flowchart LR
    P0["0 Project<br/>foundation"]:::done --> P1["1 Core<br/>runtime"]
    P1 --> P2["2 File system<br/>and PK3"]
    P2 --> P3["3 Game data"]
    P3 --> P4["4 Collision"]
    P3 --> P5["5 TIKI and<br/>animation"]
    P1 --> P6["6 Network<br/>messages"]
    P4 --> P7["7 Server and<br/>game boundary"]
    P5 --> P7
    P6 --> P7
    P7 --> P8["8 Native game I<br/>classes, events, scripts"]
    P8 --> P9["9 Native game II<br/>player, weapons"]
    P9 --> P10["10 Native game III<br/>actors, saves"]
    P10 --> P11["11 Client<br/>and cgame"]
    P3 --> P12["12 Renderer I<br/>Metal 4, 2D"]
    P12 --> P13["13 Renderer II<br/>the world"]
    P5 --> P14["14 Renderer III<br/>models, effects"]
    P13 --> P14
    P3 --> P15["15 Audio<br/>on PHASE"]
    P12 --> P16["16 Interface"]
    P11 --> P17["17 Playable<br/>game"]
    P14 --> P17
    P15 --> P17
    P16 --> P17
    P17 --> P18["18 Campaign<br/>and 1.0"]
    classDef done fill:#27ae60,color:#fff
```

| Phase | Status | What it delivers |
| --- | --- | --- |
| 0 | Done, 18 Dec 2026 | The repository, the package, both apps, `fakktool`, the gate scripts, the test support library and the reference build |
| 1 | Planned | Commands, cvars, Ritual's maths and random generators, bit-exact |
| 2 | Planned | The search path, both retail discs, the write folder |
| 3 | Planned | BSP12, images, shaders, fonts, sounds, URC menus, save headers |
| 4 | Planned | Traces, terrain, visibility |
| 5 | Planned | TIKI, SKB/SKA, TAN, tags and `.cik` caches |
| 6 | Planned | F.A.K.K.2's messages over loopback |
| 7 | Planned | The server and the game boundary, proven with a small Swift test game |
| 8 | Planned | The translator, Ritual's classes and events, the archiver, Morpheus scripts, the world |
| 9 | Planned | Julie: her state machine, inventory, weapons, cameras |
| 10 | Planned | Creatures, navigation, saves both ways; the first level runs end to end |
| 11 | Planned | Prediction and Ritual's cgame |
| 12 | Planned | Metal 4, Ritual's shaders, the 2D layer |
| 13 | Planned | BSP surfaces, lightmaps, terrain, sky, fog, portals |
| 14 | Planned | TIKI models, Ghost particles, beams, swipes, marks, dynamic lights |
| 15 | Planned | Sound, music and lip-sync on PHASE |
| 16 | Planned | `uilib`: the retail menus and HUD in Metal; the SwiftUI launcher |
| 17 | Planned | Start a new game, play, save, load, quit |
| 18 | Planned | The whole campaign, the soak, the speed budget, and 1.0 as source |
| C, V, K, L, E | Planned | Map compiler, TIKI viewer, script and shader checker, lip-sync tool, map editor |

---

## The renderer

<p align="center">
  <img src="Docs/readme/port-swipe-beam.jpg" alt="Sword swipe and beam effects, before and after" width="100%">
</p>
<p align="center"><sub>Ritual's sword swipe and beam effects, checked frame by frame against the retail game: the bar Phase 14 has to meet.</sub></p>

The renderer is Metal 4 only, and it starts from SwiftQuake3's: its device, frame pacing, texture upload and material compiler carry over. Ritual's work is added in three phases:

* **Phase 12: shaders and 2D.** FTX, TGA and JPEG textures with mipmaps, a material compiler for Ritual's shader keywords, the stage maths (waves, tcMods, rgbGen, alphaGen), pictures and RitualFont text.
* **Phase 13: the world.** BSP version 12 surfaces and lightmaps, LOD terrain tessellation, visibility and culling, sky, fog, portals and mirrors, and widescreen with `ui_scale`.
* **Phase 14: models and effects.** GPU skinning for skeletal models, TAN models, Ghost particles, beams, swipes, marks, dynamic lights and shadows.

Each phase is checked by replaying draw calls recorded from the reference build, then comparing frames: stage maths within 1/255, and whole frames with a mean error of at most 2/255 and 99% of pixels within 8/255, from scripted camera views at 1280×720.

<table>
  <tr>
    <td width="50%"><img src="Docs/readme/port-hud.jpg" alt="HUD with water and weapons"></td>
    <td width="50%"><img src="Docs/readme/port-sword-swipe.png" alt="Sword swipe in Lander's Roost"></td>
  </tr>
  <tr>
    <td><sub>The HUD: health and water gauges, and the weapon in each hand.</sub></td>
    <td><sub>A sword swipe in Lander's Roost.</sub></td>
  </tr>
</table>

---

## Sound

The retail game used the Miles Sound System. The port plays everything through Apple PHASE, by the rules of Ritual's own Sound System document and each alias's minimum and maximum distances. SwiftQuake3's `AudioActor` and PHASE engine set-up carry over; MP3 music and speech are decoded with AudioToolbox.

```mermaid
flowchart LR
    G["FAKKGame / FAKKClientGame<br/>sounds, music moods,<br/>dialogue"] --> CORE["FAKKAudio<br/>AudioActor: aliases, channels,<br/>priorities, attenuation"]
    MUS[".mus soundtracks<br/>.mp3 / .wav"] --> DEC["AudioToolbox<br/>MP3 decoding"] --> CORE
    LIP[".lip files"] --> CORE
    CORE --> PH["Apple PHASE<br/>spatial audio, binaural,<br/>wall occlusion, reverb"]
    CORE --> MOUTH["Lip-sync amplitudes<br/>to the client game"]
    BSP["Level geometry"] --> PH
```

| Checked in Phase 15 | Against |
| --- | --- |
| Voice allocation | A recorded run of the reference build |
| Gain against distance | Each alias class, by Ritual's distance rules |
| Mood transitions | A recorded run, across the `.mus` soundtracks |
| Lip-sync playback | The reference build's lip-sync trace |

---

## Asset formats

Every asset type the engine reads gets a bounds-checked decoder whose errors name the file, the section and the offset, with tests for good, malformed and boundary input.

| Format | Extensions | What it holds | Read by |
| --- | --- | --- | --- |
| pk3 | `.pk3` | Zip archives holding all game data | `FAKKFileSystem` (Phase 2) |
| bsp | `.bsp` | Maps, version 12: geometry, lightmaps, brushes, entities, terrain | `FAKKAssets` (Phase 3) |
| images | `.ftx`, `.tga`, `.jpg` | Ritual's texture format, Targa and JPEG | `FAKKAssets` (Phase 3) |
| tan | `.tan` | Vertex-animated models (Ritual's MD3 successor) | `FAKKTiki` (Phase 5) |
| skeletal | `.skb`, `.ska` | Skeletal meshes and animations | `FAKKTiki` (Phase 5) |
| tiki | `.tik`, `.cik` | Model definitions and Ritual's compiled caches | `FAKKTiki` (Phase 5) |
| shader | `.shader` | Surface shaders with F.A.K.K.2 keywords | `FAKKAssets` (Phase 3) |
| sound | `.wav`, `.mp3` | Effects, speech, music | `FAKKAssets` (Phase 3) |
| soundtrack | `.mus` | Music moods and their tracks | `FAKKAssets` (Phase 3) |
| lipsync | `.lip` | Mouth amplitudes for dialogue | `FAKKAssets` (Phase 3) |
| sound lists | `.snd`, aliases | Sound aliases and their parameters | `FAKKAssets` (Phase 3) |
| urc | `.urc`, `.inc` | Menu and HUD layouts | `FAKKAssets` (Phase 3) |
| ritualfont | `.RitualFont` | Bitmap fonts | `FAKKAssets` (Phase 3) |
| save | `.sav`, `.spv`, `.ssv` | Save games, screenshots, save records | `FAKKAssets` (Phase 3), game objects in Phase 10 |
| script | `.scr` | Morpheus scripts | `FAKKGameShared` (Phase 8) |

---

## Testing

### The oracle

Ritual's original engine cannot run beside the port, so the port is checked against what can be recorded:

* **Retail artefacts.** The paks, the retail save games, Ritual's compiled TIKI caches (`.cik`), the shipped `.lip` files, and retail maps next to their `.map` sources (`swamp1`, `homes2evil`).
* **Ritual's SDK and documents.** The game source, and the HMF2 Radiant manuals: the TIKI and QuakeEd specifications, the Sound System, the Event specification, the GUI and Ghost.
* **The reference build.** Ritual's game code built for arm64 with `-ffp-contract=off` and run headless, outside this repository (`Reference/`). With its clock stopped (`sv_manualframes`), its seed fixed (`sv_seed`) and frames stepped by `runframes`, it prints a hash of every entity, the player and the collision world (`statehash`). The port must print the same hash, frame for frame.
* **id's source and SwiftQuake3,** for the parts F.A.K.K.2 inherits unchanged.

### The test rule

Each phase tests only what it completed, to keep the suite from creeping and the gate from growing long:

* **A phase's suite covers only that phase's chunks.** Every test row names the chunk it proves. No row re-proves an earlier phase, and none tests a later one.
* **A gate runs only the phase's own tests:** the test files added or changed since the last `Phase N:` commit. Earlier phases' tests run with `verify.sh --all`.
* **No long tests by default.** Each test aims to finish in seconds. The campaign walk, the soak and all-maps sweeps are tagged `.long` and run once, in the phase whose chunk they prove.
* **Deferred tests** are `.disabled("Needs Phase N")`, with a row in the design document's ledger, and run at Phase N's gate.

| Layer | What it proves | Tag |
| --- | --- | --- |
| Unit | One type's contract against synthetic bytes | — |
| Fixture | Behaviour against pinned captures and goldens | — |
| Retail | Retail files decode; counts match the census | `.retailData` |
| Parity | Swift equals the reference bit for bit, or within tolerance | `.parity` |
| Render parity | Stage maths and frames within the stated tolerances | `.gpu` |
| Long | Campaign walk, soak, all-maps sweeps | `.long` |

### The standard audit

| Item | What every phase gate checks |
| --- | --- |
| S1 | Swift 6 mode, zero warnings, Debug and Release, arm64 |
| S2 | `swift format lint --strict` clean |
| S3 | No force unwraps, `try!`, `fatalError`, `@unchecked Sendable` or `nonisolated(unsafe)` outside tests without a justifying comment |
| S4 | No C idioms |
| S5 | Names read as intent |
| S6 | Files under about 300 lines, functions under about 40 |
| S7 | Decoders bounds-check; errors name file, section and offset |
| S8 | Tests cover success, malformed input and boundaries, and prove only this phase's chunks |
| S9 | An SPDX header on every file; no retail bytes committed |
| S10 | Apple frameworks only; every `import` on the allow-list; behaviour comments cite Ritual's or id's files |

---

## Changes to Ritual's code

Ritual's code is ported, not redesigned. The port keeps Ritual's behaviour, with one kind of exception: crashes and undefined behaviour that 32-bit Windows let slide are fixed, and each fix is written down with what the original did, what the port does and why. New game content and changes to Ritual's design are not goals.

Where the reference build and Ritual's original disagree, the retail artefacts decide.

---

## Test

The phase gate: lint, import and upstream checks, Debug and Release builds, then the current phase's tests, once optimised with Metal validation and once under Thread Sanitizer:

```bash
Scripts/verify.sh
```

Every test, and the apps' Release builds:

```bash
Scripts/verify.sh --all
```

The tests changed since a given commit:

```bash
Scripts/verify.sh --since HEAD~3
```

Also run the tests tagged `.long`:

```bash
Scripts/verify.sh --long
```

Build the reference and check one phase's captures against it (see [Reference/README.md](Reference/README.md)):

```bash
Scripts/parity.sh --phase 0
```

Tests that read retail data look for `SWIFTFAKK2_DATA`, then `Heavy Metal - FAKK 2/fakk` beside this folder, and are skipped when neither holds a retail release; the summary counts what was skipped.

---

## Tools

| Tool | What it does | Lands |
| --- | --- | --- |
| `SwiftFAKK2.app` | The game | Phase 17 |
| `fakktool assets` | `census`, `verify` and `saves` over a `fakk` folder | Phases 2–3, 10 |
| `fakktool game-tables` | The translator: generates Ritual's classes, events, response tables and archive skeletons in Swift, with `--check` for drift | Phase 8 |
| `fakktool pmove-replay` | Scripted player movement, compared with the reference | Phase 8 |
| `fakktool view` | The renderer alone: loads a map and runs scripted camera paths | Phase 13 |
| `fakktool compile` | The map compiler: `.map` to BSP12 with terrain, visibility and light | Track C |
| `fakktool check` | Script and shader problems, with file and line | Track K |
| `FAKKEditor.app` | The map editor, with the compiler, TIKI viewer and lip-sync tool as windows | Tracks E, V, L |

The map editor follows TrenchBroom's design (3D-first editing, vertex, clip and CSG tools, a UV editor, entity and material browsers, an issue browser, layers, unlimited undo) and adds ÜberRadiant's F.A.K.K.2 features: terrain editing, live TIKI entities, path nodes, script editing with diagnostics, and play from the editor. It is built in Swift with Metal 4 and SwiftUI. Its entity definitions are generated from the Swift game's class registry and checked against Ritual's SDK definitions.

---

## Repository layout

| Path | Contents |
| --- | --- |
| `App` | The `SwiftFAKK2` game app |
| `Editor` | The `FAKKEditor` app |
| `Engine/Package.swift` | The Swift package: every module, with the strict settings and the layering |
| `Engine/Sources/FAKK*` | The modules of the [architecture](#architecture), one folder each |
| `Engine/Sources/fakktool` | The command-line tool |
| `Engine/Tests/FAKKTestSupport` | Test support: byte and zip builders, temporary workspaces, retail-data discovery, tags |
| `Engine/Tests/*Tests` | The test suites |
| `project.yml` | The XcodeGen project for both apps and `fakktool` |
| `Scripts` | The gate (`verify.sh`), import, upstream and test-target checks, phase test selection, parity |
| `Reference` | Builds the reference and records its captures; nothing it builds is committed |
| `Docs` | The design document, the upstream manifest, phase audit records, and this README's images (`Docs/readme`) |

---

## Gallery

<table>
  <tr>
    <td width="33%"><img src="Docs/readme/press-1.jpg" alt="Press screenshot"></td>
    <td width="33%"><img src="Docs/readme/press-2.jpg" alt="Press screenshot"></td>
    <td width="33%"><img src="Docs/readme/press-3.jpg" alt="Press screenshot"></td>
  </tr>
  <tr>
    <td><img src="Docs/readme/press-4.jpg" alt="Press screenshot"></td>
    <td><img src="Docs/readme/press-5.jpg" alt="Press screenshot"></td>
    <td><img src="Docs/readme/press-6.jpg" alt="Press screenshot"></td>
  </tr>
  <tr>
    <td><img src="Docs/readme/shot-7.jpg" alt="Press screenshot"></td>
    <td><img src="Docs/readme/fakkhouse-cinematic.jpg" alt="Julie on a hill above the landscape"></td>
    <td><img src="Docs/readme/pm-happy-mask.png" alt="Julie fighting the Happy Mask Hourde"></td>
  </tr>
  <tr>
    <td><img src="Docs/readme/pm-hm2000-scene.png" alt="Heavy Metal 2000: Julie and Germaine"></td>
    <td><img src="Docs/readme/orb-wallpaper.jpg" alt="Heavy Metal F.A.K.K.2 wallpaper"></td>
    <td><img src="Docs/readme/royo-wallpaper.jpg" alt="Luis Royo wallpaper"></td>
  </tr>
</table>

---

## Credits and licence

**Heavy Metal: F.A.K.K.2** was made by **Ritual Entertainment** and published by Gathering of Developers in 2000. *Heavy Metal*, Julie and the F.A.K.K.² universe come from Kevin Eastman, Simon Bisley and *Heavy Metal* magazine. This project is a fan port; it is not affiliated with or endorsed by any of them, and it includes none of the game's data.

The engine stands on the work of **id Software** (the Quake III Arena engine and q3map, released under the GPL) and on [SwiftQuake3](https://github.com/Jenavieve-Rose/SwiftQuake3), from which it was forked. The game modules translate the game source in **Ritual's F.A.K.K.2 SDK**. The map editor's design follows [TrenchBroom](https://trenchbroom.github.io) and Ritual's ÜberRadiant.

**Images** in this README are Ritual Entertainment's press screenshots, wallpapers and concept art; artwork by Luis Royo; stills from *Heavy Metal 2000*; frames from Ritual's 1999 trailer; illustrations from Scott Alden's [Gamasutra postmortem](https://web.archive.org/web/2001/http://www.gamasutra.com/features/20001220/alden_01.htm) (20 December 2000) and graphics from ritual.com, both as kept by the [Internet Archive](https://web.archive.org/web/20000304014643/http://www.ritual.com/); and frames of the game rendered from the retail data. They belong to their owners and are shown here to document the game's history.

**Licence.** GPL-2.0-or-later throughout, game modules included ([LICENSE](LICENSE)). Files forked from SwiftQuake3 keep their notices. The game modules are translations of Ritual's SDK code, whose own terms are summarised in [NOTICE](NOTICE). *Heavy Metal: F.A.K.K.2* and *Quake III Arena* are trademarks of their owners.

**Source only.** No built program is distributed: each player builds their own copy, and neither the source nor the app holds any of the game's data.

Plan, phases, test suites and audit checklists: the [design document](Docs/DesignDoc.html).
