# loghausl – UX Design Specification

**Version**: 1.0
**Last Updated**: 2025-12-05
**Status**: Ready for Implementation

---

## Design Philosophy

**Hybrid Approach**: Structured programs with real-life flexibility. Not rigid like pure program-followers, not chaotic like pure ad-hoc apps.

**Core Insight**: Lifters think in plates, not abstract numbers. UI should match mental model.

---

## 1. Mental Model: Hybrid (Structured + Flexible)

### Default: Plan-First
- User follows structured program (5/3/1, etc.)
- System generates weeks of workouts
- Pre-fills weights, sets, reps
- Clear progression path

### Flexibility Built-In
Users can easily:
- ✅ Swap assistance exercises mid-workout
- ✅ Add extra sets/exercises spontaneously
- ✅ Push entire program forward (vacation, sickness)
- ✅ Log ad-hoc workouts without pre-planning
- ✅ Mix programmed + spontaneous work

### Real-Life Scenarios
```
Scenario: User gets sick Monday-Wednesday
Action: Push all workouts forward 3 days
Result: Program stays intact, just shifted

Scenario: Gym is crowded, can't do planned exercise
Action: Tap "Swap Exercise" → pick alternative
Result: Workout continues smoothly

Scenario: Feeling good, want extra bicep work
Action: Tap [+] → search "bicep curl" → log sets
Result: Added to today's workout log
```

---

## 2. Navigation Structure

### Bottom Navigation (Primary)
```
┌────────────────────────────────────────────────┐
│                                                │
│  [Home]  [Programs]  [+]  [Stats]  [Profile]  │
│                                                │
└────────────────────────────────────────────────┘
```

**Not context-aware** - keeps it simple, predictable.

### Tab Definitions

**Home**
- Dashboard view
- Shows current cycle status
- Quick access to today's workout
- Recent workout history
- Personal records

**Programs**
- Browse available programs (5/3/1, Starting Strength, etc.)
- My active program details
- Create custom program (later)

**[+] Log** (Center, primary action)
- Start today's planned workout OR
- Start ad-hoc workout
- Continue in-progress workout

**Stats**
- Progress charts (E1RM over time)
- Exercise PRs
- Volume tracking
- Filterable by date range

**Profile**
- User settings
- Training maxes
- Unit preferences (kg/lbs)
- Export data
- Logout

### Secondary Navigation (When Needed)
Horizontal tabs at top of screen for sub-sections:

Example on Programs screen:
```
┌────────────────────────────────────────┐
│  [System]  [Custom]  [Archived]        │
├────────────────────────────────────────┤
│                                        │
│  (Program list content)                │
```

---

## 3. Critical Flow: Set Logging During Workout

### Screen Layout

```
┌─────────────────────────────────────────────────┐
│  ← Woche 2, Tag 1                    [⋮] Menu  │ ← Header
├─────────────────────────────────────────────────┤
│                                                 │
│  ┌──────────── CARD (swipeable) ─────────────┐ │ ← Top Section
│  │ 🏋️ KNIEBEUGEN (Main)                      │ │   (Current Lift)
│  │ Training Max: 140 kg                      │ │
│  │                                           │ │
│  │ ┌─────┐  ┌─────┐  ┌─────┐               │ │
│  │ │ 65% │  │ 75% │  │ 85% │               │ │
│  │ │91kg │  │105kg│  │119kg│  ← Selected   │ │
│  │ │ 5×  │  │ 5×  │  │ 5+  │               │ │
│  │ │ ✓   │  │ ✓   │  │ ●   │  ← Current    │ │
│  │ └─────┘  └─────┘  └─────┘               │ │
│  │                                           │ │
│  │ [Swipe → for BBB phase]                  │ │
│  └───────────────────────────────────────────┘ │
│                                                 │
│  ─────────────────────────────────────────────  │
│                                                 │
│  PLATE SELECTOR                        ← Bottom │ ← Bottom Section
│  ┌─────────────────────────────────────────┐   │   (Input)
│  │  kg  [-]  [+]  reps                     │   │
│  ├─────────────────────────────────────────┤   │
│  │                                         │   │
│  │  ┌────┐ ┌────┐ ┌────┐ ┌────┐          │   │
│  │  │ 25 │ │ 20 │ │ 15 │ │ 10 │  ← Red   │   │
│  │  └────┘ └────┘ └────┘ └────┘          │   │
│  │  ┌────┐ ┌────┐ ┌────┐ ┌────┐          │   │
│  │  │ 5  │ │2.5 │ │1.25│ │ .5 │  ← Small │   │
│  │  └────┘ └────┘ └────┘ └────┘          │   │
│  │                                         │   │
│  │  Current: 119 kg × 5 reps              │   │
│  │  [Barbell ●] [Dumbbell ○]              │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
└─────────────────────────────────────────────────┘
```

### Interaction Model

#### Top Section (Current Lift)
**Default State**:
- Shows current exercise (main lift or current phase)
- Displays all planned sets for this phase
- Current set is highlighted (●)
- Completed sets show checkmark (✓)

**Actions**:
- **Double-tap set card** → Mark as complete (with planned values)
- **Single-tap set card** → Select for editing in bottom section
- **Swipe left/right** → Navigate between phases (Main → BBB → Accessories)
- **Long-press set** → Edit/delete

**Set States**:
- `○` Pending (not started)
- `●` Current (selected for logging)
- `✓` Complete (logged)
- `⚠` Modified (logged with different weight/reps than planned)

#### Bottom Section (Plate Selector)

**Mode Toggle**:
```
[kg] [-] [+] [reps]
```
- Tap `[kg]` → Weight mode active (can't change)
- Tap `[reps]` → Reps mode active (can't change)
- `[-]` → Subtract mode
- `[+]` → Add mode (default)

**Weight Input (Barbell)**:
1. Select mode: `[+]` (to add weight)
2. Tap plate: `20 kg`
3. System adds: `2 × 20kg = 40kg` (both sides)
4. Display updates: `159 kg` (was 119kg)
5. Can tap `[-]` then `20 kg` to remove `40kg`

**Weight Input (Dumbbell)**:
1. Toggle to `[Dumbbell]`
2. Tap `20 kg`
3. System selectss: `20kg = 20kg` (single dumbbell)
4. Display updates: `20 kg`

**Reps Input**:
1. Select mode: `[reps]`
2. Number buttons (instead of plates) -  `1, 2, 3, 5, 8, 10, 12, 15` 
4. Or use `[+]` / `[-]` to increment/decrement by 1

**Plate Colors** (Olympic Standard):
- 25 kg: Red
- 20 kg: Blue
- 15 kg: Yellow
- 10 kg: Green
- 5 kg: White
- 2.5 kg: Red (small)
- 1.25 kg: Silver
- 0.5 kg: Chrome

**Current Display**:
```
Current: 119 kg × 5 reps
```
Shows current working values as user adjusts.

**Equipment Toggle**:
```
[Barbell ●] [Dumbbell ○] [Other ▼]
```
- Barbell: Adds plates in pairs (2×)
- Dumbbell: Adds single weight
- Other: Opens selector (Kettlebell, Cable, Machine, Bodyweight)
  - For now: **Low priority, focus on Barbell/Dumbbell**

#### Completing a Set

**Option 1: Quick Complete** (set matches plan)
- Double-tap set card in top section
- System logs: planned weight × planned reps
- Moves to next set automatically
- **Fast path**: 1 interaction

**Option 2: Adjust Then Complete** (set differs from plan)
1. Set is selected (current)
2. Adjust weight/reps in bottom section
3. Double-tap set card OR tap checkmark button
4. System logs: adjusted weight × adjusted reps
5. Set marked with `⚠` (modified from plan)
6. Moves to next set

**Option 3: Add Extra Set** (not in plan)
- Tap `[+ Set]` button
- Uses last logged weight/reps as default
- Adjust if needed
- Complete as above

### Phase Navigation (Horizontal Swipe)

**Workout Phases**:
```
[Warm-up] → [Main Lift] → [Supplemental] → [Accessories]
```

**Swipe Behavior**:
- Swipe left: Next phase
- Swipe right: Previous phase
- Can also tap phase indicators (dots or tabs)

**Phase States**:
- Active: Currently visible
- Complete: All sets logged (✓ indicator)
- Pending: Not started yet
- In Progress: Some sets logged

**Example: 5/3/1 BBB Workout**
```
Phase 1: Main Lift (Squat)
  - Set 1: 91kg × 5 ✓
  - Set 2: 105kg × 5 ✓
  - Set 3: 119kg × 5+ ● (current)

[Swipe left]

Phase 2: Supplemental (BBB Squat)
  - 5 × 10 @ 70kg
  - Set 1-5: All pending ○

[Swipe left]

Phase 3: Accessories
  - Exercise: (not selected yet)
  - Tap "Choose Exercise" → Search
```

### Warm-up Sets (Optional Configuration)

**If configured in program/settings**:
```
Phase 0: Warm-up
  - Bar only: 20kg × 5
  - 50kg × 5
  - 70kg × 3
  - 90kg × 1

Then Main Lift begins
```

**Default**: No warm-up phase (user can add manually if desired)

---

## 4. Special Cases & Edge Scenarios

### 4.1 AMRAP Sets (5/3/1 Top Set)

**Display**:
```
┌─────┐
│ 85% │
│119kg│
│ 5+  │  ← Shows "+" indicator
│ ●   │
└─────┘
```

**Logging**:
- User performs as many reps as possible
- In bottom section: Adjust reps to actual (e.g., 8 reps)
- Weight stays as planned (119kg)
- Complete set
- System calculates E1RM from 119kg × 8

### 4.2 Assistance Exercises (Variable Weight)

**Option A: Programmed Weight**
```
Barbell Row: 4×10 @ 80kg
```
- Pre-filled weight: 80kg
- User can adjust with plate selector

**Option B: Last-Used Weight**
```
Barbell Row: 4×10
```
- System looks up: Last logged Barbell Row = 75kg
- Pre-fills: 75kg
- User can adjust

**Option C: No History**
```
Barbell Row: 4×10
```
- Pre-fills: Empty (0kg)
- User sets weight with plate selector

### 4.3 Swapping Exercises Mid-Workout

**Scenario**: Gym is crowded, can't do planned Barbell Row

**Flow**:
1. On Accessories phase, see "Barbell Row"
2. Tap exercise name or `[⋮]` menu
3. Select "Swap Exercise"
4. See alternatives (based on movement pattern):
   - Dumbbell Row
   - Cable Row
   - T-Bar Row
   - Chest-Supported Row
5. Tap alternative
6. System replaces exercise, keeps set/rep scheme
7. Adjust weight as needed
8. Continue workout

### 4.4 Adding Spontaneous Work

**Scenario**: Feeling good, want extra bicep work

**Flow**:
1. After completing planned phases, see "[+ Add Exercise]"
2. Tap → Search modal opens
3. Type "bicep" or "curl"
4. See results: Barbell Curl, Dumbbell Curl, etc.
5. Tap "Dumbbell Curl"
6. System adds new phase card
7. Set sets/reps with quick buttons (3×10, 4×8, etc.)
8. Log sets normally

### 4.5 Pushing Workout Schedule

**Scenario**: Sick Monday-Wednesday, need to shift program

**Flow**:
1. From Home or Programs screen
2. Tap active cycle → "Manage Schedule"
3. See calendar with planned workouts
4. Tap "Push Schedule"
5. Select: "Push 3 days forward"
6. Confirm
7. All future workouts shift 3 days
8. Today's workout is now what was planned for 3 days ago

**Alternative**: Pause cycle
- Tap "Pause Cycle"
- Select reason (Sick, Vacation, etc.)
- Resume later, continues where you left off

---

## 5. Speech Input (Alternative Mode)

### When to Use
- **After workout** (batch logging while walking home)
- **Between phases** (don't want to tap between sets)
- **Reviewing paper notes** (logged on paper at gym, transcribing later)

### How It Works

**Activation**:
- Tap `[🎤]` button (visible but not prominent)
- OR from Home: "Log Past Workout" → Speech option

**Recording**:
```
┌─────────────────────────────────────┐
│  🎤 Recording...                    │
│                                     │
│  "Kniebeugen: 100 für 5, 5, 5      │
│   dann 80 für 10, 10, 10, 10, 10   │
│   Bankdrücken: 80 für 8, 8, 7, 6"  │
│                                     │
│  Duration: 0:23                     │
│  [Stop] [Cancel]                    │
└─────────────────────────────────────┘
```

**Transcription** (Web Speech API → Whisper API fallback):
```
┌─────────────────────────────────────┐
│  📝 Verarbeite...                   │
│                                     │
│  Erkannt:                           │
│  - Kniebeugen: 100kg × 5, 5, 5     │
│  - Kniebeugen: 80kg × 10, 10, 10,  │
│    10, 10                           │
│  - Bankdrücken: 80kg × 8, 8, 7, 6  │
│                                     │
│  [Edit] [Confirm]                   │
└─────────────────────────────────────┘
```

**Review & Edit**:
- Each exercise shown as card
- Tap to edit weight/reps
- Tap `[X]` to remove
- Add more if missed

**Confirm**:
- Logs all sets to today's workout
- Associates with planned workout if exists
- OR creates ad-hoc workout

### Supported Phrases (Natural Language)

**German Examples**:
```
"Kniebeugen 100 Kilo 5 5 5"
"Bankdrücken, drei Sätze à zehn mit 80"
"Kreuzheben 140 für 5, dann 120 für 8 8 8"
"5 mal 10 Klimmzüge"
"Schulterdrücken 50 Kilo, 8, 8, 7, 6"
"Hundred kilo squat, five five five"  (handles English too)
```

**Parsing Strategy**:
1. Web Speech API transcribes audio → text
2. Text preprocessing: "drei" → "3", "hundred" → "100"
3. Pattern matching (regex) for simple cases
4. LLM call (optional, online) for complex/ambiguous
5. Fuzzy match exercise names against database
6. Extract: Exercise, Weight, Reps (list)

**Confidence Display**:
```
Kniebeugen (95% confident) ✓
Bankdrüchen (60% confident) → Did you mean "Bankdrücken"?
Unknown exercise (20% confident) → [Manual Entry]
```

---

## 6. Before Workout: Planning View

### Starting Today's Workout

**Option A: Planned Workout Exists**
```
┌─────────────────────────────────────┐
│  Woche 2, Tag 1 – Squat Day        │
├─────────────────────────────────────┤
│                                     │
│  OVERVIEW                           │
│  ┌──────────────────────────────┐  │
│  │ 🏋️ Kniebeugen (Main)         │  │
│  │    3 sets @ 65-85%           │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │ 💪 Kniebeugen BBB            │  │
│  │    5×10 @ 50%                │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │ Accessories                  │  │
│  │    Pull: 3-4 sets            │  │
│  │    Core: 3 sets              │  │
│  └──────────────────────────────┘  │
│                                     │
│  Est. Duration: 45-60 min          │
│  Last Squat Day: 7 days ago        │
│                                     │
│  [Start Workout]                    │
│  [Modify Plan]  [Swap Exercises]   │
└─────────────────────────────────────┘
```

**Actions**:
- `[Start Workout]` → Go to workout screen (logging mode)
- `[Modify Plan]` → Adjust sets/reps/weights before starting
- `[Swap Exercises]` → Replace exercises (e.g., can't do squats today)

**Option B: No Planned Workout (Ad-Hoc)**
```
┌─────────────────────────────────────┐
│  Quick Workout                      │
├─────────────────────────────────────┤
│                                     │
│  BUILD YOUR WORKOUT                 │
│                                     │
│  [+ Add Exercise]                   │
│                                     │
│  ─── OR ───                         │
│                                     │
│  RECENT WORKOUTS                    │
│  ┌──────────────────────────────┐  │
│  │ Upper Body • 3 days ago      │  │
│  │ [Repeat]                     │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │ Lower Body • 7 days ago      │  │
│  │ [Repeat]                     │  │
│  └──────────────────────────────┘  │
│                                     │
│  [Start Empty Workout]              │
└─────────────────────────────────────┘
```

**Actions**:
- `[+ Add Exercise]` → Search → Select → Set scheme → Repeat
- `[Repeat]` past workout → Loads exercises with last weights
- `[Start Empty Workout]` → Just go, add as you train

### Pre-Workout Checklist (Optional Feature)
```
Before you start:
□ Training Max for Squat: 140 kg (good for 3 more weeks)
□ Last workout was 4 days ago (good recovery)
□ Estimated E1RM: 155 kg
□ Today's goal: Hit 5+ reps on top set

[Let's Go!]
```

---

## 7. After Workout: Summary View

### Workout Complete Screen
```
┌─────────────────────────────────────┐
│  🎉 Workout Complete!               │
├─────────────────────────────────────┤
│                                     │
│  Squat Day – 47 minutes             │
│  Performed: Dec 5, 2025             │
│                                     │
│  SUMMARY                            │
│  ┌──────────────────────────────┐  │
│  │ 🏋️ Kniebeugen               │  │
│  │    91kg × 5                  │  │
│  │    105kg × 5                 │  │
│  │    119kg × 8  🏆 NEW PR!     │  │
│  │    E1RM: 149 kg (+4kg)       │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │ 💪 Kniebeugen BBB            │  │
│  │    70kg × 10 (5 sets)        │  │
│  └──────────────────────────────┘  │
│  ┌──────────────────────────────┐  │
│  │ Barbell Row                  │  │
│  │    80kg × 10 (4 sets)        │  │
│  └──────────────────────────────┘  │
│                                     │
│  STATS                              │
│  Total Volume: 4,890 kg             │
│  Total Sets: 12                     │
│  Duration: 47 min                   │
│                                     │
│  Rate this workout:                 │
│  ⭐ ⭐ ⭐ ⭐ ⭐                        │
│                                     │
│  [Add Notes]  [Done]                │
└─────────────────────────────────────┘
```

**Features**:
- ✅ Shows all logged work
- ✅ Highlights PRs (Personal Records)
- ✅ E1RM calculation with delta
- ✅ Summary stats (volume, sets, duration)
- ✅ Optional rating (1-5 stars)
- ✅ Optional notes field

**Actions**:
- `[Add Notes]` → "Felt strong today" or "Gym was crowded"
- `[Done]` → Return to Home/Dashboard

---

## 8. Edge Cases & Error Handling

### 8.1 User Forgot to Complete Set
**Scenario**: User moved to next set without logging previous one

**Detection**:
- If user taps next set and previous set is still pending
- OR if user tries to complete workout with pending sets

**Prompt**:
```
⚠️  Set 2 not logged
Log it now or skip?

[Log Now]  [Skip]  [Log Later]
```

### 8.2 User Logged Way Below Expected
**Scenario**: Planned 119kg × 5, logged 80kg × 3

**Prompt** (after completing set):
```
ℹ️  That's 33% below plan
Everything okay?

[Yes, light day]  [Injury]  [Fix weight]
```

**Purpose**: Catch input errors (meant 180kg, typed 80kg)

### 8.3 App Crash Mid-Workout
**Recovery**:
- Workout auto-saves after each set (local DB)
- On reopen: "You have a workout in progress. Resume?"
- `[Resume]` → Return to exact state (current set, logged sets preserved)
- `[Discard]` → Delete draft, start over

### 8.4 No Internet (Offline)
**Behavior**:
- All core functionality works offline (SQLite)
- Speech with Web Speech API works (browser feature)
- Speech with Whisper API queued for later
- Stats/charts load from local data
- Sync when reconnected (background)

**Indicator**:
```
[📡 Offline] visible in header
```

### 8.5 Ambiguous Speech Input
**Scenario**: "Kreuzheben 5 mal 10"

**Ambiguity**: Is it:
- 5 sets of 10 reps each? OR
- 5 reps, then 10 reps (2 sets)?

**Resolution**:
```
Unclear input:
"Kreuzheben 5 mal 10"

Did you mean:
○ 5 sets of 10 reps (50 total reps)
○ Two sets: 5 reps, then 10 reps

[Confirm]
```

---

## 9. UX Performance Targets

### Speed Metrics
| Action | Target | Measurement |
|--------|--------|-------------|
| Dashboard → Workout screen | < 2 taps | User test |
| Log a set (quick complete) | < 1 second | Double-tap → saved |
| Log a set (adjusted) | < 10 seconds | Tap → adjust → complete |
| Complete 15-set workout | < 5 min logging | Timed user test |
| Search exercise | < 3 seconds | Type → see results |
| Swap exercise | < 15 seconds | Tap swap → pick → continue |

### Error Rate Targets
| Error Type | Target | Prevention |
|------------|--------|-----------|
| Logged wrong weight | < 5% | Large touch targets, confirmation |
| Missed set logging | < 2% | Visual indicators, warnings |
| Lost workout data (crash) | 0% | Auto-save after each set |
| Exercise mismatch (speech) | < 10% | Fuzzy matching, confidence score |

### Comprehension Targets
| Task | Target | Measurement |
|------|--------|-------------|
| First-time user starts workout | < 2 min | No help needed |
| User finds workout history | < 30 sec | Obvious location |
| User checks PR for exercise | < 1 min | Clear nav path |

---

## 10. Comparison to Existing Apps

### Strong App
**What they do well**:
- ✅ Simple set logging (tap → enter → done)
- ✅ Exercise history always visible
- ✅ Previous weight pre-filled

**What we do better**:
- ✅ Plate-based input (intuitive for lifters)
- ✅ Structured program support (5/3/1, etc.)
- ✅ Horizontal phase navigation (cleaner)
- ✅ Speech input for batch logging

### Hevy
**What they do well**:
- ✅ Program templates
- ✅ Social features (not our focus)
- ✅ Clean exercise library

**What we do better**:
- ✅ Hybrid approach (structured + flexible)
- ✅ Real-life adaptations (push schedule, swap exercises)
- ✅ Better logging UX (plates, not just numbers)

### FitNotes
**What they do well**:
- ✅ Simple, fast, lightweight
- ✅ No account required
- ✅ Export data easily

**What we do better**:
- ✅ Program intelligence (not just raw logging)
- ✅ Modern, mobile-first UI
- ✅ Progressive overload built-in

---

## 11. Open Questions / Future Decisions

### Warm-up Sets
**Question**: Auto-generate warm-up sets based on working weight?

**Example**:
```
Working weight: 120kg
Auto-generate:
- Bar: 20kg × 5
- 50% (60kg) × 5
- 75% (90kg) × 3
- 90% (108kg) × 1
→ Then 120kg work sets
```

**Decision**: Phase 2 feature. For MVP, users can add manually if desired.

---

### Plate Loading Calculation
**Question**: Show which plates to load for target weight?

**Example**:
```
Target: 140kg
Bar: 20kg
Per side: 60kg

Load per side:
- 1× 20kg (red)
- 1× 20kg (blue)
- 1× 15kg (yellow)
- 1× 5kg (white)
= 60kg per side → 140kg total
```

**Decision**: Phase 2 feature. Nice-to-have but not critical for MVP.

---

### RPE (Rate of Perceived Exertion)
**Question**: Track RPE (1-10) per set?

**Use case**: Auto-regulation, knowing if deload is needed

**Decision**: Optional field in MVP. Not required, but available for advanced users.

---

### Rest Timer
**Question**: Auto-start rest timer after set completion?

**Decision**: Phase 2. MVP focuses on logging, not workout execution aids.

---

### Supersets / Giant Sets
**Question**: How to log supersets (e.g., Bench + Row alternating)?

**Potential UX**:
- Group exercises in phase card
- Show both sets side-by-side
- Complete as pairs

**Decision**: Phase 2. MVP assumes traditional straight sets.

---

## 12. Implementation Priority

### Phase 1 (MVP - Must Have)
1. ✅ Bottom navigation (Home, Programs, Log, Stats, Profile)
2. ✅ Workout screen with phase cards (horizontal swipe)
3. ✅ Plate-based weight input (barbell focus)
4. ✅ Double-tap to complete set
5. ✅ Basic set logging (weight, reps)
6. ✅ Pre-planned workout support (5/3/1)
7. ✅ Ad-hoc workout support
8. ✅ Exercise search & swap
9. ✅ E1RM calculation
10. ✅ Basic stats (PR list, progress chart)

### Phase 1.5 (Early Enhancement)
1. ✅ Speech input (Web Speech API)
2. ✅ Dumbbell support (plate selector)
3. ✅ Push/pause workout schedule
4. ✅ Workout summary screen
5. ✅ Last-used weight pre-fill for accessories

### Phase 2 (Future)
1. Custom program builder (visual editor)
2. Warm-up set auto-generation
3. Plate loading calculator
4. Rest timer
5. RPE tracking
6. Supersets/giant sets
7. Exercise alternatives system (full)
8. Progressive overload suggestions
9. Deload recommendations

### Phase 3 (Advanced)
1. Whisper.cpp WASM (offline speech)
2. Export/import data (CSV, JSON)
3. Hotwire Native apps (iOS, Android)
4. Multi-language support (English)
5. Imperial units (lbs)
6. Social features (share programs)

---

## 13. Success Criteria

**MVP is successful if**:
1. ✅ User can complete a 5/3/1 workout faster than paper notebook
2. ✅ Logging a set takes < 10 seconds (including adjusted weight)
3. ✅ First-time user can start a program without help
4. ✅ Zero data loss (auto-save works)
5. ✅ Works offline (core logging functions)
6. ✅ User would recommend to gym buddy

**User Feedback Goals**:
- "Feels like a native app, not a website"
- "Plate selector is genius"
- "Finally an app that understands 5/3/1"
- "I can adapt my program when life happens"

---

## Ready for Implementation ✅

This UX design is now **locked and ready** for Step-by-Step implementation.

Next steps:
1. Reference this doc during implementation
2. Build plate selector first (it's the innovation)
3. Test on real device at every quality gate
4. Use at gym for real workout once logging works

Let's build this! 🏋️
