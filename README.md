# It Scales!

**English** · [Português](LEIA-ME.md)

A free, open source game that teaches System Design by letting you build it. Place the pieces, connect them, send in the traffic and find out whether your system holds up.

![Main menu, with the game's name next to a small animated system](imagens/menu_en.png)

It Scales! is inspired by *Turing Complete*, which teaches how computers work by having you build one. Here, you help Dona Lúcia keep her online store running as it gets more and more popular.

You don't need to know how to program. Each component is explained in plain language first, with an everyday comparison. If you already know the subject, the technical details are right below, and the later levels ask for more than connecting everything.

## How it plays

1. **Read the situation.** Each level has a story, the expected traffic and its goals, such as errors, response time and monthly cost.
2. **Build the system.** Add components to the board and connect them with wires.
3. **Run the simulation.** Watch each request travel along the wires, and see where they pile up.
4. **Adjust and try again.** When something fails, the game explains what happened and leaves the solution to you.

![Simulation of the Sale day level: traffic rises, the server's queue fills up and requests start to fail](imagens/simulacao_en.gif)

*Sale day, with a single server. Blue circles are reads and orange squares are writes. Filled ones are on their way, hollow ones are coming back.*

![Result screen explaining that the server's queue filled up and asking how many requests were reaching it](imagens/derrota_en.png)

### Controls

| Action | How |
| --- | --- |
| Add a component | Click it below the board, or drag it into place |
| Connect | Drag from the dot on the right of a component to another component |
| Move | Drag the component |
| Delete a component or wire | Right-click it, or select it and press Delete |
| Learn what a component does | Click it |
| Go back | Esc |

![First level, with the story and goals on the left, the board in the center and the explanation of the server on the right](imagens/fase1_en.png)

## What's in the game

The game is in development. Two chapters are complete, and each one ends with a level that calls for everything you learned in it:

- **Chapter 1, scalability, with ten levels.** It introduces the server, the database, the load balancer and the cache, one at a time.
- **Chapter 2, fault tolerance, with nine levels.** Servers shut down, the card company stumbles and bots show up at the door. It introduces the health check, retries, the circuit breaker and the rate limiter.

The chapter map also shows seven chapters marked "Under construction". They are the current plan and can still change: asynchronous processing, latency, replication, partitioning, consistency, events and trade-offs.

![Chapter map, with chapters 1 and 2 available and the other seven marked as under construction](imagens/capitulos_en.png)

The game is available in English, Brazilian Portuguese and Spanish. You can switch languages in the main menu.

Your progress is saved automatically: completed levels get a check mark, and each board stays the way you left it.

## Running the game

### Download

| System | File | How to open it |
| --- | --- | --- |
| Windows | [It-Scales-Windows.exe](https://github.com/Scommegna/it-scales/releases/latest/download/It-Scales-Windows.exe) | Open the file. If "Windows protected your PC" shows up, click **More info** and then **Run anyway**. |
| Mac | [It-Scales-macOS.zip](https://github.com/Scommegna/it-scales/releases/latest/download/It-Scales-macOS.zip) | Unzip it and open the app. macOS blocks it the first time: go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway**. |
| Linux | [It-Scales-Linux.AppImage](https://github.com/Scommegna/it-scales/releases/latest/download/It-Scales-Linux.AppImage) | Allow it to run as a program in the file's properties and open it. |

The Windows and Linux files are for 64-bit Intel and AMD processors. The Mac one also works on Apple Silicon. The warnings appear because the game has no paid signing certificate, so only download it from the [releases page](https://github.com/Scommegna/it-scales/releases), which also has the earlier versions.

### From the source code

You need [Godot 4.8](https://godotengine.org/download) (the standard version, without .NET).

1. Get a copy of this repository.
2. Open Godot, click **Import** and choose the `project.godot` file.
3. Press **F5** to play.

If you prefer the terminal, run these in the project folder. The first one is only needed the first time:

```bash
godot --headless --path . --import
godot --path .
```

## For developers

The game is written in GDScript. The code, its comments and the tests are in Portuguese.

| Where | What |
| --- | --- |
| `scripts/simulacao.gd` | Simulation rules, independent of the screen |
| `scripts/catalogo.gd` | Cost, capacity and texts of each component |
| `scripts/fases/` | Story, traffic, goals and hints of each level |
| `scripts/capitulos.gd` | The chapters and their levels |
| `traducoes/` | English and Spanish texts |
| `testes/` | Automated tests, including full playthroughs with simulated mouse and keyboard |

Run all the tests with:

```bash
godot --headless --path . --script res://testes/rodar.gd
```

And the linter with (Python 3.11 or newer):

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-lint.txt
.venv/bin/gdlint scripts testes guia publicacao
```

Both also run on GitHub Actions for every pull request to `main`. Each merge into `main` that passes them publishes a new version for the three systems.

[AGENTS.md](AGENTS.md), in Portuguese, has the full file guide, the design decisions and the code conventions. Read it before changing the game. The [visual guide](GUIA-VISUAL.md), also in Portuguese, is the design system: when to use each color, text size and interface piece.

### What the simulation simplifies

- Writes don't clear what is in the cache.
- A server isn't kept busy while it waits for the database. It is while it waits for the payment, because chapter 2 is about that.
- Repeating a charge never bills the customer twice.
- In a crash, the server that has worked the most goes down, and it comes back on its own.
- Costs and capacities are game numbers, not real prices.

## License

The game is released under the [MIT License](LICENSE), © 2026 Lucas Scommegna. The Inter font keeps its own license, the [OFL](fontes/LICENCA-Inter.txt).
