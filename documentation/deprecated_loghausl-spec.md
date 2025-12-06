# StrongLog – Technische Spezifikation & Implementierungsplan

## Vision

Eine flexible, moderne Trainingsplanungs- und Tracking-App für Kraftsportler. Fokus auf schnelle, reibungslose Eingabe (Speech-to-Text, Smart-Buttons) statt umständlicher Dropdown-Menüs. Unterstützt verschiedene Trainingssysteme (5/3/1, Starting Strength, Conjugate Method, lineare Progression) und ermöglicht Usern, eigene Programme zu erstellen.

---

## Tech Stack

| Komponente | Technologie |
|------------|-------------|
| Backend | Ruby on Rails 8.1 |
| Datenbank | SQLite (Litestack für Production) |
| Frontend | Hotwire (Turbo + Stimulus) |
| Styling | Tailwind CSS |
| Speech-to-Text | Whisper.cpp via WebAssembly |
| PWA | Service Worker, IndexedDB für Offline |
| I18n | Rails I18n, Default: Deutsch |
| Native App (später) | Hotwire Native |

---

## Design-Prinzipien

### Visuelles Design

**Stil: Modern, Clean, Fitness-orientiert**

- **Dark Mode als Default** – schont Augen im Gym, sieht modern aus
- **Kontrastreiche Akzentfarben** – für CTAs und Fortschrittsanzeigen (z.B. Electric Blue, Neon Green)
- **Große Touch-Targets** – Minimum 48x48px, besser 56x56px für Gym-Nutzung
- **Card-basiertes Layout** – klare visuelle Hierarchie
- **Minimaler Chrome** – Fokus auf Content, nicht UI-Elemente
- **Micro-Animations** – Feedback bei Interaktionen (Check-Animation, Slide-Ins)

**Typografie**
- **Headlines**: Inter oder SF Pro Display, Bold
- **Body**: Inter oder System Font Stack
- **Zahlen**: Tabular Figures für alignte Gewichts-/Rep-Anzeigen

**Farbschema (Dark Mode)**
```
Background:       #0F0F0F (fast schwarz)
Surface:          #1A1A1A (Cards)
Surface Elevated: #252525 (Modals, Dropdowns)
Border:           #333333
Text Primary:     #FFFFFF
Text Secondary:   #A0A0A0
Accent Primary:   #3B82F6 (Blue 500)
Accent Success:   #10B981 (Green 500)
Accent Warning:   #F59E0B (Amber 500)
Accent Danger:    #EF4444 (Red 500)
```

**Farbschema (Light Mode)**
```
Background:       #F5F5F5
Surface:          #FFFFFF
Border:           #E5E5E5
Text Primary:     #171717
Text Secondary:   #737373
(Akzentfarben bleiben gleich)
```

**Komponenten-Beispiele**

```
┌─────────────────────────────────────┐
│  WOCHE 1 · TAG 1                    │
│  ─────────────────────────────────  │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 🏋️ Kniebeugen              │   │
│  │                             │   │
│  │  ┌─────┐ ┌─────┐ ┌─────┐   │   │
│  │  │ 65% │ │ 75% │ │ 85% │   │   │
│  │  │ 5×  │ │ 5×  │ │ 5+  │   │   │
│  │  │ ✓   │ │ ✓   │ │     │   │   │
│  │  └─────┘ └─────┘ └─────┘   │   │
│  │                             │   │
│  │  Training Max: 140 kg       │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 💪 BBB Kniebeugen           │   │
│  │     5×10 @ 70 kg            │   │
│  │     ○ ○ ○ ○ ○               │   │
│  └─────────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

**Quick-Input UI**
```
┌─────────────────────────────────────┐
│  Set 3 · Kniebeugen · 85%          │
│  ─────────────────────────────────  │
│                                     │
│  Gewicht                            │
│  ┌──────┐ ┌──────┐ ┌──────┐        │
│  │ 115  │ │ 117.5│ │ 120  │        │
│  └──────┘ └──────┘ └──────┘        │
│  ┌──────┐ ┌──────┐ ┌────────────┐  │
│  │ 122.5│ │ 125  │ │   Custom   │  │
│  └──────┘ └──────┘ └────────────┘  │
│                                     │
│  Wiederholungen                     │
│  ┌────┐ ┌────┐ ┌────┐ ┌────┐      │
│  │ 3  │ │ 4  │ │ 5  │ │ 6  │      │
│  └────┘ └────┘ └────┘ └────┘      │
│  ┌────┐ ┌────┐ ┌────┐ ┌────┐      │
│  │ 7  │ │ 8  │ │ 9  │ │ 10+│      │
│  └────┘ └────┘ └────┘ └────┘      │
│                                     │
│  ┌─────────────────────────────┐   │
│  │        ✓ Set loggen         │   │
│  └─────────────────────────────┘   │
└─────────────────────────────────────┘
```

### UX-Prinzipien

1. **Minimale Taps zum Ziel** – Häufigste Aktionen in max. 2 Taps erreichbar
2. **Kontext-sensitive Defaults** – System schlägt basierend auf Plan/Historie vor
3. **Fehlertoleranz** – Einfaches Undo, nachträgliches Editieren
4. **Progressive Disclosure** – Einfach starten, Komplexität bei Bedarf
5. **Offline-First Mindset** – Alle Kernfunktionen ohne Netz nutzbar

---

## Datenmodell

### ERD Übersicht

```
┌──────────────┐     ┌───────────────────┐     ┌──────────────────┐
│    User      │────<│  TrainingCycle    │────<│  PlannedWorkout  │
└──────────────┘     └───────────────────┘     └──────────────────┘
       │                     │                          │
       │              ┌──────┴──────┐                   │
       │              ▼             │                   ▼
       │     ┌────────────────┐    │          ┌──────────────┐
       │     │ProgramTemplate │    │          │  PlannedSet  │
       │     └────────────────┘    │          └──────────────┘
       │                           │                   │
       ▼                           │                   ▼
┌──────────────┐                   │          ┌──────────────┐
│ WorkoutLog   │───────────────────┘          │   Exercise   │
└──────────────┘                              └──────────────┘
       │                                             ▲
       ▼                                             │
┌──────────────┐                                     │
│  LoggedSet   │─────────────────────────────────────┘
└──────────────┘
```

### Tabellen-Definitionen

#### users
```ruby
create_table :users do |t|
  t.string :email, null: false, index: { unique: true }
  t.string :password_digest, null: false
  t.string :name
  t.string :locale, default: "de"
  t.string :unit_system, default: "metric"  # metric / imperial
  t.jsonb :preferences, default: {}
  t.timestamps
end
```

#### exercises
```ruby
create_table :exercises do |t|
  t.string :name, null: false
  t.string :name_en
  t.integer :category, null: false  # enum: compound, isolation, cardio
  t.integer :movement_pattern       # enum: push, pull, hinge, squat, lunge, carry, rotation
  t.jsonb :muscle_groups, default: []  # ["quadriceps", "glutes", "hamstrings"]
  t.jsonb :equipment, default: []      # ["barbell", "rack"]
  t.boolean :system_default, default: false
  t.references :user, foreign_key: true  # null für System-Übungen
  t.timestamps

  t.index [:name, :user_id], unique: true
end

# Join-Table für Alternativen (self-referential many-to-many)
create_table :exercise_alternatives do |t|
  t.references :exercise, null: false, foreign_key: true
  t.references :alternative, null: false, foreign_key: { to_table: :exercises }

  t.index [:exercise_id, :alternative_id], unique: true
end
```

#### program_templates
```ruby
create_table :program_templates do |t|
  t.string :name, null: false
  t.text :description
  t.jsonb :schema, null: false, default: {}  # DSL-Definition
  t.integer :duration_weeks, null: false
  t.boolean :system_default, default: false
  t.boolean :public, default: false  # User kann Template teilen
  t.references :user, foreign_key: true  # null für System-Templates
  t.timestamps
end
```

#### training_cycles
```ruby
create_table :training_cycles do |t|
  t.references :user, null: false, foreign_key: true
  t.references :program_template, foreign_key: true  # null für Ad-hoc
  t.string :name
  t.date :started_on, null: false
  t.date :ends_on
  t.jsonb :config, default: {}  # Training Max Werte, etc.
  t.integer :status, default: 0  # enum: active, completed, abandoned
  t.timestamps

  t.index [:user_id, :status]
end
```

#### planned_workouts
```ruby
create_table :planned_workouts do |t|
  t.references :training_cycle, null: false, foreign_key: true
  t.integer :week_number, null: false
  t.integer :day_number, null: false
  t.date :scheduled_for
  t.string :name  # "Squat Day", "Upper Body A"
  t.integer :status, default: 0  # enum: pending, completed, skipped, partial
  t.text :notes
  t.timestamps

  t.index [:training_cycle_id, :week_number, :day_number], unique: true
  t.index [:scheduled_for]
end
```

#### planned_sets
```ruby
create_table :planned_sets do |t|
  t.references :planned_workout, null: false, foreign_key: true
  t.references :exercise, null: false, foreign_key: true
  t.integer :order, null: false
  t.integer :set_type, default: 0  # enum: main, supplemental, accessory
  t.integer :sets, null: false
  t.integer :reps                  # null bei AMRAP
  t.string :rep_range              # "8-12"
  t.decimal :percentage            # von Training Max
  t.decimal :weight                # fixes Gewicht
  t.boolean :amrap, default: false
  t.text :notes
  t.timestamps

  t.index [:planned_workout_id, :order]
end
```

#### workout_logs
```ruby
create_table :workout_logs do |t|
  t.references :user, null: false, foreign_key: true
  t.references :planned_workout, foreign_key: true  # null für Ad-hoc
  t.datetime :started_at
  t.datetime :finished_at
  t.date :performed_on, null: false
  t.text :notes
  t.integer :rating  # 1-5 subjektive Bewertung
  t.jsonb :metadata, default: {}  # Gym, Dauer, etc.
  t.timestamps

  t.index [:user_id, :performed_on]
end
```

#### logged_sets
```ruby
create_table :logged_sets do |t|
  t.references :workout_log, null: false, foreign_key: true
  t.references :exercise, null: false, foreign_key: true
  t.references :planned_set, foreign_key: true  # Verknüpfung zum Plan
  t.integer :set_number, null: false
  t.decimal :weight, null: false
  t.integer :reps, null: false
  t.decimal :rpe  # 1-10
  t.decimal :estimated_1rm  # berechnet beim Speichern
  t.text :notes
  t.timestamps

  t.index [:workout_log_id, :set_number]
  t.index [:exercise_id, :created_at]  # für PR-Tracking
end
```

### Program Template Schema (DSL)

Templates werden als JSON gespeichert. Struktur:

```json
{
  "name": "5/3/1 BBB",
  "version": 1,
  "inputs": {
    "squat_tm": { "type": "weight", "label": "Squat Training Max", "required": true },
    "bench_tm": { "type": "weight", "label": "Bench Training Max", "required": true },
    "deadlift_tm": { "type": "weight", "label": "Deadlift Training Max", "required": true },
    "ohp_tm": { "type": "weight", "label": "OHP Training Max", "required": true }
  },
  "weeks": [
    {
      "week": 1,
      "name": "5s Week",
      "days": [
        {
          "day": 1,
          "name": "Squat Day",
          "exercises": [
            {
              "exercise_ref": "barbell_back_squat",
              "type": "main",
              "sets": [
                { "percentage": 65, "reps": 5, "of": "squat_tm" },
                { "percentage": 75, "reps": 5, "of": "squat_tm" },
                { "percentage": 85, "reps": "5+", "of": "squat_tm", "amrap": true }
              ]
            },
            {
              "exercise_ref": "barbell_back_squat",
              "type": "supplemental",
              "sets": [
                { "percentage": 50, "reps": 10, "of": "squat_tm", "repeat": 5 }
              ]
            },
            {
              "type": "accessory",
              "category": "pull",
              "sets": [{ "reps": "8-12", "repeat": 3 }],
              "note": "Wähle eine Zugübung"
            }
          ]
        }
      ]
    },
    {
      "week": 4,
      "name": "Deload",
      "deload": true,
      "days": [
        {
          "day": 1,
          "exercises": [
            {
              "exercise_ref": "barbell_back_squat",
              "type": "main",
              "sets": [
                { "percentage": 40, "reps": 5, "of": "squat_tm" },
                { "percentage": 50, "reps": 5, "of": "squat_tm" },
                { "percentage": 60, "reps": 5, "of": "squat_tm" }
              ]
            }
          ]
        }
      ]
    }
  ],
  "progression": {
    "after_cycle": {
      "squat_tm": "+2.5kg",
      "bench_tm": "+2.5kg",
      "deadlift_tm": "+5kg",
      "ohp_tm": "+2.5kg"
    }
  }
}
```

---

## Architektur-Prinzipien

### Rails-Konventionen

- **Convention over Configuration**: Keine Custom-Strukturen ohne guten Grund
- **Fat Models, Skinny Controllers**: Business-Logik in Models oder Service Objects
- **RESTful Design**: Ressourcen-orientierte Routes

### Schichten-Trennung

```
app/
├── controllers/     # HTTP-Handling, Params, Redirects
├── models/          # Validations, Associations, einfache Queries
├── services/        # Komplexe Business-Logik (> 10 Zeilen)
├── queries/         # Komplexe Datenbank-Abfragen
├── presenters/      # View-Logik, Formatierung
├── components/      # ViewComponents für wiederverwendbare UI
├── builders/        # Template → Planned Workouts Generierung
├── parsers/         # Speech-to-Text → strukturierte Daten
└── javascript/
    └── controllers/ # Stimulus Controllers
```

### Service Objects

**Wann Service Objects?**
- Logik involviert mehrere Models
- Externe API-Calls
- Komplexe Berechnungen
- Mehr als 10 Zeilen Logik

```ruby
# app/services/cycles/generator.rb
module Cycles
  class Generator
    def initialize(user:, template:, config:)
      @user = user
      @template = template
      @config = config
    end

    def call
      ActiveRecord::Base.transaction do
        cycle = create_cycle
        generate_planned_workouts(cycle)
        cycle
      end
    end

    private

    def create_cycle
      # ...
    end

    def generate_planned_workouts(cycle)
      # ...
    end
  end
end

# Aufruf
Cycles::Generator.new(user:, template:, config:).call
```

### Query Objects

```ruby
# app/queries/exercises/with_recent_max.rb
module Exercises
  class WithRecentMax
    def initialize(user:, since: 6.months.ago)
      @user = user
      @since = since
    end

    def call
      Exercise
        .joins(logged_sets: :workout_log)
        .where(workout_logs: { user_id: @user.id, performed_on: @since.. })
        .select("exercises.*, MAX(logged_sets.estimated_1rm) as best_e1rm")
        .group("exercises.id")
        .order("best_e1rm DESC")
    end
  end
end
```

### User Scoping (Security)

```ruby
class ApplicationController < ActionController::Base
  private

  def scoped
    @scoped ||= UserScope.new(current_user)
  end
end

# app/models/user_scope.rb
class UserScope
  def initialize(user)
    @user = user
  end

  def workout_logs
    @user.workout_logs
  end

  def training_cycles
    @user.training_cycles
  end

  def exercises
    Exercise.where(user_id: [nil, @user.id])
  end

  # ... etc
end

# Verwendung im Controller
def index
  @workouts = scoped.workout_logs.recent
end
```

---

## Speech-to-Text System

### Architektur

```
┌─────────────┐     ┌──────────────┐     ┌────────────────┐     ┌──────────────┐
│ Audio       │────>│ Whisper.cpp  │────>│ Text Parser    │────>│ Review UI    │
│ Recording   │     │ (WASM)       │     │ (LLM-assisted) │     │              │
└─────────────┘     └──────────────┘     └────────────────┘     └──────────────┘
       │                                          │
       │ Offline                                  │ Online (optional)
       ▼                                          ▼
┌─────────────────┐                     ┌─────────────────┐
│ IndexedDB Queue │                     │ OpenAI API      │
└─────────────────┘                     │ (fallback)      │
                                        └─────────────────┘
```

### Flexible Sprach-Erkennung

Der Parser soll verschiedene natürliche Formulierungen verstehen:

```
Input-Beispiele:
- "Kniebeugen 100 Kilo 5 5 5 3"
- "Bankdrücken, drei Sätze à zehn mit 80"
- "Kreuzheben 140 für 5, dann 120 für 8 8 8"
- "5 mal 10 Klimmzüge"
- "Schulterdrücken 50 Kilo, 8, 8, 7, 6"

Output:
{
  "exercises": [
    {
      "name": "Kniebeugen",
      "matched_exercise_id": 42,
      "confidence": 0.95,
      "sets": [
        { "weight": 100, "reps": 5 },
        { "weight": 100, "reps": 5 },
        { "weight": 100, "reps": 5 },
        { "weight": 100, "reps": 3 }
      ]
    }
  ]
}
```

### Parser-Strategie

1. **Whisper Transkription** → Rohtext
2. **Preprocessing**: Zahlen-Normalisierung ("drei" → 3)
3. **Exercise Matching**: Fuzzy-Search gegen Exercise-Liste
4. **Structure Extraction**: 
   - Regex für einfache Patterns
   - LLM-Call für komplexe/unklare Fälle
5. **Confidence Scoring**: User sieht, wo System unsicher ist
6. **Review UI**: Bearbeiten vor Speichern

### Offline-Handling

```javascript
// Stimulus Controller
class SpeechInputController extends Controller {
  async transcribe(audioBlob) {
    if (this.whisperReady) {
      return await this.whisperTranscribe(audioBlob);
    } else {
      // Queue for later
      await this.queueForSync(audioBlob);
      return { pending: true };
    }
  }

  async queueForSync(audioBlob) {
    const db = await openDB('stronglog', 1);
    await db.put('audioQueue', {
      id: crypto.randomUUID(),
      audio: audioBlob,
      timestamp: Date.now()
    });
  }
}
```

---

## Template Editor (Visual Builder)

### Features

- Drag & Drop für Wochen, Tage, Übungen
- Vordefinierte Set-Schemata als Bausteine
- Prozent-basiert oder fixes Gewicht
- AMRAP-Toggle
- Accessory-Slots mit Kategorie-Vorgabe
- Live-Preview des generierten Plans
- Max. 26 Wochen (6 Monate)

### UI-Konzept

```
┌─────────────────────────────────────────────────────────────┐
│  Template: Mein Conjugate Plan                    [Speichern]│
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌─────────────────┐  ┌─────────────────────────────────┐  │
│  │ BAUSTEINE       │  │ WOCHENPLAN                       │  │
│  │                 │  │                                  │  │
│  │ ┌─────────────┐ │  │ Woche 1: Max Effort Upper        │  │
│  │ │ 5/3/1 Sets  │ │  │ ┌────────────────────────────┐  │  │
│  │ └─────────────┘ │  │ │ Tag 1: ME Bench             │  │  │
│  │ ┌─────────────┐ │  │ │  • Bench: Work to 1RM      │  │  │
│  │ │ 5×5 @ %     │ │  │ │  • Triceps: 4×10-12        │  │  │
│  │ └─────────────┘ │  │ │  • Back: 4×10-12           │  │  │
│  │ ┌─────────────┐ │  │ └────────────────────────────┘  │  │
│  │ │ Work to Max │ │  │ ┌────────────────────────────┐  │  │
│  │ └─────────────┘ │  │ │ Tag 2: DE Lower            │  │  │
│  │ ┌─────────────┐ │  │ │  • Box Squat: 10×2 @ 50%   │  │  │
│  │ │ AMRAP       │ │  │ │  • ...                     │  │  │
│  │ └─────────────┘ │  │ └────────────────────────────┘  │  │
│  │                 │  │                                  │  │
│  │ ÜBUNGEN        │  │ [+ Tag hinzufügen]               │  │
│  │ ┌─────────────┐ │  │                                  │  │
│  │ │ 🔍 Suchen   │ │  │ [+ Woche hinzufügen]            │  │
│  │ └─────────────┘ │  │                                  │  │
│  │  Squat          │  └─────────────────────────────────┘  │
│  │  Bench Press    │                                       │
│  │  Deadlift       │  ┌─────────────────────────────────┐  │
│  │  ...            │  │ PREVIEW                          │  │
│  └─────────────────┘  │ Woche 1, Tag 1 mit deinen TMs:  │  │
│                       │  Bench: 100kg → 50, 60, 70...    │  │
│                       └─────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

---

## Code-Style & Linting

### Ruby
- **Rubocop** mit Rails-Cops
- Max 100 Zeichen pro Zeile
- Guard Clauses bevorzugen
- Keine `unless` mit `else`

### JavaScript
- **ESLint** + **Prettier**
- Stimulus Controller pro Verantwortlichkeit
- Keine jQuery

### CSS
- **Tailwind CSS**
- Komponenten-Styles in ViewComponents
- Keine `!important`

---

## Testing-Strategie

### Test-Pyramide

```
         /\
        /  \     System Tests – ~10%
       /────\    Kritische User Journeys
      /      \
     /────────\  Request/Integration – ~30%
    /          \ Controller, API Specs
   /────────────\
  /              \ Unit Tests – ~60%
 /________________\ Models, Services, Queries
```

### Frameworks

- **RSpec**
- **FactoryBot** + **Faker**
- **Shoulda Matchers**
- **Capybara** + **Playwright**
- **SimpleCov** (Minimum: 80%)

### Test-Beispiele

**Model Spec**
```ruby
RSpec.describe Exercise, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
  end

  describe "#alternatives_for_equipment" do
    let(:pullup) { create(:exercise, :pullup, equipment: ["pullup_bar"]) }
    let(:lat_pulldown) { create(:exercise, :lat_pulldown) }

    before { pullup.alternatives << lat_pulldown }

    it "returns alternatives when equipment unavailable" do
      expect(pullup.alternatives_for_equipment(available: ["cable_machine"]))
        .to include(lat_pulldown)
    end
  end
end
```

**Service Spec**
```ruby
RSpec.describe Cycles::Generator do
  let(:user) { create(:user) }
  let(:template) { create(:program_template, :five_three_one) }
  let(:config) { { squat_tm: 140, bench_tm: 100, deadlift_tm: 180, ohp_tm: 70 } }

  subject { described_class.new(user:, template:, config:).call }

  it "creates correct number of planned workouts" do
    cycle = subject
    expect(cycle.planned_workouts.count).to eq(16)
  end

  it "calculates weights from training max" do
    cycle = subject
    first_set = cycle.planned_workouts.first.planned_sets.first
    expect(first_set.weight).to eq(91) # 65% of 140
  end
end
```

**System Spec**
```ruby
RSpec.describe "Logging a workout via speech", type: :system, js: true do
  let(:user) { create(:user) }
  let(:cycle) { create(:training_cycle, :with_planned_workouts, user: user) }

  before { sign_in user }

  it "parses speech input and creates logged sets" do
    visit workout_log_path(cycle.planned_workouts.first)

    click_button "Spracheingabe"
    # Simulate speech input
    fill_in "speech_transcript", with: "Kniebeugen 100 Kilo 5 5 5"
    click_button "Verarbeiten"

    expect(page).to have_content("Kniebeugen")
    expect(page).to have_content("100 kg")
    expect(page).to have_content("3 Sets erkannt")

    click_button "Speichern"

    expect(user.logged_sets.count).to eq(3)
  end
end
```

### Was muss getestet werden?

| Komponente | Pflicht | Nice-to-have |
|------------|---------|--------------|
| Model Validations | ✅ | |
| Model Associations | ✅ | |
| Service Objects (alle Pfade) | ✅ | |
| Query Objects | ✅ | |
| Controller (happy path + auth) | ✅ | Edge cases |
| Speech Parser | ✅ | |
| Template Schema Parser | ✅ | |
| Stimulus Controllers | | ✅ |
| System Tests (kritische Flows) | ✅ | |

---

## Fehlerbehandlung

### Custom Errors

```ruby
# app/errors/application_error.rb
class ApplicationError < StandardError
  attr_reader :code, :details

  def initialize(message, code: nil, details: {})
    super(message)
    @code = code
    @details = details
  end
end

module Cycles
  class ValidationError < ApplicationError; end
  class TemplateParseError < ApplicationError; end
end

module Speech
  class TranscriptionError < ApplicationError; end
  class ParseError < ApplicationError; end
end
```

### Controller Handling

```ruby
class ApplicationController < ActionController::Base
  rescue_from ApplicationError, with: :handle_application_error

  private

  def handle_application_error(error)
    respond_to do |format|
      format.html { redirect_back fallback_location: root_path, alert: error.message }
      format.turbo_stream { render_flash_error(error.message) }
      format.json { render json: { error: error.message }, status: :unprocessable_entity }
    end
  end
end
```

---

## Performance-Guidelines

### Datenbank
- **Eager Loading**: `includes` bei N+1
- **Indizes**: Foreign Keys + häufig gefilterte Spalten
- **Counter Caches** für gezählte Assoziationen

### Frontend
- **Turbo Frames** für partielle Updates
- **Lazy Loading** für Charts
- **Debounce** auf Sucheingaben

---

## Security

- **Brakeman** im CI
- **Strong Parameters**
- **Scoped Queries** via UserScope
- **CSRF-Protection** aktiv
- **CSP** konfiguriert

---

## Git Workflow

### Branches
```
main
├── develop
│   ├── feature/cycle-generator
│   ├── feature/speech-input
│   └── fix/workout-validation
```

### Commit-Messages
```
type(scope): kurze beschreibung

Types: feat, fix, refactor, test, docs, chore
```

### PR Checklist
- [ ] Tests vorhanden und grün
- [ ] Rubocop ohne Fehler
- [ ] Coverage nicht gesunken
- [ ] I18n-Keys für User-facing Strings
- [ ] Keine Secrets im Code

---

## CI/CD

```yaml
name: CI
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
        with: { bundler-cache: true }
      - run: bin/rails db:setup
      - run: bundle exec rspec
      - uses: codecov/codecov-action@v3

  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: ruby/setup-ruby@v1
      - run: bundle exec rubocop
      - run: bundle exec brakeman -q
```

---

## Implementierungs-Phasen

### Phase 1: Foundation (Woche 1-2)
- [ ] Rails 8.1 Setup (SQLite, Hotwire, PWA-Manifest)
- [ ] Authentication (Rails 8 Generator)
- [ ] I18n Setup (de.yml)
- [ ] Design System: Tailwind Config, Dark Mode, Basis-Komponenten
- [ ] Exercise Seed (~150 Übungen mit Kategorien)
- [ ] Alternatives-Mapping

### Phase 2: Trainingsplan-Engine (Woche 3-4)
- [ ] Template Schema Parser
- [ ] Training Max Calculator
- [ ] Cycle Generator Service
- [ ] Vordefinierte Templates (5/3/1, Starting Strength, Linear)
- [ ] UI: Zyklus starten, Übersicht

### Phase 3: Workout-Logging Manual (Woche 5-6)
- [ ] Workout-Ansicht mit Plan
- [ ] Quick-Input UI (große Buttons, Smart Defaults)
- [ ] Tap-to-complete für Sets
- [ ] Ad-hoc Workout Support
- [ ] Set-Gruppierung

### Phase 4: Visual Template Builder (Woche 7-8)
- [ ] Drag & Drop Week/Day Editor
- [ ] Set-Schema Bausteine
- [ ] Exercise Search & Add
- [ ] Live Preview
- [ ] Template speichern & teilen

### Phase 5: Speech-to-Text (Woche 9-10)
- [ ] Whisper.cpp WASM Integration
- [ ] Audio Recording
- [ ] Flexible Parser (LLM-assisted)
- [ ] Review & Korrektur UI
- [ ] Offline Queue

### Phase 6: Dashboard & Analytics (Woche 11-12)
- [ ] E1RM Berechnung
- [ ] Progress Charts (Chart.js)
- [ ] Exercise Overview mit Best E1RM
- [ ] PR Tracking
- [ ] Konfigurierbarer Zeitraum

### Phase 7: Polish & PWA (Woche 13-14)
- [ ] Service Worker
- [ ] Background Sync
- [ ] Offline-Indikatoren
- [ ] Performance-Optimierung
- [ ] Mobile UI Polish

---

## Post-MVP Roadmap

- CSV/JSON Export & Import
- Historische Logbuch-Digitalisierung (OCR)
- Rest-Timer
- Hotwire Native (iOS/Android)
- RPE-basierte Auto-Regulation
- Exercise-Alternative Vorschläge im Workout
- Social Features (Template sharing)

---

## Anhang: Exercise Seed Kategorien

**Movement Patterns**
- Push (horizontal/vertical)
- Pull (horizontal/vertical)
- Squat
- Hinge
- Lunge
- Carry
- Rotation

**Equipment**
- Barbell
- Dumbbell
- Kettlebell
- Cable
- Machine
- Bodyweight
- Bands
- Specialty (SSB, Trap Bar, etc.)

**Muscle Groups**
- Chest, Back, Shoulders
- Biceps, Triceps, Forearms
- Quadriceps, Hamstrings, Glutes
- Calves, Abs, Obliques
- Traps, Lats, Rhomboids