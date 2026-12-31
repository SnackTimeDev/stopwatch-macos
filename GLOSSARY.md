# Stopwatch

A macOS menu bar stopwatch: each running copy of the app puts one stopwatch in the menu bar.

## Language

**Stopwatch Instance**:
One running copy of the app. Each **Stopwatch Instance** owns exactly one **Menu Bar Item** and one **Elapsed Time**.
_Avoid_: Widget

**Menu Bar Item**:
The single spot in the macOS menu bar belonging to a **Stopwatch Instance**, showing its **Elapsed Time**. A primary click toggles the **Stopwatch Instance** between **Running** and **Paused**; a secondary click opens its menu.
_Avoid_: Widget, status item, tray icon

**Menu**:
The menu opened by secondary-clicking a **Menu Bar Item**. It holds **Reset**, New Stopwatch, and Quit Stopwatch.

**Elapsed Time**:
The duration accumulated by a **Stopwatch Instance** since it was started, excluding paused periods and including time while the Mac is asleep.
_Avoid_: Clock, timer

**Running**:
The state of a **Stopwatch Instance** in which its **Elapsed Time** advances.

**Paused**:
The state of a **Stopwatch Instance** in which its **Elapsed Time** is frozen and can be resumed.

**Stopped**:
The state of a **Stopwatch Instance** whose **Elapsed Time** is zero. A newly launched **Stopwatch Instance** is stopped.

**Reset**:
The action, selected from the **Menu**, that returns a **Stopwatch Instance** to **Stopped** at 00:00:00, whether it is **Running**, **Paused**, or already **Stopped**.
_Avoid_: Clear, zero, restart