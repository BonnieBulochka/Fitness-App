# Technique videos – AI video prompts

Two clips per movement: an **athlete** with the working muscles lit up in red (helpers in orange), and **Bonnie** doing the same exercise. The app plays them in the technique viewer, chosen by the "Mannequin / Bonnie" switch, and falls back to the 3D demonstrator while a clip is missing.

90 movements cover all 118 exercises in the library (variants such as dumbbell versions reuse the clip of their main movement).

## How to produce them

1. Use a text-to-video or image-to-video model (for example Veo, Kling, Runway or Sora).
2. **Athlete:** paste the athlete prompt as it is. For a consistent look across all clips, generate one still of the grey athlete first and give it as the reference image every time.
3. **Bonnie:** give a few real photos of Bonnie (or the app icon) as the reference image, so it is really her, then paste the Bonnie prompt.
4. Add the negative prompt if the tool has a field for it.
5. Check the clip: correct technique, red on the right muscles, no extra limbs, smooth loop. Regenerate anything that looks wrong; technique errors teach users bad habits.
6. Export H.264 MP4, 1080×1350 (4:5), 6–10 s, no audio. Name it exactly as listed (`<id>_athlete.mp4`, `<id>_bonnie.mp4`), put it in `assets/technique/` and rebuild the app.

**Negative prompt, athlete:** cartoon, low-poly, extra or missing limbs, twisted joints, wrong equipment, rounded back, knees caving in, bouncing, red on the wrong muscles, blood, gore, skinless horror look, face details, text, labels, watermark, logo.

**Negative prompt, Bonnie:** extra limbs, human hands or face, distorted paws, wrong equipment, rounded back, bouncing, other animals, people, text, watermark, logo.

## Colours

| What | Colour |
|---|---|
| Working muscles | red #E0362C |
| Helping muscles | orange #F08A4B |
| Athlete background | deep plum #16121C with magenta rim light #E84A9A |

## Arms

### Bench dip

Files: `ex_dips_athlete.mp4`, `ex_dips_bonnie.mp4` · Equipment: Bodyweight

Working (red): Triceps, Chest · Helping (orange): Front delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Bench dip" with perfect technique: Hands on a bench behind you, lower until the elbows are 90°, press up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps) and chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Bench dip" with perfect technique: Hands on a bench behind you, lower until the elbows are 90°, press up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps) and chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Biceps bar curl (barbell)

Files: `ex_barbell_curl_athlete.mp4`, `ex_barbell_curl_bonnie.mp4` · Equipment: Barbell

Working (red): Biceps · Helping (orange): Forearms

Also used for: EZ-bar curl

Set-up notes for the reviewer: Narrow grip: more long head. Wide grip: more short head. EZ bar is easier on the wrists.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Biceps bar curl (barbell)" with perfect technique: Shoulder-width underhand grip, elbows by the sides. Curl without swinging, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the upper arms (biceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Biceps bar curl (barbell)" with perfect technique: Shoulder-width underhand grip, elbows by the sides. Curl without swinging, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the upper arms (biceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Biceps curl

Files: `ex_curl_athlete.mp4`, `ex_curl_bonnie.mp4` · Equipment: Dumbbells

Working (red): Biceps · Helping (orange): Forearms

Also used for: Hammer curl, Cable biceps curl

Set-up notes for the reviewer: Palms up (supinated): biceps. Neutral (hammer): more brachialis and forearm. Elbows slightly behind the body (incline curl): more long head stretch.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbells, realistic gym equipment. The figure performs the exercise "Biceps curl" with perfect technique: Elbows by your sides, curl the weights up and lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the upper arms (biceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbells, realistic gym equipment scaled to her size. She performs the exercise "Biceps curl" with perfect technique: Elbows by your sides, curl the weights up and lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the upper arms (biceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Overhead triceps extension

Files: `ex_overhead_triceps_athlete.mp4`, `ex_overhead_triceps_bonnie.mp4` · Equipment: Cable

Working (red): Triceps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Overhead triceps extension" with perfect technique: Facing away from the cable, elbows by the head, straighten the arms overhead. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Overhead triceps extension" with perfect technique: Facing away from the cable, elbows by the head, straighten the arms overhead. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Skull crusher

Files: `ex_skull_crusher_athlete.mp4`, `ex_skull_crusher_bonnie.mp4` · Equipment: Barbell

Working (red): Triceps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Skull crusher" with perfect technique: Lying on a bench, lower the bar towards the forehead by bending the elbows only. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Skull crusher" with perfect technique: Lying on a bench, lower the bar towards the forehead by bending the elbows only. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Triceps kickback

Files: `ex_kickback_triceps_athlete.mp4`, `ex_kickback_triceps_bonnie.mp4` · Equipment: Dumbbell

Working (red): Triceps · Helping (orange): Rear delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Triceps kickback" with perfect technique: Hinge forward, upper arm by the side, straighten the elbow, squeeze. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Triceps kickback" with perfect technique: Hinge forward, upper arm by the side, straighten the elbow, squeeze. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Triceps rope pushdown

Files: `ex_triceps_athlete.mp4`, `ex_triceps_bonnie.mp4` · Equipment: Cable

Working (red): Triceps

Set-up notes for the reviewer: Rope and spread at the bottom: more lateral head. Overhead extension: more long head (the back of the arm).

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Triceps rope pushdown" with perfect technique: Elbows fixed at your sides, push the rope down and spread it at the bottom. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Triceps rope pushdown" with perfect technique: Elbows fixed at your sides, push the rope down and spread it at the bottom. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Back

### Back extension (hyperextension)

Files: `ex_back_ext_athlete.mp4`, `ex_back_ext_bonnie.mp4` · Equipment: Bodyweight

Working (red): Lower back, Glutes · Helping (orange): Hamstrings

Set-up notes for the reviewer: Round the upper back and turn the toes out: more glutes. Neutral spine: more lower back (erectors) and hamstrings.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Back extension (hyperextension)" with perfect technique: Hips on the pad, hinge down with a neutral spine and come up until the body is in a straight line. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: two columns along the lower spine (spinal erectors) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Back extension (hyperextension)" with perfect technique: Hips on the pad, hinge down with a neutral spine and come up until the body is in a straight line. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: two columns along the lower spine (spinal erectors) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Barbell bent-over row

Files: `ex_barbell_row_athlete.mp4`, `ex_barbell_row_bonnie.mp4` · Equipment: Barbell

Working (red): Lats, Upper back · Helping (orange): Rear delts, Biceps, Lower back

Also used for: T-bar row

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Barbell bent-over row" with perfect technique: Hinge to about 45°, flat back, pull the bar to the belly button. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids), front of the upper arms (biceps) and two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Barbell bent-over row" with perfect technique: Hinge to about 45°, flat back, pull the bar to the belly button. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids), front of the upper arms (biceps) and two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Dumbbell pullover

Files: `ex_pullover_athlete.mp4`, `ex_pullover_bonnie.mp4` · Equipment: Dumbbell

Working (red): Lats, Chest · Helping (orange): Triceps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Dumbbell pullover" with perfect technique: Lying across a bench, lower the dumbbell behind the head with soft elbows, pull back over the chest. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Dumbbell pullover" with perfect technique: Lying across a bench, lower the dumbbell behind the head with soft elbows, pull back over the chest. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Dumbbell row

Files: `ex_row_athlete.mp4`, `ex_row_bonnie.mp4` · Equipment: Dumbbell

Working (red): Lats, Upper back · Helping (orange): Rear delts, Biceps

Also used for: One-arm dumbbell row

Set-up notes for the reviewer: Pull towards the hip with elbows close: more lats. Pull towards the lower chest with elbows out: more upper back and rear delts.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Dumbbell row" with perfect technique: One hand on a bench, pull the dumbbell towards the hip, keep the back flat. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Dumbbell row" with perfect technique: One hand on a bench, pull the dumbbell towards the hip, keep the back flat. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Dumbbell shrug

Files: `ex_shrug_athlete.mp4`, `ex_shrug_bonnie.mp4` · Equipment: Dumbbell

Working (red): Traps · Helping (orange): Forearms

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Dumbbell shrug" with perfect technique: Lift the shoulders straight up towards the ears, hold 1 s, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Dumbbell shrug" with perfect technique: Lift the shoulders straight up towards the ears, hold 1 s, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### High row machine

Files: `ex_high_row_athlete.mp4`, `ex_high_row_bonnie.mp4` · Equipment: Machine

Working (red): Upper back, Lats · Helping (orange): Rear delts, Biceps

Set-up notes for the reviewer: Neutral handles: more lats. Wide overhand: more upper back.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "High row machine" with perfect technique: Sit with the thighs under the pad. Pull the handles down and back towards the shoulders, elbows down and back, squeeze the shoulder blades, return slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps) and wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "High row machine" with perfect technique: Sit with the thighs under the pad. Pull the handles down and back towards the shoulders, elbows down and back, squeeze the shoulder blades, return slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps) and wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Lat pulldown

Files: `ex_lat_pulldown_athlete.mp4`, `ex_lat_pulldown_bonnie.mp4` · Equipment: Cable

Working (red): Lats · Helping (orange): Biceps, Upper back

Also used for: Close-grip lat pulldown, Single-arm cable pulldown

Set-up notes for the reviewer: Wide overhand grip: more lats width (the V-taper). Narrow or underhand grip: more lower lats and biceps. Lean back only slightly (10–20°); pull the elbows down to the ribs, not behind you.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Lat pulldown" with perfect technique: Pull the bar to the upper chest, elbows down and back, control the way up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the upper arms (biceps) and middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Lat pulldown" with perfect technique: Pull the bar to the upper chest, elbows down and back, control the way up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the upper arms (biceps) and middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Pull-up

Files: `ex_pullup_athlete.mp4`, `ex_pullup_bonnie.mp4` · Equipment: Bodyweight

Working (red): Lats · Helping (orange): Biceps, Upper back, Forearms

Also used for: Assisted pull-up (machine)

Set-up notes for the reviewer: Use a band or the assisted machine until you can do 5 clean reps.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Pull-up" with perfect technique: Hang with straight arms, pull the chest towards the bar by driving the elbows down. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the upper arms (biceps), middle of the upper back between the shoulder blades (rhomboids and mid traps) and forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Pull-up" with perfect technique: Hang with straight arms, pull the chest towards the bar by driving the elbows down. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the upper arms (biceps), middle of the upper back between the shoulder blades (rhomboids and mid traps) and forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Seated cable row

Files: `ex_cable_row_athlete.mp4`, `ex_cable_row_bonnie.mp4` · Equipment: Cable

Working (red): Lats, Upper back · Helping (orange): Rear delts, Biceps

Set-up notes for the reviewer: Narrow (V) handle to the belly button: more lats. Wide bar to the lower chest, elbows out: more upper back and rear delts. Let the shoulders reach forward at the start for a full stretch, keep the torso still.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Seated cable row" with perfect technique: Chest up, pull the handle to the lower ribs leading with the elbows, squeeze the shoulder blades, stretch forward under control. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Seated cable row" with perfect technique: Chest up, pull the handle to the lower ribs leading with the elbows, squeeze the shoulder blades, stretch forward under control. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Seated row machine

Files: `ex_seated_row_machine_athlete.mp4`, `ex_seated_row_machine_bonnie.mp4` · Equipment: Machine

Working (red): Upper back, Lats · Helping (orange): Rear delts, Biceps

Also used for: Chest-supported row

Set-up notes for the reviewer: Elbows close: more lats. Elbows out: more upper back and rear delts.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Seated row machine" with perfect technique: Chest against the pad, reach forward. Pull the handles to the lower ribs, elbows back, squeeze the shoulder blades together, return slowly without leaving the pad. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps) and wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Seated row machine" with perfect technique: Chest against the pad, reach forward. Pull the handles to the lower ribs, elbows back, squeeze the shoulder blades together, return slowly without leaving the pad. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps) and wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids) and front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Straight-arm pulldown

Files: `ex_straight_arm_athlete.mp4`, `ex_straight_arm_bonnie.mp4` · Equipment: Cable

Working (red): Lats · Helping (orange): Triceps

Set-up notes for the reviewer: Rope and a slight hip hinge: longer range for the lats. Keep the elbows soft but fixed – the arms are only levers.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Straight-arm pulldown" with perfect technique: Arms almost straight, hinge slightly and sweep the bar to the thighs using the lats. No elbow bend. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Straight-arm pulldown" with perfect technique: Arms almost straight, hinge slightly and sweep the bar to the thighs using the lats. No elbow bend. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Cardio

### Burpee

Files: `ex_burpee_athlete.mp4`, `ex_burpee_bonnie.mp4` · Equipment: Bodyweight

Working (red): Quads, Chest · Helping (orange): Glutes, Triceps, Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Burpee" with perfect technique: Squat, hands down, jump the feet back, jump them in and jump up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: buttocks (gluteus maximus), back of the upper arms (triceps) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Burpee" with perfect technique: Squat, hands down, jump the feet back, jump them in and jump up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: buttocks (gluteus maximus), back of the upper arms (triceps) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Jump rope

Files: `ex_jump_rope_athlete.mp4`, `ex_jump_rope_bonnie.mp4` · Equipment: Rope

Working (red): Calves · Helping (orange): Quads, Forearms

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: rope, realistic gym equipment. The figure performs the exercise "Jump rope" with perfect technique: Light, quick jumps on the balls of your feet, turning the rope with the wrists. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: calves on the back of the lower legs, highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the thighs (quadriceps) and forearms, in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: rope, realistic gym equipment scaled to her size. She performs the exercise "Jump rope" with perfect technique: Light, quick jumps on the balls of your feet, turning the rope with the wrists. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: calves on the back of the lower legs, highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the thighs (quadriceps) and forearms, in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Jumping jacks

Files: `ex_jumping_jack_athlete.mp4`, `ex_jumping_jack_bonnie.mp4` · Equipment: Bodyweight

Working (red): Calves, Side delts · Helping (orange): Outer glutes

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Jumping jacks" with perfect technique: Jump the feet wide while raising the arms overhead, jump back. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: calves on the back of the lower legs and outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: upper outer hips just below the waistband (gluteus medius), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Jumping jacks" with perfect technique: Jump the feet wide while raising the arms overhead, jump back. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: calves on the back of the lower legs and outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: upper outer hips just below the waistband (gluteus medius), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Mountain climbers

Files: `ex_mountain_climber_athlete.mp4`, `ex_mountain_climber_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs · Helping (orange): Quads, Front delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Mountain climbers" with perfect technique: Plank position, drive the knees to the chest one after the other. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the thighs (quadriceps) and front of the shoulders (front deltoids), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Mountain climbers" with perfect technique: Plank position, drive the knees to the chest one after the other. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the thighs (quadriceps) and front of the shoulders (front deltoids), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Chest

### Bench press

Files: `ex_bench_athlete.mp4`, `ex_bench_bonnie.mp4` · Equipment: Barbell

Working (red): Chest · Helping (orange): Front delts, Triceps

Also used for: Dumbbell bench press

Set-up notes for the reviewer: Wider grip: more chest. Narrow grip: more triceps. Shoulder blades squeezed together and down to protect the shoulders.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Bench press" with perfect technique: Shoulder blades squeezed, lower the bar to mid-chest, press up over the shoulders. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids) and back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Bench press" with perfect technique: Shoulder blades squeezed, lower the bar to mid-chest, press up over the shoulders. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids) and back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Cable fly

Files: `ex_cable_fly_athlete.mp4`, `ex_cable_fly_bonnie.mp4` · Equipment: Cable

Working (red): Chest · Helping (orange): Front delts

Set-up notes for the reviewer: High to low: lower chest. Low to high: upper chest.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Cable fly" with perfect technique: Step forward, arms wide, hug the handles together in front of the chest. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Cable fly" with perfect technique: Step forward, arms wide, hug the handles together in front of the chest. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Chest press (machine)

Files: `ex_chest_press_machine_athlete.mp4`, `ex_chest_press_machine_bonnie.mp4` · Equipment: Machine

Working (red): Chest · Helping (orange): Front delts, Triceps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Chest press (machine)" with perfect technique: Handles at mid-chest height, press forward, return slowly to a stretch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids) and back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Chest press (machine)" with perfect technique: Handles at mid-chest height, press forward, return slowly to a stretch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids) and back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Incline dumbbell press

Files: `ex_incline_db_press_athlete.mp4`, `ex_incline_db_press_bonnie.mp4` · Equipment: Dumbbell

Working (red): Chest, Front delts · Helping (orange): Triceps

Set-up notes for the reviewer: 30° incline: more upper chest. Higher than 45° turns it into a shoulder press.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Incline dumbbell press" with perfect technique: Bench at 30°. Lower to the upper chest, press up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles) and front of the shoulders (front deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Incline dumbbell press" with perfect technique: Bench at 30°. Lower to the upper chest, press up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles) and front of the shoulders (front deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Knee push-up

Files: `ex_knee_pushup_athlete.mp4`, `ex_knee_pushup_bonnie.mp4` · Equipment: Bodyweight

Working (red): Chest, Triceps · Helping (orange): Front delts, Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Knee push-up" with perfect technique: Knees on the floor, straight line from knees to head, lower the chest to the floor. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles) and back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Knee push-up" with perfect technique: Knees on the floor, straight line from knees to head, lower the chest to the floor. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles) and back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Pec deck / machine fly

Files: `ex_pec_deck_athlete.mp4`, `ex_pec_deck_bonnie.mp4` · Equipment: Machine

Working (red): Chest · Helping (orange): Front delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Pec deck / machine fly" with perfect technique: Slight bend in the elbows, bring the handles together in front of the chest, open slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Pec deck / machine fly" with perfect technique: Slight bend in the elbows, bring the handles together in front of the chest, open slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Push-up

Files: `ex_pushup_athlete.mp4`, `ex_pushup_bonnie.mp4` · Equipment: Bodyweight

Working (red): Chest, Triceps · Helping (orange): Front delts, Abs

Set-up notes for the reviewer: Hands wider than shoulders: more chest. Hands under the shoulders, elbows tucked: more triceps. Hands on a bench to make it easier, feet on a bench to make it harder.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Push-up" with perfect technique: Hands under shoulders, body in a straight line. Lower the chest to the floor and press back up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles) and back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the shoulders (front deltoids) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Push-up" with perfect technique: Hands under shoulders, body in a straight line. Lower the chest to the floor and press back up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: chest (pectoral muscles) and back of the upper arms (triceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the shoulders (front deltoids) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Core

### Bird dog

Files: `ex_bird_dog_athlete.mp4`, `ex_bird_dog_bonnie.mp4` · Equipment: Bodyweight

Working (red): Lower back, Glutes · Helping (orange): Abs, Rear delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Bird dog" with perfect technique: On all fours, reach the opposite arm and leg long without rotating the hips. Pause, switch sides. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: two columns along the lower spine (spinal erectors) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the belly (rectus abdominis, the six-pack) and back of the shoulders (rear deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Bird dog" with perfect technique: On all fours, reach the opposite arm and leg long without rotating the hips. Pause, switch sides. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: two columns along the lower spine (spinal erectors) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the belly (rectus abdominis, the six-pack) and back of the shoulders (rear deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Cable crunch

Files: `ex_cable_crunch_athlete.mp4`, `ex_cable_crunch_bonnie.mp4` · Equipment: Cable

Working (red): Abs · Helping (orange): Obliques

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Cable crunch" with perfect technique: Kneel, rope by the head, crunch the ribs down towards the hips – the hips stay still. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: sides of the waist (obliques), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Cable crunch" with perfect technique: Kneel, rope by the head, crunch the ribs down towards the hips – the hips stay still. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: sides of the waist (obliques), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Copenhagen plank

Files: `ex_copenhagen_athlete.mp4`, `ex_copenhagen_bonnie.mp4` · Equipment: Bench

Working (red): Inner thighs, Obliques · Helping (orange): Abs

Set-up notes for the reviewer: Knee on the bench: easier. Ankle on the bench: harder. Bottom leg resting: easier.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: bench, realistic gym equipment. The figure performs the exercise "Copenhagen plank" with perfect technique: Side plank on the forearm with the top leg on a bench (inner ankle or knee on it). Lift the hips into a straight line and raise the bottom leg to meet the bench once, then hold that position for the whole set. Lower only at the end. Trains the adductors and obliques. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: inner thighs (adductors) and sides of the waist (obliques), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: bench, realistic gym equipment scaled to her size. She performs the exercise "Copenhagen plank" with perfect technique: Side plank on the forearm with the top leg on a bench (inner ankle or knee on it). Lift the hips into a straight line and raise the bottom leg to meet the bench once, then hold that position for the whole set. Lower only at the end. Trains the adductors and obliques. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: inner thighs (adductors) and sides of the waist (obliques), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Crunch

Files: `ex_crunch_athlete.mp4`, `ex_crunch_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Crunch" with perfect technique: Lower back on the floor, curl the ribs towards the hips, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Crunch" with perfect technique: Lower back on the floor, curl the ribs towards the hips, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Crunch on ball (stability ball)

Files: `ex_ball_crunch_athlete.mp4`, `ex_ball_crunch_bonnie.mp4` · Equipment: Stability ball

Working (red): Abs · Helping (orange): Obliques

Set-up notes for the reviewer: Feet wider: more stable. Feet together: harder balance, more obliques.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: stability ball, realistic gym equipment. The figure performs the exercise "Crunch on ball (stability ball)" with perfect technique: Sit on the ball and walk the feet forward until the lower back rests on it. Let the back extend over the ball, then curl the ribs towards the hips. The ball allows a longer range than a floor crunch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: sides of the waist (obliques), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: stability ball, realistic gym equipment scaled to her size. She performs the exercise "Crunch on ball (stability ball)" with perfect technique: Sit on the ball and walk the feet forward until the lower back rests on it. Let the back extend over the ball, then curl the ribs towards the hips. The ball allows a longer range than a floor crunch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: sides of the waist (obliques), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Dead bug

Files: `ex_dead_bug_athlete.mp4`, `ex_dead_bug_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs · Helping (orange): Obliques

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Dead bug" with perfect technique: On your back, arms up, knees at 90°. Lower the opposite arm and leg while keeping the lower back down. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: sides of the waist (obliques), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Dead bug" with perfect technique: On your back, arms up, knees at 90°. Lower the opposite arm and leg while keeping the lower back down. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: sides of the waist (obliques), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hanging knee raise

Files: `ex_hanging_knee_raise_athlete.mp4`, `ex_hanging_knee_raise_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs · Helping (orange): Forearms

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Hanging knee raise" with perfect technique: Hang from a bar, curl the knees up to the chest by tilting the pelvis, lower without swinging. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Hanging knee raise" with perfect technique: Hang from a bar, curl the knees up to the chest by tilting the pelvis, lower without swinging. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hanging leg raise

Files: `ex_hanging_leg_raise_athlete.mp4`, `ex_hanging_leg_raise_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs · Helping (orange): Forearms, Lats

Set-up notes for the reviewer: Bent knees (knee raise): easier, start here. Straight legs to 90°: harder, more lower abs and hip flexors. Toes to the bar: hardest, needs a strong grip and lats.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Hanging leg raise" with perfect technique: Hang from a bar, shoulders active. Keep the legs straight and raise them to hip height (or higher) by tilting the pelvis, then lower slowly without swinging. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: forearms and wide muscles down the sides of the back under the armpits (latissimus dorsi), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Hanging leg raise" with perfect technique: Hang from a bar, shoulders active. Keep the legs straight and raise them to hip height (or higher) by tilting the pelvis, then lower slowly without swinging. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: forearms and wide muscles down the sides of the back under the armpits (latissimus dorsi), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hollow body hold

Files: `ex_hollow_hold_athlete.mp4`, `ex_hollow_hold_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Hollow body hold" with perfect technique: Lower back pressed into the floor, arms and legs extended just off the floor. Hold. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Hollow body hold" with perfect technique: Lower back pressed into the floor, arms and legs extended just off the floor. Hold. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Leg raise on bench

Files: `ex_bench_leg_raise_athlete.mp4`, `ex_bench_leg_raise_bonnie.mp4` · Equipment: Bench

Working (red): Abs

Set-up notes for the reviewer: Lift the hips off the bench at the top: more lower abs. Bent knees: easier on the lower back.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: bench, realistic gym equipment. The figure performs the exercise "Leg raise on bench" with perfect technique: Lie on a flat bench and hold its edge behind your head. Lower back pressed into the bench, raise straight legs to vertical, then lower slowly until just above bench height. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: bench, realistic gym equipment scaled to her size. She performs the exercise "Leg raise on bench" with perfect technique: Lie on a flat bench and hold its edge behind your head. Lower back pressed into the bench, raise straight legs to vertical, then lower slowly until just above bench height. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Pallof press

Files: `ex_pallof_athlete.mp4`, `ex_pallof_bonnie.mp4` · Equipment: Cable

Working (red): Obliques, Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Pallof press" with perfect technique: Side-on to the cable, press the handle straight out and resist the twist. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: sides of the waist (obliques) and front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Pallof press" with perfect technique: Side-on to the cable, press the handle straight out and resist the twist. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: sides of the waist (obliques) and front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Plank

Files: `ex_plank_athlete.mp4`, `ex_plank_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs · Helping (orange): Obliques, Front delts, Glutes

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Plank" with perfect technique: Forearms under shoulders, body in a straight line. Brace the core and hold. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: sides of the waist (obliques), front of the shoulders (front deltoids) and buttocks (gluteus maximus), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Plank" with perfect technique: Forearms under shoulders, body in a straight line. Brace the core and hold. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: sides of the waist (obliques), front of the shoulders (front deltoids) and buttocks (gluteus maximus), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Reverse crunch

Files: `ex_reverse_crunch_athlete.mp4`, `ex_reverse_crunch_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Reverse crunch" with perfect technique: Lying on your back, knees bent, roll the hips off the floor towards the chest. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Reverse crunch" with perfect technique: Lying on your back, knees bent, roll the hips off the floor towards the chest. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Russian twist

Files: `ex_russian_twist_athlete.mp4`, `ex_russian_twist_bonnie.mp4` · Equipment: Bodyweight

Working (red): Obliques · Helping (orange): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Russian twist" with perfect technique: Seated, lean back slightly, rotate the ribs side to side. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: sides of the waist (obliques), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Russian twist" with perfect technique: Seated, lean back slightly, rotate the ribs side to side. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: sides of the waist (obliques), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Side plank

Files: `ex_side_plank_athlete.mp4`, `ex_side_plank_bonnie.mp4` · Equipment: Bodyweight

Working (red): Obliques · Helping (orange): Outer glutes, Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Side plank" with perfect technique: Elbow under the shoulder, body in a straight line, hips high. Switch sides halfway. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: sides of the waist (obliques), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: upper outer hips just below the waistband (gluteus medius) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Side plank" with perfect technique: Elbow under the shoulder, body in a straight line, hips high. Switch sides halfway. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: sides of the waist (obliques), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: upper outer hips just below the waistband (gluteus medius) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Stomach vacuum

Files: `ex_vacuum_athlete.mp4`, `ex_vacuum_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Stomach vacuum" with perfect technique: Exhale fully, draw the belly button in towards the spine and hold. Trains the deep core for a smaller waist. It holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The glow stays steady and strong for the whole hold. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Stomach vacuum" with perfect technique: Exhale fully, draw the belly button in towards the spine and hold. Trains the deep core for a smaller waist. She holds the position steadily for the whole clip, breathing calmly, body perfectly still. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The glow stays steady and strong for the whole hold. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Toes to bar

Files: `ex_toes_to_bar_athlete.mp4`, `ex_toes_to_bar_bonnie.mp4` · Equipment: Bodyweight

Working (red): Abs · Helping (orange): Lats, Forearms

Set-up notes for the reviewer: Bend the knees on the way up if you cannot reach yet. Strict (no swing): more abs. Kipping: more reps, more shoulder load.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Toes to bar" with perfect technique: Hang from a bar, press the bar down with straight arms (lats on), curl the pelvis and lift straight legs until the toes touch the bar. Lower under control and stop the swing before the next rep. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Toes to bar" with perfect technique: Hang from a bar, press the bar down with straight arms (lats on), curl the pelvis and lift straight legs until the toes touch the bar. Lower under control and stop the swing before the next rep. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the belly (rectus abdominis, the six-pack), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: wide muscles down the sides of the back under the armpits (latissimus dorsi) and forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Glutes

### Banded lateral walk

Files: `ex_banded_walk_athlete.mp4`, `ex_banded_walk_bonnie.mp4` · Equipment: Band

Working (red): Outer glutes, Glutes · Helping (orange): Quads

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: band, realistic gym equipment. The figure performs the exercise "Banded lateral walk" with perfect technique: Band above the knees or at the ankles, half squat, step sideways keeping tension. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the thighs (quadriceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: band, realistic gym equipment scaled to her size. She performs the exercise "Banded lateral walk" with perfect technique: Band above the knees or at the ankles, half squat, step sideways keeping tension. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the thighs (quadriceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Bulgarian split squat

Files: `ex_bulgarian_athlete.mp4`, `ex_bulgarian_bonnie.mp4` · Equipment: Dumbbells

Working (red): Glutes, Quads · Helping (orange): Inner thighs, Hamstrings

Set-up notes for the reviewer: Front foot further away and torso leaning forward: more glutes. Front foot closer and torso upright: more quads. Back foot on its laces, not the toes, for balance.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbells, realistic gym equipment. The figure performs the exercise "Bulgarian split squat" with perfect technique: Rear foot on a bench, lean the torso slightly forward and sink straight down. Drive through the front heel. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: inner thighs (adductors) and back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbells, realistic gym equipment scaled to her size. She performs the exercise "Bulgarian split squat" with perfect technique: Rear foot on a bench, lean the torso slightly forward and sink straight down. Drive through the front heel. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: inner thighs (adductors) and back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Cable glute kickback

Files: `ex_cable_kickback_athlete.mp4`, `ex_cable_kickback_bonnie.mp4` · Equipment: Cable

Working (red): Glutes · Helping (orange): Hamstrings

Also used for: Glute kickback (machine)

Set-up notes for the reviewer: Kick back and slightly out (diagonal): more upper glutes. Lean the torso forward and keep a slight knee bend: less lower back, more glute.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Cable glute kickback" with perfect technique: Ankle strap on, slight forward lean. Kick the leg back and up without arching the lower back; squeeze at the top. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Cable glute kickback" with perfect technique: Ankle strap on, slight forward lean. Kick the leg back and up without arching the lower back; squeeze at the top. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Cable pull-through

Files: `ex_cable_pull_through_athlete.mp4`, `ex_cable_pull_through_bonnie.mp4` · Equipment: Cable

Working (red): Glutes, Hamstrings · Helping (orange): Lower back

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Cable pull-through" with perfect technique: Facing away from a low cable with a rope between the legs, hinge back, then drive the hips forward. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Cable pull-through" with perfect technique: Facing away from a low cable with a rope between the legs, hinge back, then drive the hips forward. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Donkey kick

Files: `ex_donkey_kick_athlete.mp4`, `ex_donkey_kick_bonnie.mp4` · Equipment: Bodyweight

Working (red): Glutes · Helping (orange): Hamstrings, Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Donkey kick" with perfect technique: On all fours, knee bent 90°, press the heel up to the ceiling without arching the back. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Donkey kick" with perfect technique: On all fours, knee bent 90°, press the heel up to the ceiling without arching the back. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Dumbbell step-up

Files: `ex_step_up_athlete.mp4`, `ex_step_up_bonnie.mp4` · Equipment: Dumbbells

Working (red): Glutes, Quads · Helping (orange): Hamstrings, Calves

Set-up notes for the reviewer: Higher box (knee above hip) and lean forward: more glutes. Lower box, upright torso: more quads. Drive through the whole front foot; don't push off the back leg.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbells, realistic gym equipment. The figure performs the exercise "Dumbbell step-up" with perfect technique: Whole foot on a knee-high box. Push through the heel to stand up, lower slowly; do not push off the back foot. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings) and calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbells, realistic gym equipment scaled to her size. She performs the exercise "Dumbbell step-up" with perfect technique: Whole foot on a knee-high box. Push through the heel to stand up, lower slowly; do not push off the back foot. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings) and calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Fire hydrant

Files: `ex_fire_hydrant_athlete.mp4`, `ex_fire_hydrant_bonnie.mp4` · Equipment: Band

Working (red): Outer glutes, Glutes · Helping (orange): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: band, realistic gym equipment. The figure performs the exercise "Fire hydrant" with perfect technique: On all fours, lift the bent knee out to the side, keeping the hips level. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: band, realistic gym equipment scaled to her size. She performs the exercise "Fire hydrant" with perfect technique: On all fours, lift the bent knee out to the side, keeping the hips level. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Frog pump

Files: `ex_frog_pump_athlete.mp4`, `ex_frog_pump_bonnie.mp4` · Equipment: Bodyweight

Working (red): Glutes · Helping (orange): Inner thighs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Frog pump" with perfect technique: Soles of the feet together, knees out. Bridge up squeezing the glutes hard, high reps. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: inner thighs (adductors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Frog pump" with perfect technique: Soles of the feet together, knees out. Bridge up squeezing the glutes hard, high reps. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: inner thighs (adductors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Glute bridge

Files: `ex_glute_bridge_athlete.mp4`, `ex_glute_bridge_bonnie.mp4` · Equipment: Bodyweight

Working (red): Glutes · Helping (orange): Hamstrings

Set-up notes for the reviewer: Feet close to the glutes: more quads; further away: more hamstrings. Band above the knees and push out: more glute medius.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Glute bridge" with perfect technique: Lying on your back, feet flat. Drive the hips up by squeezing the glutes, ribs down, pause one second at the top. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Glute bridge" with perfect technique: Lying on your back, feet flat. Drive the hips up by squeezing the glutes, ribs down, pause one second at the top. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hip abduction machine

Files: `ex_abduction_athlete.mp4`, `ex_abduction_bonnie.mp4` · Equipment: Machine

Working (red): Outer glutes, Glutes

Set-up notes for the reviewer: Lean the torso forward on the machine: more glute maximus (upper part). Sit upright against the pad: more glute medius.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Hip abduction machine" with perfect technique: Lean slightly forward, push the knees out against the pads, pause, control the way back. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Hip abduction machine" with perfect technique: Lean slightly forward, push the knees out against the pads, pause, control the way back. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hip thrust

Files: `ex_hip_thrust_athlete.mp4`, `ex_hip_thrust_bonnie.mp4` · Equipment: Barbell

Working (red): Glutes · Helping (orange): Hamstrings, Quads

Also used for: Hip thrust (machine), Hip thrust (Smith machine), Single-leg hip thrust, B-stance hip thrust

Set-up notes for the reviewer: Shins vertical at the top: most glute work. Feet further forward: more hamstrings. Feet closer: more quads. Toes turned out slightly and knees pushed out: more upper glutes (glute medius). Chin tucked, ribs down – the movement comes from the hips, not the lower back.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Hip thrust" with perfect technique: Upper back on a bench, bar over the hips. Drive the hips up until the body is in a straight line, squeeze the glutes. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings) and front of the thighs (quadriceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Hip thrust" with perfect technique: Upper back on a bench, bar over the hips. Drive the hips up until the body is in a straight line, squeeze the glutes. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings) and front of the thighs (quadriceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Kettlebell swing

Files: `ex_kb_swing_athlete.mp4`, `ex_kb_swing_bonnie.mp4` · Equipment: Kettlebell

Working (red): Glutes, Hamstrings · Helping (orange): Lower back, Front delts, Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: kettlebell, realistic gym equipment. The figure performs the exercise "Kettlebell swing" with perfect technique: Hinge, hike the bell back, snap the hips forward so it floats to chest height. Glutes do the work. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: two columns along the lower spine (spinal erectors), front of the shoulders (front deltoids) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: kettlebell, realistic gym equipment scaled to her size. She performs the exercise "Kettlebell swing" with perfect technique: Hinge, hike the bell back, snap the hips forward so it floats to chest height. Glutes do the work. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: two columns along the lower spine (spinal erectors), front of the shoulders (front deltoids) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Reverse hyperextension

Files: `ex_reverse_hyper_athlete.mp4`, `ex_reverse_hyper_bonnie.mp4` · Equipment: Machine

Working (red): Glutes, Hamstrings · Helping (orange): Lower back

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Reverse hyperextension" with perfect technique: Torso on the bench, legs hanging. Lift the legs to hip height by squeezing the glutes. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Reverse hyperextension" with perfect technique: Torso on the bench, legs hanging. Lift the legs to hip height by squeezing the glutes. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus) and back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Standing cable hip abduction

Files: `ex_cable_abduction_athlete.mp4`, `ex_cable_abduction_bonnie.mp4` · Equipment: Cable

Working (red): Outer glutes, Glutes

Also used for: Standing hip abduction machine (booty builder)

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Standing cable hip abduction" with perfect technique: Ankle cuff on the outer leg, lift the leg out to the side without leaning. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Standing cable hip abduction" with perfect technique: Ankle cuff on the outer leg, lift the leg out to the side without leaning. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper outer hips just below the waistband (gluteus medius) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Sumo deadlift

Files: `ex_sumo_deadlift_athlete.mp4`, `ex_sumo_deadlift_bonnie.mp4` · Equipment: Barbell

Working (red): Glutes, Inner thighs, Quads · Helping (orange): Hamstrings, Lower back, Traps, Forearms

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Sumo deadlift" with perfect technique: Wide stance, toes out, hands inside the knees. Push the knees out and stand up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), inner thighs (adductors) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings), two columns along the lower spine (spinal erectors), upper back between the neck and shoulders (trapezius) and forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Sumo deadlift" with perfect technique: Wide stance, toes out, hands inside the knees. Push the knees out and stand up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), inner thighs (adductors) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings), two columns along the lower spine (spinal erectors), upper back between the neck and shoulders (trapezius) and forearms, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Sumo squat (dumbbell)

Files: `ex_sumo_squat_athlete.mp4`, `ex_sumo_squat_bonnie.mp4` · Equipment: Dumbbell

Working (red): Inner thighs, Glutes, Quads · Helping (orange): Hamstrings

Set-up notes for the reviewer: Standing on two plates lets the weight go lower: more stretch for glutes and adductors.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Sumo squat (dumbbell)" with perfect technique: Wide stance, toes out 30–45°, hold one dumbbell between the legs. Sit down, knees follow the toes. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: inner thighs (adductors), buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Sumo squat (dumbbell)" with perfect technique: Wide stance, toes out 30–45°, hold one dumbbell between the legs. Sit down, knees follow the toes. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: inner thighs (adductors), buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Hamstrings

### Conventional deadlift

Files: `ex_deadlift_athlete.mp4`, `ex_deadlift_bonnie.mp4` · Equipment: Barbell

Working (red): Glutes, Hamstrings, Lower back · Helping (orange): Quads, Traps, Forearms, Lats

Set-up notes for the reviewer: Sumo stance (wide, toes out): more glutes and adductors, shorter range for the back.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Conventional deadlift" with perfect technique: Bar over mid-foot, hips higher than knees, chest up, lats tight. Push the floor away and stand tall; lower the bar along the legs. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), back of the thighs (hamstrings) and two columns along the lower spine (spinal erectors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the thighs (quadriceps), upper back between the neck and shoulders (trapezius), forearms and wide muscles down the sides of the back under the armpits (latissimus dorsi), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Conventional deadlift" with perfect technique: Bar over mid-foot, hips higher than knees, chest up, lats tight. Push the floor away and stand tall; lower the bar along the legs. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: buttocks (gluteus maximus), back of the thighs (hamstrings) and two columns along the lower spine (spinal erectors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the thighs (quadriceps), upper back between the neck and shoulders (trapezius), forearms and wide muscles down the sides of the back under the armpits (latissimus dorsi), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Good morning

Files: `ex_good_morning_athlete.mp4`, `ex_good_morning_bonnie.mp4` · Equipment: Barbell

Working (red): Hamstrings, Lower back · Helping (orange): Glutes

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Good morning" with perfect technique: Bar on the upper back, soft knees, hinge forward with a flat back until the hamstrings stretch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings) and two columns along the lower spine (spinal erectors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: buttocks (gluteus maximus), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Good morning" with perfect technique: Bar on the upper back, soft knees, hinge forward with a flat back until the hamstrings stretch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings) and two columns along the lower spine (spinal erectors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: buttocks (gluteus maximus), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Lying leg curl

Files: `ex_lying_leg_curl_athlete.mp4`, `ex_lying_leg_curl_bonnie.mp4` · Equipment: Machine

Working (red): Hamstrings · Helping (orange): Calves

Set-up notes for the reviewer: Toes pointed (plantar flexed): more hamstrings, less calves. Toes turned out: more outer hamstring (biceps femoris); in: more inner hamstrings.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Lying leg curl" with perfect technique: Hips pressed into the pad. Curl the heels to the glutes, lower slowly for 3 s. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Lying leg curl" with perfect technique: Hips pressed into the pad. Curl the heels to the glutes, lower slowly for 3 s. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Nordic hamstring curl

Files: `ex_nordic_athlete.mp4`, `ex_nordic_bonnie.mp4` · Equipment: Bodyweight

Working (red): Hamstrings · Helping (orange): Glutes, Calves

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Nordic hamstring curl" with perfect technique: Kneel with the ankles anchored. Lower the body forward as slowly as possible, catch with the hands. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: buttocks (gluteus maximus) and calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Nordic hamstring curl" with perfect technique: Kneel with the ankles anchored. Lower the body forward as slowly as possible, catch with the hands. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: buttocks (gluteus maximus) and calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Romanian deadlift (barbell)

Files: `ex_rdl_athlete.mp4`, `ex_rdl_bonnie.mp4` · Equipment: Barbell

Working (red): Hamstrings, Glutes · Helping (orange): Lower back, Forearms, Upper back

Also used for: Romanian deadlift (dumbbells), Romanian deadlift (Smith machine)

Set-up notes for the reviewer: Hip-width stance, soft knees, bar close to the legs: hamstrings and glutes. Slightly more knee bend and pushing the hips far back: more glutes. Straighter legs, stop when the back wants to round: more hamstring stretch. Lower only as far as your back stays flat – usually mid-shin.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Romanian deadlift (barbell)" with perfect technique: Soft knees, hinge at the hips with a flat back until you feel the hamstrings stretch, then stand tall. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: two columns along the lower spine (spinal erectors), forearms and middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Romanian deadlift (barbell)" with perfect technique: Soft knees, hinge at the hips with a flat back until you feel the hamstrings stretch, then stand tall. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: two columns along the lower spine (spinal erectors), forearms and middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Seated leg curl

Files: `ex_seated_leg_curl_athlete.mp4`, `ex_seated_leg_curl_bonnie.mp4` · Equipment: Machine

Working (red): Hamstrings · Helping (orange): Calves

Set-up notes for the reviewer: Seated curls train the hamstrings in a longer position than lying curls – great for growth.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Seated leg curl" with perfect technique: Lean the torso forward slightly for a bigger stretch. Curl, squeeze, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Seated leg curl" with perfect technique: Lean the torso forward slightly for a bigger stretch. Curl, squeeze, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: calves on the back of the lower legs, in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Single-leg Romanian deadlift

Files: `ex_sl_rdl_athlete.mp4`, `ex_sl_rdl_bonnie.mp4` · Equipment: Dumbbell

Working (red): Hamstrings, Glutes · Helping (orange): Outer glutes, Lower back

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Single-leg Romanian deadlift" with perfect technique: Weight in the opposite hand, hinge on one leg with hips square until you feel a deep hamstring stretch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: upper outer hips just below the waistband (gluteus medius) and two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Single-leg Romanian deadlift" with perfect technique: Weight in the opposite hand, hinge on one leg with hips square until you feel a deep hamstring stretch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the thighs (hamstrings) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: upper outer hips just below the waistband (gluteus medius) and two columns along the lower spine (spinal erectors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Legs

### Barbell back squat

Files: `ex_squat_athlete.mp4`, `ex_squat_bonnie.mp4` · Equipment: Barbell

Working (red): Quads, Glutes · Helping (orange): Inner thighs, Lower back, Abs

Also used for: Smith machine squat

Set-up notes for the reviewer: Feet shoulder-width, toes out 15–30°: balanced quads and glutes. Wider stance, toes out 30–45°: more glutes and inner thighs (adductors). Narrow stance, more upright torso: more quads. Below parallel (if mobility allows): more glute and adductor work than a half squat.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: barbell, realistic gym equipment. The figure performs the exercise "Barbell back squat" with perfect technique: Bar on upper back, feet shoulder-width. Sit down and back until thighs are parallel, then drive up through the heels. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: inner thighs (adductors), two columns along the lower spine (spinal erectors) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: barbell, realistic gym equipment scaled to her size. She performs the exercise "Barbell back squat" with perfect technique: Bar on upper back, feet shoulder-width. Sit down and back until thighs are parallel, then drive up through the heels. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: inner thighs (adductors), two columns along the lower spine (spinal erectors) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Goblet squat

Files: `ex_goblet_squat_athlete.mp4`, `ex_goblet_squat_bonnie.mp4` · Equipment: Dumbbell

Working (red): Quads, Glutes · Helping (orange): Inner thighs, Abs, Upper back

Also used for: Barbell front squat

Set-up notes for the reviewer: Elbows inside the knees at the bottom keeps the chest up and the knees out. Heels raised on a plate: more quads. Wide sumo stance: more glutes and adductors.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Goblet squat" with perfect technique: Hold a dumbbell at your chest, elbows inside the knees at the bottom. Keep the chest up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: inner thighs (adductors), front of the belly (rectus abdominis, the six-pack) and middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Goblet squat" with perfect technique: Hold a dumbbell at your chest, elbows inside the knees at the bottom. Keep the chest up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: inner thighs (adductors), front of the belly (rectus abdominis, the six-pack) and middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hack squat (machine)

Files: `ex_hack_squat_athlete.mp4`, `ex_hack_squat_bonnie.mp4` · Equipment: Machine

Working (red): Quads, Glutes · Helping (orange): Inner thighs

Set-up notes for the reviewer: Feet turned out about 45°, wider stance: more glutes and adductors. Feet parallel, hip-width: more quads. Feet high on the platform: more glutes and hamstrings. Feet low: more quads (knees travel forward). Narrow stance, feet low: maximum quad (outer thigh "sweep").

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Hack squat (machine)" with perfect technique: Back and hips flat on the pad, shoulders under the pads. Unlock, lower until the thighs are at least parallel to the platform, then press through the whole foot without locking the knees. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: inner thighs (adductors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Hack squat (machine)" with perfect technique: Back and hips flat on the pad, shoulders under the pads. Unlock, lower until the thighs are at least parallel to the platform, then press through the whole foot without locking the knees. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: inner thighs (adductors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Hip adduction machine

Files: `ex_adduction_athlete.mp4`, `ex_adduction_bonnie.mp4` · Equipment: Machine

Working (red): Inner thighs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Hip adduction machine" with perfect technique: Start with the legs wide, squeeze them together, return slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: inner thighs (adductors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Hip adduction machine" with perfect technique: Start with the legs wide, squeeze them together, return slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: inner thighs (adductors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Lateral lunge

Files: `ex_lateral_lunge_athlete.mp4`, `ex_lateral_lunge_bonnie.mp4` · Equipment: Bodyweight

Working (red): Inner thighs, Glutes, Quads · Helping (orange): Hamstrings

Set-up notes for the reviewer: Sit the hips further back: more glutes. Torso upright: more quads and adductors. Holding a dumbbell at the chest makes it harder.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Lateral lunge" with perfect technique: Wide stance, toes forward. Shift the hips back and to one side, bending that knee while the other leg stays straight. Push back to the middle through the bent leg's heel. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: inner thighs (adductors), buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Lateral lunge" with perfect technique: Wide stance, toes forward. Shift the hips back and to one side, bending that knee while the other leg stays straight. Push back to the middle through the bent leg's heel. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: inner thighs (adductors), buttocks (gluteus maximus) and front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Leg extension

Files: `ex_leg_extension_athlete.mp4`, `ex_leg_extension_bonnie.mp4` · Equipment: Machine

Working (red): Quads

Set-up notes for the reviewer: Lean the seat back / recline: more rectus femoris (front of the thigh). Toes pointed slightly out: more inner quad (teardrop); slightly in: more outer quad.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Leg extension" with perfect technique: Knees in line with the machine's pivot. Straighten the legs, squeeze 1 s, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Leg extension" with perfect technique: Knees in line with the machine's pivot. Straighten the legs, squeeze 1 s, lower slowly. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Leg press (45°)

Files: `ex_leg_press_athlete.mp4`, `ex_leg_press_bonnie.mp4` · Equipment: Machine

Working (red): Quads, Glutes · Helping (orange): Inner thighs, Hamstrings

Set-up notes for the reviewer: Feet high and wide, toes out: more glutes and hamstrings. Feet low and hip-width: more quads. Feet very wide, toes out 45°: more adductors (inner thighs). Single leg: fixes left/right differences.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Leg press (45°)" with perfect technique: Lower back pressed into the seat the whole time. Lower the sled until the knees are about 90° or as deep as you can without the hips lifting, then press up without locking out. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: inner thighs (adductors) and back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Leg press (45°)" with perfect technique: Lower back pressed into the seat the whole time. Lower the sled until the knees are about 90° or as deep as you can without the hips lifting, then press up without locking out. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: inner thighs (adductors) and back of the thighs (hamstrings), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Standing calf raise

Files: `ex_calf_raise_athlete.mp4`, `ex_calf_raise_bonnie.mp4` · Equipment: Machine

Working (red): Calves

Set-up notes for the reviewer: Straight knees: gastrocnemius. Seated (bent knees): soleus. Pause 1–2 s at the bottom stretch – calves respond well to it.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Standing calf raise" with perfect technique: Balls of the feet on the edge. Lower the heels fully (2 s stretch), rise as high as possible. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: calves on the back of the lower legs, highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Standing calf raise" with perfect technique: Balls of the feet on the edge. Lower the heels fully (2 s stretch), rise as high as possible. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: calves on the back of the lower legs, highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Walking lunge

Files: `ex_lunge_athlete.mp4`, `ex_lunge_bonnie.mp4` · Equipment: Dumbbells

Working (red): Quads, Glutes · Helping (orange): Hamstrings, Inner thighs

Also used for: Walking lunge (dumbbells), Reverse lunge, Curtsy lunge, Split squat (Smith machine)

Set-up notes for the reviewer: Long step, torso leaning slightly forward: more glutes. Short step, upright torso, knee travels over the toes: more quads. Reverse lunge is easier on the knees than a forward lunge.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbells, realistic gym equipment. The figure performs the exercise "Walking lunge" with perfect technique: Step forward and lower the back knee towards the floor. Push through the front heel into the next step. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the thighs (hamstrings) and inner thighs (adductors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbells, realistic gym equipment scaled to her size. She performs the exercise "Walking lunge" with perfect technique: Step forward and lower the back knee towards the floor. Push through the front heel into the next step. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the thighs (quadriceps) and buttocks (gluteus maximus), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the thighs (hamstrings) and inner thighs (adductors), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Posture

### Cat-cow

Files: `ex_cat_cow_athlete.mp4`, `ex_cat_cow_bonnie.mp4` · Equipment: Bodyweight

Working (red): Lower back · Helping (orange): Abs

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Cat-cow" with perfect technique: On all fours, slowly round the spine up then let it sink while lifting the chest. Move with your breath. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: two columns along the lower spine (spinal erectors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Cat-cow" with perfect technique: On all fours, slowly round the spine up then let it sink while lifting the chest. Move with your breath. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: two columns along the lower spine (spinal erectors), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Chin tuck

Files: `ex_chin_tuck_athlete.mp4`, `ex_chin_tuck_bonnie.mp4` · Equipment: Bodyweight

Working (red): Traps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Chin tuck" with perfect technique: Glide the head straight back to make a double chin, hold 3 seconds. Keeps the neck stacked over the shoulders. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Chin tuck" with perfect technique: Glide the head straight back to make a double chin, hold 3 seconds. Keeps the neck stacked over the shoulders. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Wall angel

Files: `ex_wall_angel_athlete.mp4`, `ex_wall_angel_bonnie.mp4` · Equipment: Bodyweight

Working (red): Upper back, Traps · Helping (orange): Rear delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Bodyweight only, on an exercise mat where needed. The figure performs the exercise "Wall angel" with perfect technique: Back, head and arms against the wall. Slide the arms up and down keeping contact and ribs down. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps) and upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the shoulders (rear deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Bodyweight only, on an exercise mat where needed. She performs the exercise "Wall angel" with perfect technique: Back, head and arms against the wall. Slide the arms up and down keeping contact and ribs down. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps) and upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the shoulders (rear deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

## Shoulders

### Band pull-apart

Files: `ex_band_pull_apart_athlete.mp4`, `ex_band_pull_apart_bonnie.mp4` · Equipment: Band

Working (red): Rear delts, Upper back

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: band, realistic gym equipment. The figure performs the exercise "Band pull-apart" with perfect technique: Arms straight at shoulder height, pull the band apart to the chest by squeezing the shoulder blades. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: band, realistic gym equipment scaled to her size. She performs the exercise "Band pull-apart" with perfect technique: Arms straight at shoulder height, pull the band apart to the chest by squeezing the shoulder blades. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Bent-over rear delt raise

Files: `ex_bent_rear_delt_athlete.mp4`, `ex_bent_rear_delt_bonnie.mp4` · Equipment: Dumbbell

Working (red): Rear delts · Helping (orange): Upper back

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Bent-over rear delt raise" with perfect technique: Hinge forward, raise the dumbbells out to the sides with soft elbows. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Bent-over rear delt raise" with perfect technique: Hinge forward, raise the dumbbells out to the sides with soft elbows. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Cable upright row

Files: `ex_upright_row_athlete.mp4`, `ex_upright_row_bonnie.mp4` · Equipment: Cable

Working (red): Side delts, Traps · Helping (orange): Biceps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Cable upright row" with perfect technique: Wide grip, lead with the elbows up to chest height. Stop if the shoulders pinch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: outer caps of the shoulders (side deltoids) and upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Cable upright row" with perfect technique: Wide grip, lead with the elbows up to chest height. Stop if the shoulders pinch. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: outer caps of the shoulders (side deltoids) and upper back between the neck and shoulders (trapezius), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: front of the upper arms (biceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Face pull

Files: `ex_face_pull_athlete.mp4`, `ex_face_pull_bonnie.mp4` · Equipment: Cable

Working (red): Rear delts, Upper back · Helping (orange): Traps

Set-up notes for the reviewer: Pull to the eyes with thumbs pointing back: rear delts and rotator cuff for posture.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: cable, realistic gym equipment. The figure performs the exercise "Face pull" with perfect technique: Rope at face height. Pull towards the forehead, elbows high, finish with the hands beside the ears. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: upper back between the neck and shoulders (trapezius), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: cable, realistic gym equipment scaled to her size. She performs the exercise "Face pull" with perfect technique: Rope at face height. Pull towards the forehead, elbows high, finish with the hands beside the ears. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids) and middle of the upper back between the shoulder blades (rhomboids and mid traps), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: upper back between the neck and shoulders (trapezius), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Front raise

Files: `ex_front_raise_athlete.mp4`, `ex_front_raise_bonnie.mp4` · Equipment: Dumbbell

Working (red): Front delts · Helping (orange): Side delts

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbell, realistic gym equipment. The figure performs the exercise "Front raise" with perfect technique: Raise the dumbbells in front to shoulder height, thumbs slightly up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the shoulders (front deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: outer caps of the shoulders (side deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbell, realistic gym equipment scaled to her size. She performs the exercise "Front raise" with perfect technique: Raise the dumbbells in front to shoulder height, thumbs slightly up. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the shoulders (front deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: outer caps of the shoulders (side deltoids), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Lateral raise

Files: `ex_lateral_raise_athlete.mp4`, `ex_lateral_raise_bonnie.mp4` · Equipment: Dumbbells

Working (red): Side delts · Helping (orange): Traps

Also used for: Cable lateral raise, Machine lateral raise

Set-up notes for the reviewer: Lean slightly forward and lead with the elbows: more side delts, less traps. Raise only to shoulder height; going higher shifts work to the traps. Cable version keeps tension at the bottom, where dumbbells are easiest.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbells, realistic gym equipment. The figure performs the exercise "Lateral raise" with perfect technique: Raise the dumbbells out to the side to shoulder height with a slight bend in the elbows. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: upper back between the neck and shoulders (trapezius), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbells, realistic gym equipment scaled to her size. She performs the exercise "Lateral raise" with perfect technique: Raise the dumbbells out to the side to shoulder height with a slight bend in the elbows. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: upper back between the neck and shoulders (trapezius), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Machine shoulder press

Files: `ex_machine_shoulder_press_athlete.mp4`, `ex_machine_shoulder_press_bonnie.mp4` · Equipment: Machine

Working (red): Front delts, Side delts · Helping (orange): Triceps

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Machine shoulder press" with perfect technique: Handles at shoulder height, press up without locking out, lower under control. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the shoulders (front deltoids) and outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Machine shoulder press" with perfect technique: Handles at shoulder height, press up without locking out, lower under control. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the shoulders (front deltoids) and outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the upper arms (triceps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Overhead press

Files: `ex_ohp_athlete.mp4`, `ex_ohp_bonnie.mp4` · Equipment: Dumbbells

Working (red): Front delts, Side delts · Helping (orange): Triceps, Traps, Abs

Also used for: Seated dumbbell shoulder press, Arnold press

Set-up notes for the reviewer: Standing: more core work. Seated with back support: more shoulder isolation. Ribs down, glutes squeezed – do not lean back.

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: dumbbells, realistic gym equipment. The figure performs the exercise "Overhead press" with perfect technique: Press the dumbbells from shoulder height to overhead without arching the lower back. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the shoulders (front deltoids) and outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: back of the upper arms (triceps), upper back between the neck and shoulders (trapezius) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: dumbbells, realistic gym equipment scaled to her size. She performs the exercise "Overhead press" with perfect technique: Press the dumbbells from shoulder height to overhead without arching the lower back. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: front of the shoulders (front deltoids) and outer caps of the shoulders (side deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: back of the upper arms (triceps), upper back between the neck and shoulders (trapezius) and front of the belly (rectus abdominis, the six-pack), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

### Reverse fly machine (rear delts)

Files: `ex_rear_delt_fly_athlete.mp4`, `ex_rear_delt_fly_bonnie.mp4` · Equipment: Machine

Working (red): Rear delts · Helping (orange): Upper back

**Athlete**

> Photorealistic 3D anatomy animation, 4K, 8 seconds, seamless loop. A faceless athletic adult figure with smooth matte light-grey skin like a high-end anatomy model, realistic proportions and clearly defined muscles, no hair, plain grey shorts, in a dark charcoal studio with a deep plum-to-black gradient background (#16121C) and a subtle magenta rim light (#E84A9A). Equipment: machine, realistic gym equipment. The figure performs the exercise "Reverse fly machine (rear delts)" with perfect technique: Chest on the pad, arms slightly bent, open the arms wide leading with the elbows. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles. Helping muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. Every other muscle stays plain matte grey. The camera makes one slow, smooth 360° orbit around the figure at hip height during the clip, so the movement and the highlighted muscles are seen from the front, the side and the back. Even soft studio light, sharp focus, no cuts, no text, no labels, no music.

**Bonnie**

> Photorealistic 4K video, 8 seconds, seamless loop. Bonnie, a small fluffy maltipoo with curly cream fur, apricot ears, dark round eyes and a black nose, wearing a pink bow on top of her head, a pink ribbed tank top and pink gym shorts, moves like a human athlete in a bright modern gym (mirrors, dumbbell racks, soft daylight, shallow depth of field). Equipment: machine, realistic gym equipment scaled to her size. She performs the exercise "Reverse fly machine (rear delts)" with perfect technique: Chest on the pad, arms slightly bent, open the arms wide leading with the elbows. Three smooth repetitions: about 2 seconds for the effort, a 1-second squeeze, about 3 seconds back under control. Natural, human weight and speed, no bouncing. Working muscles: back of the shoulders (rear deltoids), highlighted in glowing red (#E0362C) in the exact shape of the real muscles, shining softly through the fur. Helping muscles: middle of the upper back between the shoulder blades (rhomboids and mid traps), in a softer orange (#F08A4B). The red gets brighter during the effort of each repetition and calmer on the way back. The camera makes one slow, smooth 360° orbit around her at hip height, so the movement is seen from the front, the side and the back. Cheerful but focused, steady and cinematic, no cuts, no text, no music.

