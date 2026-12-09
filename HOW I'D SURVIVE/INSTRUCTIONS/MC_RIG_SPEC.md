# How I'd Survive — Main Character Moho 14 Pro Rig Specification

## 1. Character Identity & Non-Negotiable Appearance
- **Role:** Sole recurring male lead across the 30-Day *"How I'd Survive"* series (smart, calm under pressure, practical, dry humor).
- **Head:** Completely **bald head** (zero hair, ponytail, or dreads). Clean skull-to-neck silhouette with subtle warm skin shading (`#D99B72` base, `#C28058` shadow, `#EAB38E` subtle scalp highlight) and expressive brow/eye/mouth controls.
- **Outfit:**
  - **Black Hoodie:** Matte charcoal-black (`#1E2026` base, `#13151A` fold shadow, `#2C3039` seam highlight) with hood collar/back hood fold, drawstrings, and front kangaroo pocket.
  - **Pink Pants:** Practical dusty/coral-pink trousers (`#E47A96` base, `#C45A78` shadow) with subtle pocket & knee seam strokes.
  - **Simple Boots:** Grounded dark rugged boots (`#2B2625` upper, `#191615` thick tread sole) with clean toe/heel silhouette.
- **Optional Prop:** **Survival Backpack** (`Backpack_Group` — compact olive-charcoal pack `#3A4236` + straps `#222720`), toggleable per episode via `SB_Backpack_Toggle` or layer visibility.
- **Color & Line Rules:** Grounded human-drawn ink (`#1A1718`), smooth vector curves, zero neon glows, zero sci-fi HUDs.

---

## 2. Master Layer Hierarchy (`HowIdSurvive_MC` BoneLayer)
Centered at `X = 0.0`, feet planted at `Y = -0.78` (Moho world units, 16:9 `1920x1080` project template, compatible with `9:16` teaser cropping).

```text
HowIdSurvive_MC (BoneLayer — Animated Layer Order ON, Depth Sort OFF)
├── Arm_L_Group (GroupLayer — flexi: Shoulder_L | UpperArm_L | Forearm_L | Hand_L)
│   ├── Hand_L (MeshLayer — fingers/palm, 14 pts matched)
│   ├── Forearm_L (MeshLayer — hoodie sleeve cuff, 12 pts matched)
│   └── UpperArm_L (MeshLayer — hoodie sleeve, 12 pts matched)
├── Leg_L_Group (GroupLayer — flexi: Thigh_L | Shin_L | Boot_L)
│   ├── Boot_L (MeshLayer — sole + upper, 16 pts matched)
│   ├── Shin_L (MeshLayer — lower pink pant leg, 12 pts matched)
│   └── Thigh_L (MeshLayer — upper pink pant leg, 12 pts matched)
├── Head_Group (GroupLayer — Masking: Hide All, bound to Head bone)
│   ├── Ear_L (MeshLayer — visible on front / R turns, 10 pts)
│   ├── Ear_R (MeshLayer — visible on front / L turns, 10 pts)
│   ├── Face_Details (GroupLayer — masked to Head_Base, hidden on back >105°)
│   │   ├── Brows (MeshLayer — L/R expressive brows, 12 pts)
│   │   ├── Eyes_Group (GroupLayer — Masking: Hide All)
│   │   │   ├── Eyelids_Mask (MeshLayer — blink/squint upper & lower lids)
│   │   │   ├── Pupils (MeshLayer — L/R iris + pupil + highlight)
│   │   │   └── Sclera (MeshLayer — L/R eye whites, mask base)
│   │   ├── Nose (MeshLayer — clean 2D bridge/tip stroke, 6 pts)
│   │   └── Mouth_Switch (SwitchLayer — silent lip-flap + expressions)
│   │       ├── closed_neutral
│   │       ├── closed_smile
│   │       ├── closed_smirk
│   │       ├── open_ah
│   │       ├── open_eh
│   │       ├── open_oh
│   │       ├── open_fv
│   │       ├── open_mbp
│   │       └── tense_grit
│   ├── Neck (MeshLayer — clean neck column, 8 pts)
│   └── Head_Base (MeshLayer — bald cranium/jaw mask base, 16 pts matched)
├── Torso_Group (GroupLayer — flexi: Pelvis | Torso_Lower | Torso_Upper)
│   ├── Hoodie_Drawstrings (MeshLayer — front strings, 10 pts, hidden on back)
│   ├── Hoodie_Pocket (MeshLayer — kangaroo pocket, 8 pts, hidden on back)
│   ├── Hoodie_Hood (MeshLayer — collar & back hood fold, 14 pts matched)
│   ├── Hoodie_Torso (MeshLayer — black hoodie torso, 18 pts matched)
│   └── Pants_Pelvis (MeshLayer — pink pants hip/waist block, 12 pts matched)
├── Backpack_Group (GroupLayer — bound to Torso_Upper, toggleable via SB_Backpack_Toggle)
│   ├── Backpack_Straps (MeshLayer — front/shoulder straps, 12 pts)
│   └── Backpack_Pack (MeshLayer — compact olive-charcoal pack, 14 pts)
├── Leg_R_Group (GroupLayer — flexi: Thigh_R | Shin_R | Boot_R)
│   ├── Boot_R (MeshLayer — 16 pts matched)
│   ├── Shin_R (MeshLayer — 12 pts matched)
│   └── Thigh_R (MeshLayer — 12 pts matched)
└── Arm_R_Group (GroupLayer — flexi: Shoulder_R | UpperArm_R | Forearm_R | Hand_R)
    ├── Hand_R (MeshLayer — 14 pts matched)
    ├── Forearm_R (MeshLayer — 12 pts matched)
    └── UpperArm_R (MeshLayer — 12 pts matched)
```

---

## 3. Bone Hierarchy, IK Targets & Smart Bone Dials

### Core Skeleton (`strength > 0` only on deforming bones, flexi-subset bound per limb)
- `Root` (ground level `(0.0, -0.78)`, `strength = 0`)
  - `Pelvis` (`(0.0, -0.14)`, parent `Root`)
    - `Torso_Lower` -> `Torso_Upper` -> `Neck` -> `Head` (bald head bone, `Head_Group` bound)
    - `Shoulder_L` -> `UpperArm_L` -> `Forearm_L` (`target_bone: Target_Hand_L`) -> `Hand_L`
    - `Shoulder_R` -> `UpperArm_R` -> `Forearm_R` (`target_bone: Target_Hand_R`) -> `Hand_R`
    - `Thigh_L` -> `Shin_L` (`target_bone: Target_Foot_L`) -> `Boot_L` (`ik_lock: false`)
    - `Thigh_R` -> `Shin_R` (`target_bone: Target_Foot_R`) -> `Boot_R` (`ik_lock: false`)

### Unparented IK Targets (`parent = -1`, `strength = 0`)
- `Target_Foot_L`, `Target_Foot_R` (keep boots planted firmly on ground during `idle_breathing`, `walk_cycle`, `survival_crouch_inspect`, and body turns)
- `Target_Hand_L`, `Target_Hand_R` (allow quick hand placement on hips, gear, or terrain)

### Smart Bone Dials (Unparented HUD Dials at `X = +0.62..+0.92`, `strength = 0`)
| Smart Bone | Angle Range | Actions | Function |
|---|---|---|---|
| `SB_Body_Turn` | `-180°` to `+180°` (`-π` to `+π` rad) | `SB_Body_Turn` (0→180° R), `SB_Body_Turn 2` (0→-180° L) | **Full 360° body rotation**: morphs torso/hood/pants/head/ears/boots across Front (`0°`), 3/4 (`45°`), Profile (`90°`), Back 3/4 (`135°`), and Back (`180°`), updates `layer_ordering` (swaps L/R arm/leg/ear/backpack Z-depth), and hides `Face_Details` / front hoodie details past `±105°`. |
| `SB_Head_Turn` | `-90°` to `+90°` | `SB_Head_Turn` (R), `SB_Head_Turn 2` (L) | Independent head look L/R without turning the torso. |
| `SB_Blink` | `0°` to `-70°` | `SB_Blink` | Smooth upper/lower eyelid closure. |
| `SB_Expression` | `-70°` to `+70°` | `SB_Expression` (+dry smirk/brow raise), `SB_Expression 2` (-calm tense/alert) | Instant personality shifts without swapping rigs. |
| `SB_Eye_LR` | `-60°` to `+60°` | `SB_Eye_LR`, `SB_Eye_LR 2` | Horizontal pupil gaze tracking. |
| `SB_Eye_UD` | `-60°` to `+60°` | `SB_Eye_UD`, `SB_Eye_UD 2` | Vertical pupil gaze tracking. |
| `SB_Backpack_Toggle` | `0°` to `-90°` | `SB_Backpack_Toggle` | Cleanly hides/shows `Backpack_Group` per episode. |

---

## 4. Reusable Actions Library
All stored directly inside `MOHO-DOINGS/how_id_survive_mc_rig.moho` and callable from `MOHO-DOINGS/scripts/how_id_survive_rig_setup.lua`:
1. `idle_breathing` (48f loop) — Calm ribcage/shoulder breath, subtle weight shift, natural blink at f28–33.
2. `walk_cycle` (24f loop) — Practical survival stride with IK boot roll, counter-swinging hoodie arms, and torso bounce.
3. `run_sneak_cycle` (16f loop) — Low center-of-gravity cautious jog / stealth movement.
4. `talk_lip_flap` (48f loop) — Silent dialogue mouth switch cycle (`closed_neutral`, `open_ah`, `open_eh`, `open_oh`, `open_mbp`, `closed_smirk`) paired with plain subtitles.
5. `head_turn_34` (36f) — Alert scan left-to-right 3/4 check using `SB_Head_Turn` + `SB_Eye_LR`.
6. `gesture_action` (36f) — Dry-humor practical hand explain / terrain point gesture.
7. `body_turn_360` (120f) — Full 360° turnaround showcase driving `SB_Body_Turn` smoothly through Front → R Profile → Back → L Profile → Front.
8. `survival_crouch_inspect` (48f) — Drops pelvis cleanly while IK boots remain planted, reaches hand to inspect ground/hazard, stands back up.

---

## 5. Scope Discipline (Strict)
- **ONLY** this recurring bald main character is fully rigged.
- All secondary characters, passersby, guards, or threats (e.g., *Wrong Turn* ambushers) must remain **minimal lightweight sketches or flat silhouettes only**—never full character rigs.
