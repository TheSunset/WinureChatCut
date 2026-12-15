# Bundled Color presets

Each JSON file is an ordinary `{ "name": "…", "color": { … } }` preset.
Bundled and user files share the Flux 1.3.29 Color property schema, parser and
application path. Release scripts copy this directory to `resources/color-presets`
on macOS, Windows and Linux. Development reads this source directory directly.

70s, AG200 and TX3200 apply their included static values and reset omitted
settings in the selected Correction, including the Creative LUT and its
intensity. Camera input remains independent. The presets require no LUT files.
A valid user file with the same name replaces the bundled recipe in the menu.
Removing that file reveals the bundled preset.

These are creative recreations of supplied references, not proprietary filter
equivalence. The recipes use only published properties. The development-only
grain tonal-response parameter is omitted. Core Look and Film Look Blend return
to defaults when the recipe omits those fields.
