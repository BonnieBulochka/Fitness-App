# Bonnie technique videos – AI video prompts

The app plays `assets/technique/<exercise id>.mp4` when it exists. It falls back to the
3D demonstrator otherwise. These prompts recreate the look of the reference reel:
a photoreal, fluffy maltipoo in a pink outfit, filmed in a bright gym. Use an
image-to-video model (for example Veo, Kling, Runway or Sora) and give it a few real
photos of Bonnie as the reference image, so it's really her.

## Base prompt (paste first, then add the exercise line)

> Photorealistic 4K video. Bonnie, a small fluffy apricot-cream maltipoo with a pink
> bow on top of her head, wearing a pink ribbed tank top and pink gym shorts, stands
> upright like a human athlete in a bright modern gym (mirrors, dumbbell racks,
> soft daylight, shallow depth of field). She performs **{EXERCISE}** with perfect
> technique: **{CUES}**. Slow controlled lowering of about 3 seconds, brief pause,
> powerful lift. **The camera makes one smooth 360° orbit around her at hip height
> during 3 repetitions**, so the movement is visible from the front, side and back.
> Steady, cinematic, no cuts, no text, no music, seamless loop, 8 seconds, 4:5.

Negative prompt: cartoon, extra limbs, distorted paws, wrong equipment, rounding
back, bouncing, text, watermark, people.

## Exercise lines

| id | {EXERCISE} | {CUES} |
|---|---|---|
| ex_hack_squat | a hack squat on a plate-loaded hack squat machine | back flat on the pad, feet shoulder-width turned out 45°, knees track over the toes, thighs to parallel |
| ex_leg_press | a 45° leg press | lower back stays on the seat, feet high and wide, knees to 90°, no lockout |
| ex_squat | a barbell back squat | bar on the upper back, chest up, sits down between the heels to parallel |
| ex_rdl | a barbell Romanian deadlift | soft knees, hips push back, bar slides down the thighs, flat back, stops at mid-shin |
| ex_rdl_db | a dumbbell Romanian deadlift | dumbbells in front of the thighs, hips back, flat back, hamstring stretch, glutes squeeze to stand |
| ex_hip_thrust | a barbell hip thrust from a bench | upper back on the bench, chin tucked, shins vertical at the top, 1-second squeeze |
| ex_bulgarian | a dumbbell Bulgarian split squat | rear foot on a bench, slight forward lean, front knee over the foot |
| ex_lat_pulldown | a wide-grip lat pulldown | slight lean back, elbows pulled down to the ribs, full stretch at the top |
| ex_cable_row | a seated cable row with a V handle | tall torso, pulls to the belly button, shoulder blades squeeze |
| ex_lateral_raise | dumbbell lateral raises | slight forward lean, elbows lead, arms to shoulder height only |
| ex_cable_kickback | a cable glute kickback | ankle cuff, torso leaning forward, leg pushes back and slightly out |
| ex_abduction | a seated hip abduction machine | leaning slightly forward, knees push out, slow return |
| ex_ohp | a standing barbell overhead press | ribs down, glutes tight, bar travels close to the face |
| ex_bench | a barbell bench press | shoulder blades pinched, bar to the lower chest, feet planted |
| ex_plank | a forearm plank | straight line from head to heels, belly braced, glutes squeezed |

For any other exercise, take the name and the first instruction sentence from
`lib/data/exercise_catalog.dart` / `lib/data/seed_data.dart`.

## Delivery

* Export H.264 MP4, 1080×1350, 6–10 s, seamless loop, no audio.
* Name it `<exercise id>.mp4`, put it in `assets/technique/`, rebuild.
* One clip per movement pattern is enough: variants that reuse a demo
  (`demoAs`) pick up the same clip automatically.
