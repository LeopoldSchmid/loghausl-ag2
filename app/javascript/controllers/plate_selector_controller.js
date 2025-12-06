import { Controller } from "@hotwired/stimulus"

/**
 * Plate Selector Controller
 * Handles weight and reps input via plate buttons
 * 
 * Per UX_DESIGN.md Section 3:
 * - Barbell mode: plates add weight in pairs (2x)
 * - Dumbbell mode: single weight (the selected weight IS the total)
 * - Reps mode: direct number selection
 * - Bar weight options: Olympic (20kg), Female Olympic (15kg), etc.
 */
export default class extends Controller {
  static targets = ["weightInput", "repsInput", "display", "weightDisplay", "repsDisplay", "barWeightDisplay", "barWeightValue"]

  static values = {
    weight: { type: Number, default: 20 },
    reps: { type: Number, default: 5 },
    mode: { type: String, default: "weight" },
    operation: { type: String, default: "add" },
    equipment: { type: String, default: "barbell" },
    barWeight: { type: Number, default: 20 } // Olympic barbell default
  }

  // Bar weight options
  barOptions = [
    { name: "Olympic Barbell", weight: 20 },
    { name: "Female Olympic", weight: 15 },
    { name: "Training Bar", weight: 10 },
    { name: "EZ Curl Bar", weight: 7 },
    { name: "No Bar", weight: 0 }
  ]

  connect() {
    this.updateDisplay()
    this.loadEquipmentPreference()
  }

  // Load saved equipment preference
  loadEquipmentPreference() {
    try {
      const saved = localStorage.getItem('plate_selector_equipment')
      if (saved) {
        const prefs = JSON.parse(saved)
        if (prefs.equipment) {
          this.equipmentValue = prefs.equipment
          this.updateEquipmentButtons()
        }
        if (typeof prefs.barWeight === 'number') {
          this.barWeightValue = prefs.barWeight
          this.updateBarWeightDisplay()
        }
      }
    } catch (e) {
      console.warn('Failed to load equipment preference:', e)
    }
  }

  // Save equipment preference
  saveEquipmentPreference() {
    try {
      localStorage.setItem('plate_selector_equipment', JSON.stringify({
        equipment: this.equipmentValue,
        barWeight: this.barWeightValue
      }))
    } catch (e) {
      console.warn('Failed to save equipment preference:', e)
    }
  }

  // Set input mode (weight or reps)
  setMode(event) {
    const mode = event.currentTarget.dataset.mode
    if (!mode) return

    this.modeValue = mode

    // Update button states
    this.element.querySelectorAll('.mode-btn-sm[data-mode]').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.mode === mode)
    })

    // Show/hide input sections
    if (this.hasWeightInputTarget && this.hasRepsInputTarget) {
      this.weightInputTarget.classList.toggle('hidden', mode !== 'weight')
      this.repsInputTarget.classList.toggle('hidden', mode !== 'reps')
    }
  }

  // Set operation (add or subtract)
  setOperation(event) {
    const operation = event.currentTarget.dataset.operation
    if (!operation) return

    this.operationValue = operation

    // Update button states
    this.element.querySelectorAll('.mode-btn-sm.operation').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.operation === operation)
    })
  }

  // Set equipment type (barbell or dumbbell)
  setEquipment(event) {
    const equipment = event.currentTarget.dataset.equipment
    if (!equipment) return

    this.equipmentValue = equipment
    this.updateEquipmentButtons()
    this.updateBarWeightVisibility()
    this.saveEquipmentPreference()

    // Reset to bar weight when switching to barbell
    if (equipment === 'barbell') {
      this.weightValue = this.barWeightValue
    } else {
      // For dumbbell, start fresh
      this.weightValue = 0
    }
    this.updateDisplay()
  }

  updateEquipmentButtons() {
    this.element.querySelectorAll('.equip-btn[data-equipment]').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.equipment === this.equipmentValue)
    })
  }

  updateBarWeightVisibility() {
    if (this.hasBarWeightDisplayTarget) {
      this.barWeightDisplayTarget.classList.toggle('hidden', this.equipmentValue !== 'barbell')
    }
  }

  updateBarWeightDisplay() {
    if (this.hasBarWeightValueTarget) {
      this.barWeightValueTarget.textContent = this.barWeightValue
    }
  }

  // Show bar weight options modal
  showBarOptions() {
    // Create modal
    const modal = document.createElement('div')
    modal.className = 'bar-options-modal'
    modal.innerHTML = `
      <div class="bar-options-backdrop" data-action="click->plate-selector#closeBarOptions"></div>
      <div class="bar-options-sheet">
        <h3>Bar Weight</h3>
        <div class="bar-options-list">
          ${this.barOptions.map(opt => `
            <button class="bar-option ${opt.weight === this.barWeightValue ? 'active' : ''}" 
                    data-weight="${opt.weight}" 
                    data-action="click->plate-selector#selectBarWeight">
              <span class="bar-option-name">${opt.name}</span>
              <span class="bar-option-weight">${opt.weight} kg</span>
            </button>
          `).join('')}
        </div>
      </div>
    `

    document.body.appendChild(modal)

    // Animate in
    requestAnimationFrame(() => {
      modal.classList.add('open')
    })

    this.barOptionsModal = modal
  }

  closeBarOptions() {
    if (this.barOptionsModal) {
      this.barOptionsModal.classList.remove('open')
      setTimeout(() => {
        this.barOptionsModal.remove()
        this.barOptionsModal = null
      }, 200)
    }
  }

  selectBarWeight(event) {
    const weight = parseFloat(event.currentTarget.dataset.weight)
    if (isNaN(weight)) return

    // Update bar weight
    const oldBarWeight = this.barWeightValue
    this.barWeightValue = weight

    // Adjust current weight by difference
    this.weightValue = this.weightValue - oldBarWeight + weight

    this.updateBarWeightDisplay()
    this.updateDisplay()
    this.saveEquipmentPreference()
    this.closeBarOptions()
  }

  // Add/subtract plate weight
  addPlate(event) {
    const plateWeight = parseFloat(event.currentTarget.dataset.weight)
    if (isNaN(plateWeight)) return

    // Barbell = 2x per side, Dumbbell = 1x
    const multiplier = this.equipmentValue === 'barbell' ? 2 : 1
    const change = plateWeight * multiplier

    if (this.operationValue === 'add') {
      this.weightValue += change
    } else {
      // For barbell, don't go below bar weight
      const minWeight = this.equipmentValue === 'barbell' ? this.barWeightValue : 0
      this.weightValue = Math.max(minWeight, this.weightValue - change)
    }

    this.updateDisplay()
    this.triggerHapticFeedback()
  }

  // Set reps directly
  setReps(event) {
    const reps = parseInt(event.currentTarget.dataset.reps)
    if (isNaN(reps)) return

    this.repsValue = reps

    // Update button states
    this.element.querySelectorAll('.rep-btn-sm').forEach(btn => {
      btn.classList.toggle('active', parseInt(btn.dataset.reps) === reps)
    })

    this.updateDisplay()
    this.triggerHapticFeedback()
  }

  // Update the display
  updateDisplay() {
    if (this.hasWeightDisplayTarget) {
      this.weightDisplayTarget.textContent = `${this.weightValue} kg`
    }
    if (this.hasRepsDisplayTarget) {
      const suffix = this.element.querySelector('.set-card.current[data-amrap="true"]') ? '+' : ''
      this.repsDisplayTarget.textContent = `${this.repsValue}${suffix}`
    }
  }

  // Trigger haptic feedback on supported devices
  triggerHapticFeedback() {
    if ('vibrate' in navigator) {
      navigator.vibrate(10)
    }
  }

  // Public method to get current values
  get currentValues() {
    return {
      weight: this.weightValue,
      reps: this.repsValue,
      equipment: this.equipmentValue,
      barWeight: this.barWeightValue
    }
  }

  // Public method to set values (for preset from planned set)
  setValues(weight, reps) {
    this.weightValue = weight
    this.repsValue = reps
    this.updateDisplay()
  }
}
