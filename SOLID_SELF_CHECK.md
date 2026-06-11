# SOLID Self-Check — Phase 3: LifeTrack

All five SOLID principles are verified and satisfied in this implementation.

---

## ✅ S — Single Responsibility Principle

> *One class, one reason to change.*

| Class            | Single Responsibility                                      |
| ---------------- | ---------------------------------------------------------- |
| `Event`          | Carries event data and formats it for display              |
| `Handler`        | Defines the handler contract (abstract interface)          |
| `EventRouter`    | Manages handler registration and event dispatch            |
| `ConsoleHandler` | Prints formatted events to the terminal                    |
| `FileHandler`    | Appends formatted events to a log file                     |
| `StatsHandler`   | Collects statistics and prints a session summary on exit   |
| `App`            | Handles user interaction and the CLI menu loop             |

Each class has exactly one reason to change. For example, if we change the log file format, only `FileHandler` changes. If we change the menu options, only `App` changes. No class does two jobs.

---

## ✅ O — Open/Closed Principle

> *Open for extension, closed for modification.*

The `EventRouter` accepts any `Handler` subclass through its `register` method. To add a new output (e.g. an HTML report, a SQLite logger), we:
1. Create one new file with a new `Handler` subclass
2. Register it in `main.rb`

The `EventRouter`, `App`, and all existing handlers remain **completely untouched**. The system is extended without modifying existing code.

---

## ✅ L — Liskov Substitution Principle

> *Subtypes must be substitutable for their base types.*

All three handlers (`ConsoleHandler`, `FileHandler`, `StatsHandler`) inherit from `Handler` and implement `#handle(event)` with the same signature. The `EventRouter` can call `#handle` on any of them interchangeably — it never needs to check which type it's dealing with. Swapping one handler for another requires zero changes to the router or any other handler.

---

## ✅ I — Interface Segregation Principle

> *No client should be forced to depend on methods it does not use.*

The `Handler` abstract class exposes exactly **one method**: `#handle(event)`. There are no extra methods that some handlers would implement and others would ignore. Every handler uses the full interface. The contract is as lean as possible.

---

## ✅ D — Dependency Inversion Principle

> *Depend on abstractions, not on concretions.*

The `EventRouter` depends **only** on the `Handler` abstraction:
- It stores an array of `Handler` objects
- It calls `handler.handle(event)` without knowing the concrete type
- It never `require`s `ConsoleHandler`, `FileHandler`, or `StatsHandler`
- It validates registration with `handler.is_a?(Handler)` — checking the abstraction, not a concrete class

The only file that knows about concrete types is `main.rb` (the composition root), which is the correct place for wiring dependencies.
