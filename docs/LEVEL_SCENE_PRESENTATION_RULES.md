# World-Space Level Presentation Rules

These rules are a project requirement for all future campaign scenes, chases, and boss encounters.

## No scrolling-background substitute for a playable level

A chase must read as a traversable 2D space, not as a stationary hero with scenery sliding behind them. The player should visibly travel through the room or level. Fixed architecture, doors, cover, floor markings, lighting, and hazards should stay anchored to their world positions. Camera movement is allowed only when it follows real player/world progression; do not fake movement by endlessly offsetting a background.

## Boss fights need a real open world-space location

A major boss encounter must have a dedicated, spacious, open playable location. Prefer rooftops, plazas, docks, industrial yards, broad bridges or other environments that fit the story description. Do not default to a closed room, narrow corridor or boxed-in arena; an enclosed location is allowed only when the owner explicitly asks for it.

- The playable space must be a real world-space scene with a broad continuous floor and room for both fighters to move, evade and reposition.
- Keep architecture, skyline, machinery, platforms, lights, foreground and background depth anchored to world coordinates. The setting must read as a beautiful, coherent location, not as a flat illustration behind a static camera.
- Avoid invisible side walls, forgotten city colliders and decorative props that block the fight. Boundaries must be intentional and visually legible; decoration is non-solid unless it is deliberately designed as cover or a hazard.
- Give the camera enough width to show the arena and its environmental landmarks while following real player/boss movement.
- Keep boss telegraphs, hit effects and interaction prompts readable within the open space.

A detailed background illustration by itself is not a boss arena. Setpieces should be instantiated as world nodes (for example Node2D scenes) and include only the collision geometry required by the intended open-level design. This open-arena rule supersedes older references to enclosed boss rooms in this document.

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
