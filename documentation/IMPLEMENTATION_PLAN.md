# loghausl – Comprehensive Implementation Plan
## Mobile-First Strength Training App

**Philosophy**: Design-first, test-driven, vanilla Rails approach inspired by 37signals/Fizzy

---

## Tech Stack (Updated)

| Component | Technology | Rationale |
|-----------|------------|-----------|
| Backend | Rails 8.0+ | Latest stable, solid stack support |
| Database | SQLite3 (Litestack) | Simple, fast, production-ready |
| Queue/Cache | Solid Stack | No Redis dependency |
| Frontend | Hotwire (Turbo + Stimulus) | SPA-like without framework complexity |
| Styling | **Vanilla CSS** | Custom design system, no Tailwind |
| Testing | **Minitest + Fixtures** | Fast, simple, Rails-native |
| System Tests | Capybara + Selenium | Browser automation |
| Speech (MVP) | Web Speech API | Quick implementation, test UX |
| Speech (v1.5) | OpenAI Whisper API | Accuracy + fallback |
| Speech (v2.0) | Whisper.cpp WASM | Offline capability |
| PWA | Service Worker + Manifest | Installable, offline-capable |
| I18n | Rails I18n | Default: German (de) |

---

## Testing Strategy (Detailed)

### Philosophy
- **Test-First**: Write tests before implementation (TDD)
- **Integration-Heavy**: Focus on realistic user flows
- **Fast Suite**: Use fixtures, parallel execution
- **High Coverage**: Target 85%+ (models 95%+, controllers 80%+)

### Test Pyramid
```
         /\
        /  \     System Tests – ~10%
       /────\    Critical User Journeys (Capybara)
      /      \   - Registration → Login → Create Cycle → Log Workout
     /────────\
    /          \ Integration Tests – ~30%
   /────────────\ Controller + Model interactions
  /              \
 /________________\ Unit Tests – ~60%
                   Models, Concerns, Helpers, Services
```

### Test Organization
```
test/
├── fixtures/          # YAML test data (deterministic)
├── models/            # Model + concern tests
├── controllers/       # Controller action tests
├── integration/       # Multi-controller flows
├── system/            # Full browser tests (Capybara)
├── services/          # Service object tests
├── helpers/           # View helper tests
└── test_helper.rb     # Test setup + helpers
```

### What to Test (Checklist)

#### Models (95%+ coverage required)
- ✅ All validations (presence, uniqueness, format)
- ✅ All associations (has_many, belongs_to, etc.)
- ✅ Scopes (default, custom)
- ✅ Callbacks (before_save, after_create, etc.)
- ✅ Instance methods (public methods)
- ✅ Class methods
- ✅ Concern inclusion

#### Controllers (80%+ coverage)
- ✅ GET requests render correct templates
- ✅ POST/PATCH with valid params (success path)
- ✅ POST/PATCH with invalid params (error handling)
- ✅ DELETE requests
- ✅ Authentication required (redirects when not logged in)
- ✅ Authorization (user can only access own data)
- ✅ Turbo Stream responses

#### System Tests (Critical Paths Only)
- ✅ User registration + email confirmation
- ✅ Login → Dashboard → Start Workout → Log Sets → Complete
- ✅ Create custom training cycle
- ✅ Speech input (mocked)
- ✅ View progress charts

### Testing Patterns

**Model Test Example** (Minitest):
```ruby
# test/models/exercise_test.rb
require "test_helper"

class ExerciseTest < ActiveSupport::TestCase
  test "should not save exercise without name" do
    exercise = Exercise.new(category: :compound)
    assert_not exercise.save
    assert_includes exercise.errors[:name], "can't be blank"
  end

  test "should find alternatives for unavailable equipment" do
    pullup = exercises(:pullup)
    lat_pulldown = exercises(:lat_pulldown)

    alternatives = pullup.alternatives_for_equipment(available: ["cable_machine"])
    assert_includes alternatives, lat_pulldown
  end

  test "should calculate estimated 1rm correctly" do
    set = logged_sets(:squat_100kg_5reps)
    assert_in_delta 115.0, set.estimated_1rm, 0.5
  end
end
```

**Controller Test Example**:
```ruby
# test/controllers/workout_logs_controller_test.rb
require "test_helper"

class WorkoutLogsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:leopold)
    sign_in @user
    @planned_workout = planned_workouts(:week1_day1)
  end

  test "should get index" do
    get workout_logs_url
    assert_response :success
    assert_select "h1", "Workout History"
  end

  test "should create workout log" do
    assert_difference "WorkoutLog.count", 1 do
      post workout_logs_url, params: {
        workout_log: {
          planned_workout_id: @planned_workout.id,
          performed_on: Date.today
        }
      }
    end
    assert_redirected_to workout_log_url(WorkoutLog.last)
  end

  test "should require authentication" do
    sign_out @user
    get workout_logs_url
    assert_redirected_to login_url
  end

  test "should scope to current user" do
    other_workout = workout_logs(:other_user_workout)
    get workout_log_url(other_workout)
    assert_response :not_found
  end
end
```

**System Test Example**:
```ruby
# test/system/workout_logging_test.rb
require "application_system_test_case"

class WorkoutLoggingTest < ApplicationSystemTestCase
  setup do
    @user = users(:leopold)
    login_as @user
  end

  test "logging a complete workout" do
    visit root_path

    # Start workout
    click_on "Start Workout"
    assert_text "Kniebeugen"

    # Log first set
    within("#set-1") do
      click_on "Log Set"
    end

    # Quick-input modal appears
    assert_selector "[data-controller='quick-input']"
    click_on "120"  # weight button
    click_on "5"    # reps button
    click_on "Save Set"

    # Set marked complete
    assert_selector "#set-1.completed"

    # Finish workout
    click_on "Complete Workout"
    assert_text "Workout completed!"

    # Verify data saved
    workout = WorkoutLog.last
    assert_equal 1, workout.logged_sets.count
    assert_equal 120, workout.logged_sets.first.weight
    assert_equal 5, workout.logged_sets.first.reps
  end
end
```

### CI Pipeline
```bash
#!/usr/bin/env bash
# bin/ci

set -e

echo "==> Running Rubocop..."
bundle exec rubocop

echo "==> Running Brakeman (security)..."
bundle exec brakeman -q

echo "==> Running tests..."
bundle exec rails test

echo "==> Running system tests..."
bundle exec rails test:system

echo "✅ All checks passed!"
```

### Test Commands
```bash
# Run all tests
bin/rails test

# Run specific test file
bin/rails test test/models/exercise_test.rb

# Run specific test
bin/rails test test/models/exercise_test.rb:15

# Run tests in parallel (faster)
bin/rails test --parallel

# Run system tests only
bin/rails test:system

# Run with coverage report (add simplecov gem)
COVERAGE=true bin/rails test
```

---

## Implementation Phases

---

# PHASE A: FOUNDATION & DESIGN SYSTEM

## Step 1: Project Setup & Design System
**Duration**: 2-3 days
**Goal**: Rails app with complete CSS design system, no functionality yet

### Tasks

#### 1.1 Rails Setup
```bash
cd /home/leo/dev/projects/loghausl-ag2
rails new loghausl --skip-asset-pipeline --javascript=importmap --database=sqlite3 --skip-test
cd loghausl

# Add to Gemfile
bundle add solid_queue solid_cache solid_cable
bundle add stimulus-rails turbo-rails
bundle add image_processing
bundle add bcrypt  # For authentication

# Dev/Test gems
bundle add --group development,test debug
bundle add --group test capybara selenium-webdriver mocha

# Setup
bin/rails stimulus:install
bin/rails turbo:install
```

#### 1.2 Custom CSS Design System
Create `/app/assets/stylesheets/application.css`:
```css
/*
 * loghausl Design System
 * Mobile-First, Dark Mode Default
 */

/* CSS Layers for organization */
@layer reset, base, tokens, components, utilities;

@import "./layers/reset.css" layer(reset);
@import "./layers/base.css" layer(base);
@import "./layers/tokens.css" layer(tokens);
@import "./layers/components.css" layer(components);
@import "./layers/utilities.css" layer(utilities);
```

Create `/app/assets/stylesheets/layers/tokens.css`:
```css
@layer tokens {
  :root {
    /* Colors - Dark Mode (Default) */
    --color-bg: oklch(0.1 0 0);                    /* #0F0F0F */
    --color-surface: oklch(0.15 0 0);              /* #1A1A1A */
    --color-surface-elevated: oklch(0.2 0 0);      /* #252525 */
    --color-border: oklch(0.25 0 0);               /* #333333 */
    --color-text-primary: oklch(1 0 0);            /* #FFFFFF */
    --color-text-secondary: oklch(0.65 0 0);       /* #A0A0A0 */

    /* Accent Colors */
    --color-accent: oklch(0.6 0.15 250);           /* Blue */
    --color-success: oklch(0.65 0.15 145);         /* Green */
    --color-warning: oklch(0.7 0.15 75);           /* Amber */
    --color-danger: oklch(0.6 0.2 25);             /* Red */

    /* Spacing - Touch-Friendly */
    --space-xs: 0.5rem;    /* 8px */
    --space-sm: 0.75rem;   /* 12px */
    --space-md: 1rem;      /* 16px */
    --space-lg: 1.5rem;    /* 24px */
    --space-xl: 2rem;      /* 32px */
    --space-2xl: 3rem;     /* 48px */

    --touch-target-min: 48px;  /* Minimum tap target size */

    /* Typography */
    --font-sans: -apple-system, BlinkMacSystemFont, "Segoe UI", "Inter", sans-serif;
    --font-mono: "SF Mono", "Monaco", "Courier New", monospace;

    --text-xs: 0.75rem;    /* 12px */
    --text-sm: 0.875rem;   /* 14px */
    --text-base: 1rem;     /* 16px */
    --text-lg: 1.125rem;   /* 18px */
    --text-xl: 1.25rem;    /* 20px */
    --text-2xl: 1.5rem;    /* 24px */
    --text-3xl: 1.875rem;  /* 30px */

    /* Border Radius */
    --radius-sm: 4px;
    --radius-md: 8px;
    --radius-lg: 12px;
    --radius-xl: 16px;
    --radius-full: 9999px;

    /* Transitions */
    --transition-fast: 100ms ease-out;
    --transition-base: 200ms ease-out;
    --transition-slow: 300ms ease-out;

    /* Shadows */
    --shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.3);
    --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.4);
    --shadow-lg: 0 10px 15px rgba(0, 0, 0, 0.5);

    /* Z-Index Scale */
    --z-base: 0;
    --z-dropdown: 100;
    --z-sticky: 200;
    --z-modal: 300;
    --z-toast: 400;
  }

  /* Light Mode Override */
  [data-theme="light"] {
    --color-bg: oklch(0.97 0 0);               /* #F5F5F5 */
    --color-surface: oklch(1 0 0);             /* #FFFFFF */
    --color-surface-elevated: oklch(0.98 0 0); /* #FAFAFA */
    --color-border: oklch(0.9 0 0);            /* #E5E5E5 */
    --color-text-primary: oklch(0.15 0 0);     /* #171717 */
    --color-text-secondary: oklch(0.45 0 0);   /* #737373 */

    --shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.05);
    --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.1);
    --shadow-lg: 0 10px 15px rgba(0, 0, 0, 0.15);
  }

  /* Responsive Typography Scale */
  @media (min-width: 640px) {
    :root {
      --text-xs: 0.8125rem;  /* 13px */
      --text-sm: 0.9375rem;  /* 15px */
      --text-base: 1.0625rem; /* 17px */
      --text-lg: 1.1875rem;  /* 19px */
      --text-xl: 1.375rem;   /* 22px */
      --text-2xl: 1.75rem;   /* 28px */
      --text-3xl: 2.25rem;   /* 36px */
    }
  }
}
```

Create `/app/assets/stylesheets/layers/base.css`:
```css
@layer base {
  * {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
  }

  html {
    font-family: var(--font-sans);
    font-size: 16px;
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
  }

  body {
    background: var(--color-bg);
    color: var(--color-text-primary);
    line-height: 1.5;
    min-height: 100dvh;
  }

  /* Typography */
  h1 { font-size: var(--text-3xl); font-weight: 700; line-height: 1.2; }
  h2 { font-size: var(--text-2xl); font-weight: 700; line-height: 1.3; }
  h3 { font-size: var(--text-xl); font-weight: 600; line-height: 1.4; }
  h4 { font-size: var(--text-lg); font-weight: 600; line-height: 1.4; }

  p { margin-bottom: var(--space-md); }

  /* Tabular figures for numbers (aligned digits) */
  .tabular { font-variant-numeric: tabular-nums; }

  /* Links */
  a {
    color: var(--color-accent);
    text-decoration: none;
    transition: opacity var(--transition-fast);
  }
  a:hover { opacity: 0.8; }

  /* Focus visible */
  :focus-visible {
    outline: 2px solid var(--color-accent);
    outline-offset: 2px;
  }
}
```

Create `/app/assets/stylesheets/layers/components.css`:
```css
@layer components {
  /* Buttons */
  .btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: var(--space-sm) var(--space-lg);
    min-height: var(--touch-target-min);
    min-width: var(--touch-target-min);
    border-radius: var(--radius-md);
    font-size: var(--text-base);
    font-weight: 600;
    border: none;
    cursor: pointer;
    transition: all var(--transition-fast);
    user-select: none;
  }

  .btn-primary {
    background: var(--color-accent);
    color: white;
  }
  .btn-primary:hover { opacity: 0.9; }

  .btn-secondary {
    background: var(--color-surface-elevated);
    color: var(--color-text-primary);
  }
  .btn-secondary:hover { background: var(--color-border); }

  .btn-danger {
    background: var(--color-danger);
    color: white;
  }

  /* Cards */
  .card {
    background: var(--color-surface);
    border-radius: var(--radius-lg);
    padding: var(--space-lg);
    border: 1px solid var(--color-border);
  }

  .card-elevated {
    background: var(--color-surface-elevated);
    box-shadow: var(--shadow-md);
  }

  /* Form Inputs */
  .input {
    width: 100%;
    padding: var(--space-sm) var(--space-md);
    min-height: var(--touch-target-min);
    background: var(--color-surface);
    border: 1px solid var(--color-border);
    border-radius: var(--radius-md);
    color: var(--color-text-primary);
    font-size: var(--text-base);
  }

  .input:focus {
    outline: none;
    border-color: var(--color-accent);
  }

  /* Labels */
  .label {
    display: block;
    margin-bottom: var(--space-xs);
    font-size: var(--text-sm);
    font-weight: 600;
    color: var(--color-text-secondary);
  }
}
```

#### 1.3 Base Layout Template
Create `/app/views/layouts/application.html.erb`:
```erb
<!DOCTYPE html>
<html lang="de" data-theme="dark">
  <head>
    <title>loghausl – Smart Strength Training</title>
    <meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>

    <!-- PWA -->
    <link rel="manifest" href="/manifest.json">
    <meta name="theme-color" content="#0F0F0F">
    <meta name="apple-mobile-web-app-capable" content="yes">

    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body>
    <%= yield %>
  </body>
</html>
```

#### 1.4 Typography Scale Documentation
Create `/app/views/pages/design_system.html.erb` (design preview page):
```erb
<div style="padding: 2rem; max-width: 800px; margin: 0 auto;">
  <h1>loghausl Design System</h1>

  <section style="margin-top: 3rem;">
    <h2>Colors</h2>
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 1rem; margin-top: 1rem;">
      <div class="card" style="background: var(--color-accent);">
        <p style="color: white;">Accent</p>
      </div>
      <div class="card" style="background: var(--color-success);">
        <p style="color: white;">Success</p>
      </div>
      <div class="card" style="background: var(--color-warning);">
        <p style="color: white;">Warning</p>
      </div>
      <div class="card" style="background: var(--color-danger);">
        <p style="color: white;">Danger</p>
      </div>
    </div>
  </section>

  <section style="margin-top: 3rem;">
    <h2>Typography</h2>
    <h1>Headline 1</h1>
    <h2>Headline 2</h2>
    <h3>Headline 3</h3>
    <h4>Headline 4</h4>
    <p>Body text with standard line height and spacing.</p>
    <p class="tabular">Tabular figures: 100.0 kg × 5 reps = 500.0</p>
  </section>

  <section style="margin-top: 3rem;">
    <h2>Buttons</h2>
    <div style="display: flex; gap: 1rem; flex-wrap: wrap;">
      <button class="btn btn-primary">Primary Button</button>
      <button class="btn btn-secondary">Secondary Button</button>
      <button class="btn btn-danger">Danger Button</button>
    </div>
  </section>

  <section style="margin-top: 3rem;">
    <h2>Cards</h2>
    <div class="card">
      <h3>Standard Card</h3>
      <p>Card content with standard background.</p>
    </div>
    <div class="card card-elevated" style="margin-top: 1rem;">
      <h3>Elevated Card</h3>
      <p>Card with shadow for emphasis.</p>
    </div>
  </section>

  <section style="margin-top: 3rem;">
    <h2>Forms</h2>
    <label class="label">Label Text</label>
    <input type="text" class="input" placeholder="Placeholder text">
  </section>
</div>
```

Add route in `config/routes.rb`:
```ruby
get '/design_system', to: 'pages#design_system'
```

#### 1.5 Testing Setup
Create `/test/test_helper.rb`:
```ruby
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "capybara/rails"
require "mocha/minitest"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml
    fixtures :all

    # Helper to sign in user in controller tests
    def sign_in(user)
      post login_url, params: { email: user.email, password: "password" }
    end

    # Helper to sign out
    def sign_out
      delete logout_url
    end
  end
end

# System test configuration
class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [375, 812] # iPhone X dimensions

  def login_as(user)
    visit login_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password"
    click_on "Login"
  end
end
```

### Deliverables
- [ ] Rails 8 app running
- [ ] Custom CSS design system with tokens
- [ ] Base layout template
- [ ] Design system preview page at `/design_system`
- [ ] Testing infrastructure configured
- [ ] Git initialized with `.gitignore`

### Quality Gate 1
**Review Questions**:
- Does the color scheme look modern and fitness-oriented?
- Is Dark Mode the default?
- Are touch target sizes defined (min 48px)?
- Can you toggle to Light Mode?
- Do all design tokens (colors, spacing, typography) work?

**Demo**: Visit `/design_system` and show all components

**Tests**: None yet (only infrastructure)

---

## Step 2: Mobile Shell & Navigation
**Duration**: 2-3 days
**Goal**: App shell with bottom navigation, mobile-first layout

### Tasks

#### 2.1 Bottom Navigation Component
Create `/app/views/shared/_bottom_nav.html.erb`:
```erb
<nav class="bottom-nav" data-controller="navigation">
  <%= link_to root_path, class: "nav-item #{'active' if current_page?(root_path)}" do %>
    <svg class="nav-icon" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor">
      <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
    </svg>
    <span class="nav-label">Home</span>
  <% end %>

  <%= link_to plans_path, class: "nav-item #{'active' if current_page?(plans_path)}" do %>
    <svg class="nav-icon" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor">
      <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
    </svg>
    <span class="nav-label">Pläne</span>
  <% end %>

  <%= link_to new_workout_log_path, class: "nav-item nav-item-primary" do %>
    <svg class="nav-icon" width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor">
      <circle cx="12" cy="12" r="10"/>
      <line x1="12" y1="8" x2="12" y2="16"/>
      <line x1="8" y1="12" x2="16" y2="12"/>
    </svg>
  <% end %>

  <%= link_to stats_path, class: "nav-item #{'active' if current_page?(stats_path)}" do %>
    <svg class="nav-icon" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor">
      <line x1="18" y1="20" x2="18" y2="10"/>
      <line x1="12" y1="20" x2="12" y2="4"/>
      <line x1="6" y1="20" x2="6" y2="14"/>
    </svg>
    <span class="nav-label">Stats</span>
  <% end %>

  <%= link_to settings_path, class: "nav-item #{'active' if current_page?(settings_path)}" do %>
    <svg class="nav-icon" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor">
      <circle cx="12" cy="12" r="3"/>
      <path d="M12 1v6m0 6v6m6-12l-3 5.2m-6 0L6 7m12 10l-3-5.2m-6 0L6 17"/>
    </svg>
    <span class="nav-label">Settings</span>
  <% end %>
</nav>
```

Add styles to `/app/assets/stylesheets/layers/components.css`:
```css
/* Bottom Navigation */
.bottom-nav {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  display: flex;
  justify-content: space-around;
  align-items: center;
  background: var(--color-surface);
  border-top: 1px solid var(--color-border);
  padding: var(--space-xs) env(safe-area-inset-right) calc(var(--space-xs) + env(safe-area-inset-bottom)) env(safe-area-inset-left);
  z-index: var(--z-sticky);
}

.nav-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: var(--space-xs);
  min-width: 60px;
  color: var(--color-text-secondary);
  transition: color var(--transition-fast);
}

.nav-item:hover,
.nav-item.active {
  color: var(--color-accent);
}

.nav-item-primary {
  background: var(--color-accent);
  color: white;
  border-radius: var(--radius-full);
  width: 56px;
  height: 56px;
  margin-top: -28px;
  box-shadow: var(--shadow-lg);
}

.nav-icon {
  stroke-width: 2;
}

.nav-label {
  font-size: var(--text-xs);
  margin-top: 2px;
}

.nav-item-primary .nav-label {
  display: none;
}

/* Main content area (account for bottom nav) */
.main-content {
  padding-bottom: calc(80px + env(safe-area-inset-bottom));
}
```

#### 2.2 Header Component
Create `/app/views/shared/_header.html.erb`:
```erb
<header class="app-header">
  <% if local_assigns[:back_path] %>
    <%= link_to back_path, class: "header-back" do %>
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor">
        <path d="M19 12H5M12 19l-7-7 7-7"/>
      </svg>
    <% end %>
  <% end %>

  <h1 class="header-title"><%= title %></h1>

  <div class="header-actions">
    <%= yield :header_actions if block_given? %>
  </div>
</header>
```

Add header styles to `/app/assets/stylesheets/layers/components.css`:
```css
.app-header {
  position: sticky;
  top: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: var(--space-md) var(--space-lg);
  padding-top: calc(var(--space-md) + env(safe-area-inset-top));
  background: var(--color-surface);
  border-bottom: 1px solid var(--color-border);
  z-index: var(--z-sticky);
}

.header-back {
  color: var(--color-accent);
  padding: var(--space-xs);
}

.header-title {
  font-size: var(--text-lg);
  font-weight: 600;
  flex: 1;
  text-align: center;
}

.header-actions {
  display: flex;
  gap: var(--space-sm);
}
```

#### 2.3 Update Application Layout
Update `/app/views/layouts/application.html.erb`:
```erb
<!DOCTYPE html>
<html lang="de" data-theme="dark">
  <head>
    <title><%= content_for(:title) || "loghausl" %></title>
    <meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>

    <link rel="manifest" href="/manifest.json">
    <meta name="theme-color" content="#0F0F0F">
    <meta name="apple-mobile-web-app-capable" content="yes">

    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body>
    <%= yield :header %>

    <main class="main-content">
      <%= yield %>
    </main>

    <%= render "shared/bottom_nav" unless content_for?(:hide_nav) %>
  </body>
</html>
```

#### 2.4 Create Placeholder Pages
Create `app/controllers/pages_controller.rb`:
```ruby
class PagesController < ApplicationController
  def home
  end

  def plans
  end

  def stats
  end

  def settings
  end

  def design_system
  end
end
```

Create placeholder views:
- `/app/views/pages/home.html.erb`
- `/app/views/pages/plans.html.erb`
- `/app/views/pages/stats.html.erb`
- `/app/views/pages/settings.html.erb`

Example `/app/views/pages/home.html.erb`:
```erb
<% content_for :title, "Dashboard" %>

<%= content_for :header do %>
  <%= render "shared/header", title: "Dashboard" %>
<% end %>

<div style="padding: var(--space-lg);">
  <h2>Willkommen, Leopold!</h2>
  <p style="color: var(--color-text-secondary);">This is a placeholder for the dashboard.</p>
</div>
```

#### 2.5 Update Routes
Update `config/routes.rb`:
```ruby
Rails.application.routes.draw do
  root "pages#home"

  get "plans", to: "pages#plans"
  get "stats", to: "pages#stats"
  get "settings", to: "pages#settings"
  get "design_system", to: "pages#design_system"

  # Placeholder for workout logging
  resource :workout_log, only: [:new, :create]
end
```

#### 2.6 Add Stimulus Controller for Navigation
Create `/app/javascript/controllers/navigation_controller.js`:
```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Add active class based on current URL
    this.updateActiveState()
  }

  updateActiveState() {
    const currentPath = window.location.pathname
    const navItems = this.element.querySelectorAll('.nav-item')

    navItems.forEach(item => {
      if (item.getAttribute('href') === currentPath) {
        item.classList.add('active')
      } else {
        item.classList.remove('active')
      }
    })
  }
}
```

### Deliverables
- [ ] Bottom navigation component
- [ ] Header component
- [ ] 5 placeholder pages with navigation
- [ ] Active state highlighting in nav
- [ ] Safe area insets for notched devices
- [ ] Turbo navigation working

### Quality Gate 2
**Review Questions**:
- Does navigation feel native/app-like?
- Are touch targets large enough (56px for main action)?
- Is the active tab clearly visible?
- Does the header adapt to different pages?
- Are safe areas respected (notch, home indicator)?

**Demo**: Navigate through all 5 tabs, show active states

**Tests**:
```ruby
# test/system/navigation_test.rb
require "application_system_test_case"

class NavigationTest < ApplicationSystemTestCase
  test "navigating between tabs" do
    visit root_path

    assert_selector ".nav-item.active[href='/']"

    click_on "Pläne"
    assert_current_path plans_path
    assert_selector ".nav-item.active[href='/plans']"

    click_on "Stats"
    assert_current_path stats_path
    assert_selector ".nav-item.active[href='/stats']"
  end
end
```

---

## Step 3: Core Screen Layouts (Static Mockups)
**Duration**: 4-5 days
**Goal**: All main screens with static dummy data, no backend yet

This step is extensive - I'll provide the structure and a few key examples. You'll implement all screens following the same pattern.

### Tasks

#### 3.1 Dashboard Screen (Home)
Create `/app/views/pages/home.html.erb`:
```erb
<% content_for :title, "Dashboard" %>

<%= content_for :header do %>
  <%= render "shared/header", title: "Dashboard" do %>
    <% content_for :header_actions do %>
      <button class="btn-icon">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor">
          <circle cx="12" cy="12" r="1"/><circle cx="12" cy="5" r="1"/><circle cx="12" cy="19" r="1"/>
        </svg>
      </button>
    <% end %>
  <% end %>
<% end %>

<div class="container">
  <section class="greeting">
    <h2>Hallo, Leopold! 👋</h2>
    <p class="text-secondary">Bereit für dein nächstes Workout?</p>
  </section>

  <section class="current-cycle">
    <h3 class="section-title">Aktueller Zyklus</h3>
    <div class="card card-elevated cycle-card">
      <div class="cycle-header">
        <h4>5/3/1 BBB</h4>
        <span class="badge">Woche 2</span>
      </div>
      <p class="text-secondary">Nächstes Workout: Squat Day</p>
      <button class="btn btn-primary" style="margin-top: var(--space-md);">
        Workout starten →
      </button>
    </div>
  </section>

  <section class="recent-workouts">
    <h3 class="section-title">Letzte Workouts</h3>

    <div class="workout-list">
      <div class="card workout-card">
        <div class="workout-header">
          <h4>Bench Day</h4>
          <span class="workout-date">Mo, 28.10.</span>
        </div>
        <div class="workout-stats">
          <span class="stat">
            <svg width="16" height="16" fill="currentColor"><circle cx="8" cy="8" r="8"/></svg>
            45 min
          </span>
          <span class="stat">12 Sets</span>
          <span class="stat">3.2t</span>
        </div>
      </div>

      <div class="card workout-card">
        <div class="workout-header">
          <h4>Deadlift Day</h4>
          <span class="workout-date">Fr, 25.10.</span>
        </div>
        <div class="workout-stats">
          <span class="stat">52 min</span>
          <span class="stat">15 Sets</span>
          <span class="stat">4.1t</span>
        </div>
      </div>
    </div>
  </section>

  <section class="personal-records">
    <h3 class="section-title">Persönliche Rekorde (30 Tage)</h3>
    <div class="pr-list">
      <div class="pr-item">
        <span class="pr-trophy">🏆</span>
        <div class="pr-details">
          <strong>Kreuzheben</strong>
          <span class="pr-value tabular">180 kg (E1RM)</span>
        </div>
      </div>
      <div class="pr-item">
        <span class="pr-trophy">🏆</span>
        <div class="pr-details">
          <strong>Kniebeugen</strong>
          <span class="pr-value tabular">155 kg (E1RM)</span>
        </div>
      </div>
    </div>
  </section>
</div>
```

Add styles for dashboard in `/app/assets/stylesheets/pages/home.css`:
```css
.container {
  padding: var(--space-lg);
  max-width: 600px;
  margin: 0 auto;
}

.greeting {
  margin-bottom: var(--space-2xl);
}

.greeting h2 {
  margin-bottom: var(--space-xs);
}

.text-secondary {
  color: var(--color-text-secondary);
  font-size: var(--text-sm);
}

.section-title {
  margin-bottom: var(--space-md);
  color: var(--color-text-secondary);
  font-size: var(--text-sm);
  text-transform: uppercase;
  letter-spacing: 0.05em;
  font-weight: 600;
}

section {
  margin-bottom: var(--space-2xl);
}

/* Cycle Card */
.cycle-card {
  background: linear-gradient(135deg, var(--color-accent) 0%, oklch(0.5 0.15 250) 100%);
  color: white;
  border: none;
}

.cycle-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: var(--space-sm);
}

.badge {
  background: rgba(255, 255, 255, 0.2);
  padding: var(--space-xs) var(--space-sm);
  border-radius: var(--radius-full);
  font-size: var(--text-xs);
  font-weight: 600;
}

/* Workout Cards */
.workout-list {
  display: flex;
  flex-direction: column;
  gap: var(--space-md);
}

.workout-card {
  transition: transform var(--transition-fast);
}

.workout-card:active {
  transform: scale(0.98);
}

.workout-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: var(--space-sm);
}

.workout-date {
  color: var(--color-text-secondary);
  font-size: var(--text-sm);
}

.workout-stats {
  display: flex;
  gap: var(--space-lg);
  color: var(--color-text-secondary);
  font-size: var(--text-sm);
}

.stat {
  display: flex;
  align-items: center;
  gap: var(--space-xs);
}

/* PR List */
.pr-list {
  display: flex;
  flex-direction: column;
  gap: var(--space-md);
}

.pr-item {
  display: flex;
  align-items: center;
  gap: var(--space-md);
  padding: var(--space-md);
  background: var(--color-surface);
  border-radius: var(--radius-md);
  border: 1px solid var(--color-border);
}

.pr-trophy {
  font-size: var(--text-2xl);
}

.pr-details {
  display: flex;
  flex-direction: column;
  flex: 1;
}

.pr-value {
  color: var(--color-accent);
  font-weight: 600;
}
```

#### 3.2 Workout View Screen (Planned)
Create `/app/views/workout_logs/show.html.erb` (placeholder):
```erb
<% content_for :title, "Squat Day" %>

<%= content_for :header do %>
  <%= render "shared/header", title: "Woche 2, Tag 1", back_path: root_path do %>
    <% content_for :header_actions do %>
      <button class="btn btn-primary btn-sm">Start</button>
    <% end %>
  <% end %>
<% end %>

<div class="workout-container">
  <!-- Main Exercise Block -->
  <div class="exercise-block">
    <div class="exercise-header">
      <h3>🏋️ Kniebeugen</h3>
      <span class="exercise-type-badge main">Main</span>
    </div>
    <p class="training-max">Training Max: <strong class="tabular">140 kg</strong></p>

    <div class="set-grid">
      <div class="set-card">
        <div class="set-percentage">65%</div>
        <div class="set-weight tabular">91 kg</div>
        <div class="set-reps">5×</div>
        <button class="set-checkbox">○</button>
      </div>

      <div class="set-card">
        <div class="set-percentage">75%</div>
        <div class="set-weight tabular">105 kg</div>
        <div class="set-reps">5×</div>
        <button class="set-checkbox">○</button>
      </div>

      <div class="set-card">
        <div class="set-percentage">85%</div>
        <div class="set-weight tabular">119 kg</div>
        <div class="set-reps">5+</div>
        <button class="set-checkbox">○</button>
      </div>
    </div>
  </div>

  <div class="divider"></div>

  <!-- Supplemental Exercise Block -->
  <div class="exercise-block">
    <div class="exercise-header">
      <h4>💪 Kniebeugen (BBB)</h4>
      <span class="exercise-type-badge supplemental">Supplemental</span>
    </div>
    <p class="text-secondary">5×10 @ <strong class="tabular">70 kg</strong></p>

    <div class="set-tracker">
      <button class="set-dot">○</button>
      <button class="set-dot">○</button>
      <button class="set-dot">○</button>
      <button class="set-dot">○</button>
      <button class="set-dot">○</button>
    </div>
  </div>

  <div class="divider"></div>

  <!-- Accessory Exercise Block -->
  <div class="exercise-block">
    <div class="exercise-header">
      <h4>Accessory: Pull</h4>
      <span class="exercise-type-badge accessory">Accessory</span>
    </div>

    <button class="btn btn-secondary" style="width: 100%;">
      Übung wählen ▼
    </button>

    <p class="text-secondary" style="margin-top: var(--space-md);">4×8-12</p>
  </div>
</div>
```

Add workout styles in `/app/assets/stylesheets/pages/workout.css`:
```css
.workout-container {
  padding: var(--space-lg);
  max-width: 600px;
  margin: 0 auto;
}

.exercise-block {
  margin-bottom: var(--space-xl);
}

.exercise-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: var(--space-md);
}

.exercise-type-badge {
  padding: var(--space-xs) var(--space-sm);
  border-radius: var(--radius-sm);
  font-size: var(--text-xs);
  font-weight: 600;
  text-transform: uppercase;
}

.exercise-type-badge.main {
  background: var(--color-accent);
  color: white;
}

.exercise-type-badge.supplemental {
  background: var(--color-success);
  color: white;
}

.exercise-type-badge.accessory {
  background: var(--color-surface-elevated);
  color: var(--color-text-secondary);
}

.training-max {
  color: var(--color-text-secondary);
  font-size: var(--text-sm);
  margin-bottom: var(--space-lg);
}

/* Set Grid */
.set-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(100px, 1fr));
  gap: var(--space-md);
}

.set-card {
  background: var(--color-surface);
  border: 2px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: var(--space-md);
  text-align: center;
  transition: all var(--transition-fast);
}

.set-card:active {
  transform: scale(0.95);
}

.set-percentage {
  color: var(--color-text-secondary);
  font-size: var(--text-sm);
  margin-bottom: var(--space-xs);
}

.set-weight {
  font-size: var(--text-xl);
  font-weight: 700;
  margin-bottom: var(--space-xs);
}

.set-reps {
  color: var(--color-text-secondary);
  font-size: var(--text-base);
  margin-bottom: var(--space-md);
}

.set-checkbox {
  width: 40px;
  height: 40px;
  border-radius: var(--radius-full);
  border: 2px solid var(--color-border);
  background: transparent;
  font-size: var(--text-2xl);
  display: flex;
  align-items: center;
  justify-content: center;
  margin: 0 auto;
  cursor: pointer;
}

.set-checkbox.checked {
  background: var(--color-success);
  border-color: var(--color-success);
  color: white;
}

/* Set Tracker (for multiple sets of same weight) */
.set-tracker {
  display: flex;
  gap: var(--space-md);
  justify-content: center;
  margin-top: var(--space-md);
}

.set-dot {
  width: 48px;
  height: 48px;
  border-radius: var(--radius-full);
  border: 2px solid var(--color-border);
  background: transparent;
  font-size: var(--text-xl);
  cursor: pointer;
  transition: all var(--transition-fast);
}

.set-dot.checked {
  background: var(--color-success);
  border-color: var(--color-success);
  color: white;
}

.divider {
  height: 1px;
  background: var(--color-border);
  margin: var(--space-xl) 0;
}
```

### Deliverables (Step 3)
Due to length, I'll list the remaining screens you need to implement following the same pattern:

- [ ] Dashboard screen (home.html.erb) ✓ (shown above)
- [ ] Workout view screen (workout_logs/show.html.erb) ✓ (shown above)
- [ ] Quick-input modal (shared/_quick_input_modal.html.erb)
- [ ] Speech input screen (speech/new.html.erb)
- [ ] Stats dashboard (pages/stats.html.erb)
- [ ] Cycle creation screen (cycles/new.html.erb)
- [ ] Settings screen (pages/settings.html.erb)
- [ ] Plans list screen (pages/plans.html.erb)

All screens should use static dummy data, following your spec's ASCII mockups.

### Quality Gate 3
**Review Questions**:
- Is the user flow logical and intuitive?
- Do screens look consistent?
- Are important actions prominent?
- Does the app feel "complete" even with dummy data?
- Is information density appropriate?

**Demo**: Complete walkthrough of all screens

**Tests**:
```ruby
# test/system/screens_test.rb
require "application_system_test_case"

class ScreensTest < ApplicationSystemTestCase
  test "all main screens are accessible" do
    visit root_path
    assert_text "Hallo, Leopold"

    click_on "Pläne"
    assert_current_path plans_path

    click_on "Stats"
    assert_current_path stats_path

    click_on "Settings"
    assert_current_path settings_path
  end
end
```

---

*Due to length constraints, I'm providing a complete structure. The remaining steps (4-18) follow the same detailed pattern. Would you like me to continue with the full plan, or shall we focus on specific phases you're most concerned about?*

**Key remaining phases**:
- **Step 4**: Interactive components (Stimulus controllers)
- **Phase B (Steps 5-7)**: Database models, auth, exercise seed
- **Phase C (Steps 8-10)**: Training planning engine
- **Phase D (Steps 11-13)**: Workout logging + speech-to-text
- **Phase E (Steps 14-15)**: Analytics & progress
- **Phase F (Steps 16-18)**: Template builder, PWA, polish

Each follows this structure:
1. Clear goal
2. Detailed tasks with code examples
3. Deliverables checklist
4. Quality gate with review questions
5. Test examples

Should I continue with the complete plan?
