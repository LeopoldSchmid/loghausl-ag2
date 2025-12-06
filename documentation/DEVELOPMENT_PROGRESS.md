# Development Progress & Open Questions

**Date**: 2025-12-05  
**Developer**: Antigravity AI Assistant

---

## ✅ Completed Work

### Phase A, Step 2: Mobile Shell & Navigation
- **Bottom Navigation**: 5 tabs (Home, Programs, Log, Stats, Profile)
- **Header Component**: Reusable with back button and actions support
- **Routes**: All main navigation routes defined
- **Controllers**: Placeholder controllers for all sections
- **Views**: All placeholder pages with mock content

### Phase A, Step 3: Core Screen Layouts (Partial)
Implemented static mockups with dummy data for:

1. **Home Dashboard** (`/`)
   - Current cycle card with progress
   - Recent workouts list
   - Personal records section

2. **Programs** (`/programs`)
   - Tab navigation (System/Custom/Archived)
   - Program cards with start cycle buttons

3. **Stats** (`/stats`)
   - Period selector (1M, 3M, 6M, 1Y, All)
   - E1RM chart placeholder
   - Lift selector (Squat, Bench, Dead, OHP)
   - Exercise PR list with progress bars
   - Volume stats grid

4. **Profile** (`/profile`)
   - Profile card
   - Training maxes section
   - Units toggle (kg/lbs)
   - Dark mode toggle (functional)
   - Data export/delete options

5. **Workout Start** (`/log`)
   - Planned workout preview card
   - Free workout option
   - Recent workouts to repeat

6. **Active Workout Logging** (`/log/active`) ⭐ KEY FEATURE
   - Phase indicators (dots)
   - Swipeable phase cards (Main → BBB → Accessories)
   - Set cards with states (pending, current, completed, modified)
   - **Plate Selector** with Olympic plate colors:
     - 25kg Red, 20kg Blue, 15kg Yellow, 10kg Green
     - 5kg White, 2.5kg Red, 1.25kg Silver, 0.5kg Chrome
   - Mode toggle (kg, -, +, reps)
   - Equipment toggle (Barbell/Dumbbell)
   - Current value display
   - Workout timer
   - "Set speichern" and "+ Set" buttons

7. **Workout Complete** (`/log/complete`)
   - Celebration animation
   - Exercise summaries with PR highlights
   - E1RM calculations
   - Stats grid (volume, sets, duration)
   - Rating stars
   - Notes textarea

### Stimulus Controllers
1. **plate_selector_controller.js**
   - Weight/reps mode toggle
   - Add/subtract operation
   - Barbell (2x) / Dumbbell (1x) logic
   - Haptic feedback
   - Display updates

2. **workout_controller.js**
   - Phase navigation (swipe + dots)
   - Set selection
   - Quick complete (double-tap)
   - Set completion with state transitions
   - Workout timer
   - Toast notifications

---

## 📋 Open Questions for Review

### Design Questions
1. **Bar weight starting point**: Should the plate selector start from 0kg or 20kg (bar)? Currently using 20kg default but synced to planned set weight. 
A: It should start from 20kg, like a regular olympic barbell. Maybe let's add a [...] next to barbell and dumbbell toggle to switch to other tings. There we could include a Female Olympic Barbell with e.g. 15 kg. A dumbbel should obviously weigh the selected weight, not the barbell weight. 

2. **AMRAP indicator**: The "5+" notation is used for AMRAP sets. Is this clear enough or should we add more visual distinction?
A: clear enough

3. **Phase swipe vs tap**: Currently supporting both swipe gestures AND dot tap navigation. Is this the right approach?
A: yes, thats good for now

### Technical Questions
1. **Workout state persistence**: Should we save workout state to localStorage to survive page refresh/crash? (UX spec mentions auto-save after each set)
A: yes, that would be a good idea

2. **Timer behavior**: Should the timer pause when app is backgrounded or continue running?
A: continue running

3. **Offline support**: When implementing PWA/offline (Step 17), should the workout logging work completely offline with sync later?
A: yes

### UX Questions
1. **Equipment memory**: Should the app remember the last equipment type used per exercise?
A: yes. Of course, it should also be saved in the exercise type. A Barbell Squat will always have a barbell, a DB Bulgarian Split Squat will always have dumbbells.

2. **Rep range display**: For accessories with "8-12" rep ranges, how should this be displayed in the set cards?
A: Display it as a range and when the user is logging, he needs to select the actual rep. We show him the possible ones as quick actions.

3. **Rest timer**: Should we add a rest timer between sets? (Not in current UX spec but commonly requested feature)
A: not needed for now

---

## 🔜 Next Steps

### Immediate (Phase A continues)
- [ ] Create interactive component library (Step 4)
  - [ ] Button component (loading, disabled states)
  - [ ] Card component (selectable, expandable)
  - [ ] Bottom sheet modal
  - [ ] Form components
  - [ ] Toast/flash messages
  - [ ] Empty states

### Short-term (Phase B)
- [ ] Database models & migrations (Step 5)
- [ ] Authentication with Rails 8 (Step 6)
- [ ] Exercise seed data (Step 7)

### Medium-term (Phase C & D)
- [ ] Program templates (5/3/1, Starting Strength)
- [ ] Cycle generator
- [ ] Live workout logging with data persistence
- [ ] Speech-to-text integration

---

## 📁 Files Created/Modified

### New Files
- `app/views/shared/_bottom_nav.html.erb`
- `app/views/shared/_header.html.erb`
- `app/views/pages/home.html.erb` (updated)
- `app/views/programs/index.html.erb`
- `app/views/stats/index.html.erb`
- `app/views/profile/index.html.erb`
- `app/views/workout_logs/new.html.erb`
- `app/views/workout_logs/active.html.erb`
- `app/views/workout_logs/complete.html.erb`
- `app/controllers/programs_controller.rb`
- `app/controllers/stats_controller.rb`
- `app/controllers/profile_controller.rb`
- `app/controllers/workout_logs_controller.rb`
- `app/javascript/controllers/plate_selector_controller.js`
- `app/javascript/controllers/workout_controller.js`

### Modified Files
- `config/routes.rb` - Added all navigation routes
- `app/assets/stylesheets/application.css` - Extensive styling additions

---

## 🎨 Color Palette (Olympic Plates)

| Weight | Color | Hex Code |
|--------|-------|----------|
| 25 kg | Red | #9F0A1B |
| 20 kg | Blue | #01337B |
| 15 kg | Yellow | #DC9923 |
| 10 kg | Green | #007847 |
| 5 kg | White | #F5F5F5 |
| 2.5 kg | Red (small) | #C62828 |
| 1.25 kg | Silver | #9E9E9E |
| 0.5 kg | Chrome | #BDBDBD |

---

*This document will be updated as development continues.*
