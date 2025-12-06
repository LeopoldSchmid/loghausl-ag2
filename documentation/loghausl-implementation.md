# loghausl – Schritt-für-Schritt Implementierungsplan

## Philosophie

**Design-First, Mobile-First**: Wir bauen zuerst das visuelle Grundgerüst mit echtem Look & Feel. Jeder Schritt wird durch ein Quality Gate freigegeben, bevor der nächste beginnt. So validieren wir früh, ob UX und Design stimmen.

---

## Übersicht der Schritte

```
┌─────────────────────────────────────────────────────────────────┐
│  PHASE A: DESIGN FOUNDATION                                     │
├─────────────────────────────────────────────────────────────────┤
│  Step 1: Projekt-Setup & Design System                          │
│  Step 2: Mobile Shell & Navigation                              │
│  Step 3: Core Screen Layouts (Static Mockups)                   │
│  Step 4: Interaktive Komponenten-Bibliothek                     │
├─────────────────────────────────────────────────────────────────┤
│  PHASE B: CORE DATA & AUTH                                      │
├─────────────────────────────────────────────────────────────────┤
│  Step 5: Datenmodell & Migrations                               │
│  Step 6: Authentication Flow                                    │
│  Step 7: Exercise Seed & Management                             │
├─────────────────────────────────────────────────────────────────┤
│  PHASE C: TRAINING PLANNING                                     │
├─────────────────────────────────────────────────────────────────┤
│  Step 8: Program Templates (System-Defaults)                    │
│  Step 9: Cycle Generator                                        │
│  Step 10: Workout-Ansicht (Plan)                                │
├─────────────────────────────────────────────────────────────────┤
│  PHASE D: WORKOUT LOGGING                                       │
├─────────────────────────────────────────────────────────────────┤
│  Step 11: Manual Logging (Quick-Input UI)                       │
│  Step 12: Ad-hoc Workouts                                       │
│  Step 13: Speech-to-Text Integration                            │
├─────────────────────────────────────────────────────────────────┤
│  PHASE E: ANALYTICS & PROGRESS                                  │
├─────────────────────────────────────────────────────────────────┤
│  Step 14: E1RM Berechnung & PR Tracking                         │
│  Step 15: Dashboard & Charts                                    │
├─────────────────────────────────────────────────────────────────┤
│  PHASE F: ADVANCED FEATURES                                     │
├─────────────────────────────────────────────────────────────────┤
│  Step 16: Visual Template Builder                               │
│  Step 17: PWA & Offline                                         │
│  Step 18: Polish & Launch Prep                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

# PHASE A: DESIGN FOUNDATION

## Step 1: Projekt-Setup & Design System

### Ziel
Rails-App mit komplettem Design System aufsetzen. Noch keine Funktionalität, nur das visuelle Fundament.

### Tasks

1. **Rails 8.1 App generieren**
   ```bash
   rails new loghausl --css=tailwind --javascript=esbuild --database=sqlite3
   ```

2. **Tailwind Config erweitern**
   - Custom Color Palette (Dark/Light Mode)
   - Custom Font Stack
   - Spacing Scale für Touch-Targets
   - Animation Utilities

3. **Design Tokens definieren**
   ```css
   /* app/assets/stylesheets/design-tokens.css */
   :root {
     --color-bg: #0F0F0F;
     --color-surface: #1A1A1A;
     --color-surface-elevated: #252525;
     --color-border: #333333;
     --color-text-primary: #FFFFFF;
     --color-text-secondary: #A0A0A0;
     --color-accent: #3B82F6;
     --color-success: #10B981;
     --color-warning: #F59E0B;
     --color-danger: #EF4444;
     
     --spacing-touch-min: 48px;
     --radius-card: 12px;
     --radius-button: 8px;
   }
   
   [data-theme="light"] {
     --color-bg: #F5F5F5;
     --color-surface: #FFFFFF;
     /* ... */
   }
   ```

4. **Basis-Layout erstellen**
   - Mobile-First Viewport
   - Safe Area Insets (für Notch/Home Indicator)
   - Dark Mode als Default

5. **Typography Scale**
   - Headline Styles (H1-H4)
   - Body Text
   - Labels & Captions
   - Tabular Numbers für Gewichte/Reps

### Deliverables
- [ ] Leere Rails-App läuft
- [ ] Tailwind mit Custom Config
- [ ] Design Tokens CSS
- [ ] Basis-Layout Template
- [ ] Dokumentierte Farbpalette

### Quality Gate 1
**Review-Fragen:**
- Sieht das Farbschema modern und fitness-orientiert aus?
- Ist Dark Mode als Default korrekt?
- Sind die Touch-Target-Größen definiert (min 48px)?
- Funktioniert Light/Dark Mode Toggle?

**Demo:** Leere Seite mit korrektem Farbschema, Font, Dark Mode.

---

## Step 2: Mobile Shell & Navigation

### Ziel
App-Shell mit Bottom Navigation, Header und grundlegender Seitenstruktur. Seiten sind noch leer, aber Navigation funktioniert.

### Tasks

1. **Bottom Navigation Bar**
   ```
   ┌─────────────────────────────────────┐
   │                                     │
   │         (Content Area)              │
   │                                     │
   ├─────────────────────────────────────┤
   │  🏠      📋      ➕      📊      ⚙️  │
   │ Home   Pläne  Logging  Stats  Settings│
   └─────────────────────────────────────┘
   ```

2. **Header Component**
   - Titel (kontextabhängig)
   - Optional: Back-Button
   - Optional: Action-Buttons (rechts)

3. **Page Transitions**
   - Turbo Drive für Navigation
   - Subtle Slide-Animation

4. **Placeholder Pages**
   - `/` – Dashboard (Home)
   - `/plans` – Trainingspläne
   - `/log` – Workout loggen
   - `/stats` – Statistiken
   - `/settings` – Einstellungen

5. **Responsive Breakpoints**
   - Mobile: Bottom Nav
   - Tablet/Desktop: Sidebar Navigation

### Deliverables
- [ ] Bottom Navigation Component
- [ ] Header Component
- [ ] 5 Placeholder-Seiten
- [ ] Navigation funktioniert (Turbo)
- [ ] Active State in Nav

### Quality Gate 2
**Review-Fragen:**
- Fühlt sich die Navigation nativ/app-like an?
- Sind Touch-Targets groß genug?
- Ist der aktive Tab klar erkennbar?
- Funktioniert Back-Navigation sinnvoll?

**Demo:** Durch alle 5 Tabs navigieren, Active States zeigen.

---

## Step 3: Core Screen Layouts (Static Mockups)

### Ziel
Alle Hauptscreens als statische Layouts mit Dummy-Daten. Keine echte Datenbank, nur hardcoded Content. Ziel: Visuelles Feedback zum gesamten User Flow.

### Tasks

1. **Dashboard (Home)**
   ```
   ┌─────────────────────────────────────┐
   │  Hallo, Leopold              [👤]   │
   ├─────────────────────────────────────┤
   │                                     │
   │  AKTUELLER ZYKLUS                   │
   │  ┌─────────────────────────────┐   │
   │  │ 5/3/1 BBB – Woche 2        │   │
   │  │ Nächstes Workout: Squat Day │   │
   │  │ [Workout starten →]         │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  LETZTE WORKOUTS                    │
   │  ┌─────────────────────────────┐   │
   │  │ Mo, 28.10. – Bench Day     │   │
   │  │ 45 min · 12 Sets · 3.2t    │   │
   │  └─────────────────────────────┘   │
   │  ┌─────────────────────────────┐   │
   │  │ Fr, 25.10. – Deadlift Day  │   │
   │  │ 52 min · 15 Sets · 4.1t    │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  PERSÖNLICHE REKORDE (30 Tage)     │
   │  🏆 Kreuzheben: 180kg (E1RM)       │
   │  🏆 Kniebeugen: 155kg (E1RM)       │
   │                                     │
   └─────────────────────────────────────┘
   ```

2. **Workout-Ansicht (geplant)**
   ```
   ┌─────────────────────────────────────┐
   │  ← Woche 2, Tag 1        [Start]   │
   ├─────────────────────────────────────┤
   │                                     │
   │  KNIEBEUGEN (Main)                  │
   │  Training Max: 140 kg               │
   │  ┌───────┐ ┌───────┐ ┌───────┐     │
   │  │  65%  │ │  75%  │ │  85%  │     │
   │  │ 91 kg │ │105 kg │ │119 kg │     │
   │  │  5×   │ │  5×   │ │  5+   │     │
   │  │  ○    │ │  ○    │ │  ○    │     │
   │  └───────┘ └───────┘ └───────┘     │
   │                                     │
   │  ─────────────────────────────────  │
   │                                     │
   │  KNIEBEUGEN (BBB)                   │
   │  5×10 @ 70 kg                       │
   │  ○ ○ ○ ○ ○                          │
   │                                     │
   │  ─────────────────────────────────  │
   │                                     │
   │  ACCESSORY: Pull                    │
   │  [Übung wählen ▼]                   │
   │  4×8-12                             │
   │                                     │
   └─────────────────────────────────────┘
   ```

3. **Quick-Input Modal**
   ```
   ┌─────────────────────────────────────┐
   │  Set 3 · Kniebeugen                 │
   │  Geplant: 119 kg × 5+               │
   ├─────────────────────────────────────┤
   │                                     │
   │  GEWICHT                            │
   │  ┌──────┐ ┌──────┐ ┌──────┐        │
   │  │ 115  │ │117.5 │ │ 120  │        │
   │  └──────┘ └──────┘ └──────┘        │
   │  ┌──────┐ ┌──────┐ ┌──────────┐    │
   │  │122.5 │ │ 125  │ │  Andere  │    │
   │  └──────┘ └──────┘ └──────────┘    │
   │                                     │
   │  WIEDERHOLUNGEN                     │
   │  ┌────┐┌────┐┌────┐┌────┐┌────┐   │
   │  │ 3  ││ 4  ││ 5  ││ 6  ││ 7  │   │
   │  └────┘└────┘└────┘└────┘└────┘   │
   │  ┌────┐┌────┐┌────┐┌────┐┌────┐   │
   │  │ 8  ││ 9  ││ 10 ││ 11 ││ 12+│   │
   │  └────┘└────┘└────┘└────┘└────┘   │
   │                                     │
   │  RPE (optional)                     │
   │  ┌──┐┌──┐┌──┐┌──┐┌──┐┌──┐         │
   │  │6 ││7 ││8 ││9 ││9.5│10│         │
   │  └──┘└──┘└──┘└──┘└──┘└──┘         │
   │                                     │
   │  ┌─────────────────────────────┐   │
   │  │       ✓ SET SPEICHERN       │   │
   │  └─────────────────────────────┘   │
   └─────────────────────────────────────┘
   ```

4. **Speech Input Screen**
   ```
   ┌─────────────────────────────────────┐
   │  ← Spracheingabe                    │
   ├─────────────────────────────────────┤
   │                                     │
   │                                     │
   │           ┌───────────┐             │
   │           │           │             │
   │           │    🎤     │             │
   │           │           │             │
   │           └───────────┘             │
   │         Aufnahme läuft...           │
   │              0:05                   │
   │                                     │
   │  ─────────────────────────────────  │
   │                                     │
   │  ERKANNT:                           │
   │  ┌─────────────────────────────┐   │
   │  │ Kniebeugen                  │   │
   │  │ 100 kg: 5, 5, 5             │   │
   │  │ [Bearbeiten]                │   │
   │  └─────────────────────────────┘   │
   │  ┌─────────────────────────────┐   │
   │  │ Beinpresse                  │   │
   │  │ 150 kg: 10, 10, 10, 10      │   │
   │  │ [Bearbeiten]                │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  ┌─────────────────────────────┐   │
   │  │       ALLES SPEICHERN       │   │
   │  └─────────────────────────────┘   │
   └─────────────────────────────────────┘
   ```

5. **Stats Dashboard**
   ```
   ┌─────────────────────────────────────┐
   │  Statistiken          [6M ▼]       │
   ├─────────────────────────────────────┤
   │                                     │
   │  E1RM ENTWICKLUNG                   │
   │  ┌─────────────────────────────┐   │
   │  │     📈 Chart Area           │   │
   │  │   (Kniebeugen selected)     │   │
   │  └─────────────────────────────┘   │
   │  [Squat] [Bench] [Dead] [OHP]      │
   │                                     │
   │  ─────────────────────────────────  │
   │                                     │
   │  ALLE ÜBUNGEN (Best E1RM)           │
   │  ┌─────────────────────────────┐   │
   │  │ Kreuzheben          185 kg │   │
   │  │ ████████████████████ +5kg  │   │
   │  └─────────────────────────────┘   │
   │  ┌─────────────────────────────┐   │
   │  │ Kniebeugen          155 kg │   │
   │  │ ████████████████░░░ +2.5kg │   │
   │  └─────────────────────────────┘   │
   │  ┌─────────────────────────────┐   │
   │  │ Bankdrücken         110 kg │   │
   │  │ ██████████████░░░░░ =      │   │
   │  └─────────────────────────────┘   │
   │                                     │
   └─────────────────────────────────────┘
   ```

6. **Neuen Zyklus starten**
   ```
   ┌─────────────────────────────────────┐
   │  ← Neuer Trainingszyklus            │
   ├─────────────────────────────────────┤
   │                                     │
   │  PROGRAMM WÄHLEN                    │
   │  ┌─────────────────────────────┐   │
   │  │ ● 5/3/1 BBB                 │   │
   │  │   4 Wochen · 4 Tage/Woche   │   │
   │  └─────────────────────────────┘   │
   │  ┌─────────────────────────────┐   │
   │  │ ○ 5/3/1 FSL                 │   │
   │  │   4 Wochen · 4 Tage/Woche   │   │
   │  └─────────────────────────────┘   │
   │  ┌─────────────────────────────┐   │
   │  │ ○ Starting Strength         │   │
   │  │   Laufend · 3 Tage/Woche    │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  ─────────────────────────────────  │
   │                                     │
   │  TRAINING MAX EINGEBEN              │
   │  (85% deines 1RM)                   │
   │                                     │
   │  Kniebeugen     [    140    ] kg   │
   │  Bankdrücken    [    100    ] kg   │
   │  Kreuzheben     [    180    ] kg   │
   │  Schulterdr.    [     70    ] kg   │
   │                                     │
   │  ┌─────────────────────────────┐   │
   │  │      ZYKLUS ERSTELLEN       │   │
   │  └─────────────────────────────┘   │
   └─────────────────────────────────────┘
   ```

7. **Settings Screen**
   ```
   ┌─────────────────────────────────────┐
   │  Einstellungen                      │
   ├─────────────────────────────────────┤
   │                                     │
   │  PROFIL                             │
   │  ┌─────────────────────────────┐   │
   │  │ Name             Leopold    │   │
   │  │ E-Mail      leo@example.de  │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  EINHEITEN                          │
   │  ┌─────────────────────────────┐   │
   │  │ Gewicht    [kg ●] [lbs ○]   │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  DARSTELLUNG                        │
   │  ┌─────────────────────────────┐   │
   │  │ Dark Mode           [● ON]  │   │
   │  │ Sprache            [DE ▼]   │   │
   │  └─────────────────────────────┘   │
   │                                     │
   │  DATEN                              │
   │  ┌─────────────────────────────┐   │
   │  │ [Export als JSON]           │   │
   │  │ [Alle Daten löschen]        │   │
   │  └─────────────────────────────┘   │
   │                                     │
   └─────────────────────────────────────┘
   ```

### Deliverables
- [ ] Dashboard Screen (static)
- [ ] Workout-Ansicht Screen (static)
- [ ] Quick-Input Modal (static)
- [ ] Speech-Input Screen (static)
- [ ] Stats Dashboard (static)
- [ ] Zyklus-Erstellung Screen (static)
- [ ] Settings Screen (static)
- [ ] Plan-Liste Screen (static)

### Quality Gate 3
**Review-Fragen:**
- Ist der User Flow logisch und intuitiv?
- Sehen die Screens konsistent aus?
- Sind die wichtigsten Aktionen prominent?
- Fühlt sich die App "fertig" an (auch wenn nichts funktioniert)?
- Ist die Informationsdichte angemessen (nicht überladen)?

**Demo:** Kompletter Walkthrough durch alle Screens mit Dummy-Daten.

---

## Step 4: Interaktive Komponenten-Bibliothek

### Ziel
Alle wiederverwendbaren UI-Komponenten als Stimulus-Controller mit echtem Verhalten. Noch keine Backend-Anbindung.

### Tasks

1. **Button Component**
   - Primary, Secondary, Danger Variants
   - Loading State
   - Disabled State
   - Icon Support

2. **Card Component**
   - Standard Card
   - Selectable Card (Radio-Style)
   - Expandable Card

3. **Quick-Input Buttons**
   - Weight Selector (Grid)
   - Rep Selector (Grid)
   - Custom Input Fallback
   - Haptic Feedback (wo supported)

4. **Set-Completion Indicator**
   - Tap to complete
   - Long-press to edit
   - Visual Feedback (Check Animation)

5. **Bottom Sheet Modal**
   - Slide-up Animation
   - Drag to dismiss
   - Backdrop

6. **Form Components**
   - Text Input (mit Label)
   - Number Input (mit +/- Buttons)
   - Select/Dropdown
   - Toggle Switch
   - Segmented Control

7. **Chart Placeholder**
   - Chart.js Integration
   - Responsive Container
   - Touch-friendly Tooltips

8. **Toast/Flash Messages**
   - Success, Error, Info
   - Auto-dismiss
   - Swipe to dismiss

9. **Empty States**
   - Keine Workouts
   - Kein aktiver Zyklus
   - Keine Statistiken

### Deliverables
- [ ] Alle Components als ViewComponents
- [ ] Stimulus Controllers für Interaktivität
- [ ] Component Preview Page (`/components`)
- [ ] Dokumentation der Component API

### Quality Gate 4
**Review-Fragen:**
- Fühlen sich die Interaktionen smooth an?
- Ist das Feedback bei Aktionen klar?
- Sind die Komponenten konsistent?
- Funktionieren Animationen flüssig?

**Demo:** Component Library Page durchgehen, alle Interaktionen zeigen.

---

# PHASE B: CORE DATA & AUTH

## Step 5: Datenmodell & Migrations

### Ziel
Komplettes Datenmodell implementieren. Models mit Validierungen und Associations.

### Tasks
1. Alle Migrations erstellen (siehe Hauptspezifikation)
2. Models mit Validierungen
3. Associations definieren
4. Basis-Scopes
5. Model Specs

### Deliverables
- [ ] Alle Migrations
- [ ] Alle Models mit Validierungen
- [ ] Model Specs (100% Coverage)
- [ ] Seeds für Development

### Quality Gate 5
**Review:** 
- Migrations reversibel?
- Alle Associations korrekt?
- Validierungen vollständig?
- Tests grün?

---

## Step 6: Authentication Flow

### Ziel
User können sich registrieren, anmelden, abmelden.

### Tasks
1. Rails 8 Authentication Generator
2. Registration Flow
3. Login Flow
4. Session Management
5. Password Reset (optional für MVP)
6. UI in Design System integrieren

### Deliverables
- [ ] Registration Page
- [ ] Login Page
- [ ] Logout Funktion
- [ ] Session Handling
- [ ] Auth Specs

### Quality Gate 6
**Review:**
- Sehen Auth-Screens konsistent aus?
- Funktioniert Registration → Login → Dashboard?
- Sind geschützte Routen wirklich geschützt?

---

## Step 7: Exercise Seed & Management

### Ziel
~150 Übungen mit Kategorisierung. Admin kann Übungen verwalten, User können eigene erstellen.

### Tasks
1. Exercise Seed Data (YAML/JSON)
2. Seed Task
3. Exercise CRUD (Admin)
4. User Custom Exercises
5. Alternative-Mapping
6. Exercise Search (mit Fuzzy)

### Deliverables
- [ ] Seed mit 150+ Übungen
- [ ] Kategorisierung komplett
- [ ] Alternatives gemappt
- [ ] Search funktioniert
- [ ] Specs

### Quality Gate 7
**Review:**
- Sind die wichtigsten Übungen vorhanden?
- Funktioniert die Kategorisierung?
- Sind Alternatives sinnvoll?

---

# PHASE C: TRAINING PLANNING

## Step 8: Program Templates (System-Defaults)

### Ziel
Vordefinierte Templates (5/3/1, Starting Strength, etc.) als JSON-Schema.

### Tasks
1. Template Schema Validator
2. 5/3/1 Varianten (Original, BBB, FSL)
3. Starting Strength
4. Simple Linear Progression
5. Template Selection UI

### Deliverables
- [ ] Schema Validator Service
- [ ] 4-5 System Templates
- [ ] Template Detail View
- [ ] Specs für Schema Parser

### Quality Gate 8
**Review:**
- Sind die Templates korrekt (stimmen Prozente, Sets, Reps)?
- Ist die Template-Auswahl UI klar?

---

## Step 9: Cycle Generator

### Ziel
Aus Template + Config → geplante Workouts generieren.

### Tasks
1. Cycles::Generator Service
2. Training Max Input UI
3. Planned Workouts erstellen
4. Planned Sets erstellen
5. Cycle Overview UI

### Deliverables
- [ ] Generator Service
- [ ] Zyklus-Erstellung Flow (UI)
- [ ] Cycle Dashboard Integration
- [ ] Specs

### Quality Gate 9
**Review:**
- Werden Workouts korrekt generiert?
- Stimmen die berechneten Gewichte?
- Wird Deload-Woche korrekt eingeplant?

**Demo:** 5/3/1 Zyklus erstellen, Workouts durchklicken.

---

## Step 10: Workout-Ansicht (Plan)

### Ziel
Geplantes Workout anzeigen mit allen Sets und berechneten Gewichten.

### Tasks
1. Workout Detail Page
2. Set Cards (Main, Supplemental, Accessory)
3. Accessory Exercise Picker
4. Workout Navigation (Prev/Next)

### Deliverables
- [ ] Workout Detail Page (live data)
- [ ] Exercise Picker für Accessories
- [ ] Navigation zwischen Workouts
- [ ] Specs

### Quality Gate 10
**Review:**
- Ist die Workout-Ansicht übersichtlich?
- Sind die Gewichte korrekt berechnet?
- Funktioniert Accessory-Auswahl?

---

# PHASE D: WORKOUT LOGGING

## Step 11: Manual Logging (Quick-Input UI)

### Ziel
Sets per Quick-Input loggen. Tap-to-complete für geplante Sets.

### Tasks
1. Quick-Input Modal (live)
2. Tap-to-complete für geplante Sets
3. Weight/Rep Anpassung
4. RPE Eingabe (optional)
5. Set speichern
6. E1RM Berechnung beim Speichern

### Deliverables
- [ ] Quick-Input Modal funktional
- [ ] Sets werden gespeichert
- [ ] E1RM wird berechnet
- [ ] Workout-Status Update
- [ ] Specs

### Quality Gate 11
**Review:**
- Ist das Logging schnell (< 3 Taps pro Set)?
- Werden Daten korrekt gespeichert?
- Funktioniert E1RM Berechnung?

**Demo:** Komplettes Workout durchloggen.

---

## Step 12: Ad-hoc Workouts

### Ziel
Workouts ohne Plan loggen.

### Tasks
1. Ad-hoc Workout erstellen
2. Exercise Search & Add
3. Set Logging (ohne Plan)
4. Workout abschließen

### Deliverables
- [ ] Ad-hoc Workout Flow
- [ ] Exercise Search in Logging
- [ ] Specs

### Quality Gate 12
**Review:**
- Kann ich spontan ein Workout loggen?
- Ist die Übungssuche schnell?

---

## Step 13: Speech-to-Text Integration

### Ziel
Workout per Sprache loggen.

### Tasks
1. Whisper.cpp WASM Setup
2. Audio Recording (Browser API)
3. Transkription
4. Text Parser (LLM-assisted oder Regex)
5. Review UI
6. Korrektur-Möglichkeit
7. Speichern

### Deliverables
- [ ] Audio Recording funktioniert
- [ ] Whisper Transkription funktioniert
- [ ] Parser erkennt Übungen + Sets
- [ ] Review UI
- [ ] Offline Queue
- [ ] Specs

### Quality Gate 13
**Review:**
- Funktioniert Aufnahme zuverlässig?
- Wie gut ist die Erkennungsrate?
- Ist Review/Korrektur einfach?

**Demo:** Workout per Sprache loggen.

---

# PHASE E: ANALYTICS & PROGRESS

## Step 14: E1RM Berechnung & PR Tracking

### Ziel
Estimated 1RM berechnen, PRs erkennen und anzeigen.

### Tasks
1. E1RM Formel (Epley)
2. PR Detection Service
3. PR Notification (Toast)
4. PR History

### Deliverables
- [ ] E1RM Berechnung korrekt
- [ ] PRs werden erkannt
- [ ] PR Toast bei neuem Rekord
- [ ] Specs

### Quality Gate 14
**Review:**
- Stimmen die E1RM Werte?
- Werden PRs zuverlässig erkannt?

---

## Step 15: Dashboard & Charts

### Ziel
Statistik-Dashboard mit E1RM-Verlauf und Übungsübersicht.

### Tasks
1. Chart.js Integration
2. E1RM Progress Chart (pro Übung)
3. Exercise Overview (alle Übungen mit Best E1RM)
4. Zeitraum-Filter
5. Dashboard Widgets

### Deliverables
- [ ] E1RM Chart funktioniert
- [ ] Exercise Overview Liste
- [ ] Zeitraum konfigurierbar
- [ ] Dashboard komplett
- [ ] Specs

### Quality Gate 15
**Review:**
- Sind Charts lesbar und touch-friendly?
- Ist der Fortschritt klar erkennbar?
- Lädt das Dashboard schnell?

**Demo:** Statistiken nach einigen geloggten Workouts.

---

# PHASE F: ADVANCED FEATURES

## Step 16: Visual Template Builder

### Ziel
User können eigene Templates visuell erstellen.

### Tasks
1. Week/Day Drag & Drop
2. Exercise Search & Add
3. Set Schema Builder
4. Percentage/Fixed Weight Toggle
5. Preview
6. Template speichern

### Deliverables
- [ ] Drag & Drop Editor
- [ ] Set Schema Builder
- [ ] Live Preview
- [ ] Templates speichern/laden
- [ ] Specs

### Quality Gate 16
**Review:**
- Ist der Editor intuitiv?
- Können komplexe Programme erstellt werden?
- Funktioniert Preview korrekt?

---

## Step 17: PWA & Offline

### Ziel
App funktioniert offline, synct wenn online.

### Tasks
1. Service Worker Setup
2. App Manifest
3. Offline Caching Strategy
4. IndexedDB für Pending Logs
5. Background Sync
6. Offline Indicator UI

### Deliverables
- [ ] PWA installierbar
- [ ] Offline Caching funktioniert
- [ ] Pending Logs werden gesynct
- [ ] Offline UI Feedback
- [ ] Specs

### Quality Gate 17
**Review:**
- Funktioniert die App offline?
- Werden Daten korrekt gesynct?
- Ist Offline-Status klar erkennbar?

---

## Step 18: Polish & Launch Prep

### Ziel
Finale Qualitätssicherung und Launch-Vorbereitung.

### Tasks
1. Performance Audit
2. Accessibility Audit
3. Error Handling Review
4. Loading States überall
5. Empty States überall
6. Final UI Polish
7. README & Dokumentation

### Deliverables
- [ ] Lighthouse Score > 90
- [ ] Keine Console Errors
- [ ] Alle Edge Cases behandelt
- [ ] Dokumentation komplett

### Quality Gate 18 (Final)
**Review:**
- Ist die App production-ready?
- Sind alle kritischen Flows stabil?
- Gibt es offensichtliche UX-Probleme?

**Demo:** End-to-End Walkthrough als neuer User.
