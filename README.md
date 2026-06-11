# LifeTrack — The Smart Event Router

A CLI tool that lets users log life events (work sessions, study blocks, workouts, meals) and reacts to each one through a pluggable pipeline of outputs using the **Observer** and **Strategy** design patterns, fully compliant with **SOLID** principles.

## How to Run

```bash
ruby main.rb
```

## Architecture

```
              ┌──────────────────────────────────────────┐
              │              EventRouter                 │
              │   handlers: [Handler, Handler, ...]      │
              │   dispatch(event) → calls each handler   │
              └──────────────────┬───────────────────────┘
                                 │  knows only Handler (D)
          ┌──────────────────────┼───────────────────────┐
          ▼                      ▼                       ▼
  ┌───────────────┐    ┌──────────────────┐    ┌──────────────────┐
  │ConsoleHandler │    │   FileHandler    │    │  StatsHandler    │
  │ prints event  │    │ appends to log   │    │ collects stats,  │
  │ to terminal   │    │    file          │    │ prints on exit   │
  └───────────────┘    └──────────────────┘    └──────────────────┘
       one job each (S) — interchangeable (L) — lean interface (I)
```

### File Structure

```
Phase03/
├── lib/
│   ├── event.rb                  # Immutable data model for life events
│   ├── handler.rb                # Abstract handler — the shared contract
│   ├── event_router.rb           # Observer hub — dispatches to all handlers
│   └── handlers/
│       ├── console_handler.rb    # Prints formatted event to terminal
│       ├── file_handler.rb       # Appends event to lifetrack.log
│       └── stats_handler.rb      # Collects stats, prints summary on exit
├── app.rb                        # CLI menu loop (dependency-injected)
├── main.rb                       # Entry point — composition root
├── SOLID_SELF_CHECK.md           # SOLID principles self-check
└── README.md                     # This file
```

### How to Add a New Output

1. Create a new file in `lib/handlers/` (e.g. `html_handler.rb`)
2. Define a class that inherits from `Handler` and implements `#handle(event)`
3. In `main.rb`, `require_relative` the new file and `router.register(YourHandler.new)`

**Nothing else changes.** This is the Open/Closed principle in action.

---

## Architect's Test — Written Answers

### 1. What data does a single life event need to carry?

A life event carries four fields:

| Field         | Type     | Purpose                                         |
| ------------- | -------- | ------------------------------------------------ |
| `type`        | Symbol   | Categorises the event (:work, :study, :exercise, :meal) |
| `description` | String   | User-provided context for the event              |
| `duration`    | Integer  | Duration in minutes (0 when not applicable)      |
| `timestamp`   | Time     | When the event was created (auto-set)            |

These are the minimum fields that every output needs: the console handler needs all four for formatting, the file handler needs them for the log line, and the stats handler needs `type` and `duration` for aggregation. The `timestamp` is auto-set rather than user-provided because it represents when the event was actually logged.

### 2. You want to print an event AND write it to a file at the same time, without putting both in the same class. How do you structure that?

Use the **Observer pattern**: create an `EventRouter` that holds a list of handler objects. Each handler does exactly one job — `ConsoleHandler` prints, `FileHandler` writes. When an event fires, the router iterates through all handlers and calls `#handle(event)` on each one. Neither handler knows the other exists; they both receive the same event independently. This keeps each class focused on a single responsibility while achieving simultaneous output.

### 3. What is the one thing every output must have in common?

Every output must implement the `#handle(event)` method. This is the **shared interface** (defined in the abstract `Handler` class) that the `EventRouter` calls on every registered handler. Because the router only knows about this one method, it can dispatch events to any handler — console, file, stats, or any future output — without knowing which specific type it's talking to. This is Interface Segregation (one lean method) and Dependency Inversion (router depends on the abstraction).

### 4. If adding a new output requires opening and editing the router — which SOLID principle breaks, and how does the architecture prevent that?

The **Open/Closed Principle (O)** breaks. A class should be open for extension but closed for modification. If the router contained a hard-coded list of outputs or `if/case` branches for each handler type, adding a new output would force changes to existing, tested code — risking regressions.

The architecture prevents this by:
- Making the router store an array of generic `Handler` objects
- Providing a `register(handler)` method that accepts any `Handler` subclass
- Never referencing concrete handler classes inside the router

Adding a new output means: (1) create a new `Handler` subclass in its own file, (2) register it in `main.rb`. The `EventRouter` class itself is never modified.

---

## Design Patterns Used

| Pattern      | Implementation                                                          |
| ------------ | ----------------------------------------------------------------------- |
| **Observer** | `EventRouter` notifies all registered handlers when an event is dispatched |
| **Strategy** | Each handler is a swappable algorithm — add/remove without touching the router |

## Ruby Version

- Ruby 3.0.2
