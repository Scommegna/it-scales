# It Scales!

**English** · [Português](LEIA-ME.md)

A free, open source game that teaches System Design by letting you build it. Place the pieces, connect them, send in the traffic and find out whether your system holds up.

![Main menu, with the game's name next to a small animated system](imagens/menu_en.png)

It Scales! is inspired by *Turing Complete*, which teaches how computers work by having you build one. Here, you help Dona Lúcia keep her online store running as it gets more and more popular.

You don't need to know how to program. Each component is explained in plain language first, with an everyday comparison. If you already know the subject, the technical details are right below, and the later levels ask for more than connecting everything.

## How it plays

1. **Read the situation.** Each level has a story, the expected traffic and three goals: errors, response time and monthly cost.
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

The game is in development. **Chapter 1, about scalability, is complete, with ten levels.** It introduces the server, the database, the load balancer and the cache one at a time, and ends with a level that calls for everything you learned.

The chapter map also shows eight chapters marked "Under construction". They are the current plan and can still change: fault tolerance, asynchronous processing, latency, replication, partitioning, consistency, events and trade-offs.

![Chapter map, with chapter 1 available and the other eight marked as under construction](imagens/capitulos_en.png)

The game is available in English, Brazilian Portuguese and Spanish. You can switch languages in the main menu.

Your progress is saved automatically: completed levels get a check mark, and each board stays the way you left it.

## Running the game

There is no ready-made download yet, so you run the game from the source code with [Godot 4.8](https://godotengine.org/download) (the standard version, without .NET).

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
.venv/bin/gdlint scripts testes
```

Both also run on GitHub Actions for every pull request to `main`.

[AGENTS.md](AGENTS.md), in Portuguese, has the full file guide, the design decisions and the code conventions. Read it before changing the game.

### What the simulation simplifies

- Writes don't clear what is in the cache.
- A server isn't kept busy while it waits for the database.
- Costs and capacities are game numbers, not real prices.

## License

The game is released under the [MIT License](LICENSE), © 2026 Lucas Scommegna. The Inter font keeps its own license, the [OFL](fontes/LICENCA-Inter.txt).
