# Technique videos

Drop looping 360° clips here, two per movement:

- `<exercise id>_athlete.mp4` – the grey athlete with the working muscles in red
- `<exercise id>_bonnie.mp4` – Bonnie

for example `ex_hip_thrust_athlete.mp4`. The technique viewer plays the clip that
matches the Mannequin / Bonnie switch (a plain `<exercise id>.mp4` also works), muted
and looping, in place of the 3D demonstrator. A clip named after the exercise a
variant reuses (`demoAs`) covers the variants too.

Recommended: 1080×1350 (4:5), H.264, 6–10 s, seamless loop, no audio.
Prompts for an AI video generator are in `docs/technique_video_prompts.md`
(regenerate with `test/tool/video_prompts_test.dart` after changing the library).
