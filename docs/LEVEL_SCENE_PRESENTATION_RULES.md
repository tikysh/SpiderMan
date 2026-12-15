# World-Space Level Presentation Rules

These rules are a project requirement for all future campaign scenes, chases, and boss encounters.

## No scrolling-background substitute for a playable level

A chase must read as a traversable 2D space, not as a stationary hero with scenery sliding behind them. The player should visibly travel through the room or level. Fixed architecture, doors, cover, floor markings, lighting, and hazards should stay anchored to their world positions. Camera movement is allowed only when it follows real player/world progression; do not fake movement by endlessly offsetting a background.

## Boss fights need a real arena

A major boss encounter must have a dedicated world-space arena comparable to the Doctor Octopus encounter:
- A readable, enclosed location with a clear floor and visible side boundaries.
- Actual floor and boundary collision geometry in the world scene.
- Architectural depth: walls, large structural elements, machinery, platforms/catwalks, lighting, foreground and background layers.
- A camera framing the combat space rather than a flat parallax plate.
- Player and boss movement that is legible relative to the arena's physical landmarks.

A detailed background illustration by itself is not a boss arena. Setpieces should be instantiated as world nodes (for example Node2D scenes) and should include their collision geometry.

## Preserve character art and gameplay readability

- Never distort character anatomy or independently stretch limbs/heads/torso to fake size.
- Scale complete characters uniformly.
- Keep floor contact, shadows, attack telegraphs, and hazard locations consistent with the world geometry.
- Keep HUD and story dialogue in the CanvasLayer; keep level architecture in the world layer.

## Review checklist

Before marking a new chase or boss encounter complete, verify:
1. The player visibly changes position through a fixed level.
2. Doors, platforms, walls, and hazards remain anchored to the room.
3. Boss arenas have a distinct world-space scene and collision boundaries.
4. The camera and world-space floor align with character feet.
5. The encounter still works after F10 stage preview/resume and exits cleanly back to the city.
