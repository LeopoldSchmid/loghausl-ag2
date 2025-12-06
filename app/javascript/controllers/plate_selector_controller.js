import { Controller } from "@hotwired/stimulus"

/**
 * Plate Selector Controller
 * Handles weight and reps input via plate buttons
 * 
 * Per UX_DESIGN.md Section 3:
 * - Barbell mode: plates add weight in pairs (2x)
 * - Dumbbell mode: single weight
 * - Reps mode: direct number selection
 */
export default class extends Controller {
  static targets = ["weightInput", "repsInput", "display", "weightDisplay", "repsDisplay"]
  
  static values = {
    weight: { type: Number, default: 20 }, // Bar weight
    reps: { type: Number, default: 5 },
    mode: { type: String, default: "weight" }, // "weight" or "reps"
    operation: { type: String, default: "add" }, // "add" or "subtract"
    equipment: { type: String, default: "barbell" } // "barbell" or "dumbbell"
  }

  connect() {
    this.updateDisplay()
  }

  // Set input mode (weight or reps)
  setMode(event) {
    const mode = event.currentTarget.dataset.mode
    if (!mode) return
    
    this.modeValue = mode
    
    // Update button states
    this.element.querySelectorAll('.mode-btn[data-mode]').forEach(btn => {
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
    this.element.querySelectorAll('.mode-btn.operation').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.operation === operation)
    })
  }

  // Set equipment type (barbell or dumbbell)
  setEquipment(event) {
    const equipment = event.currentTarget.dataset.equipment
    if (!equipment) return
    
    this.equipmentValue = equipment
    
    // Update button states
    this.element.querySelectorAll('.equipment-btn').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.equipment === equipment)
    })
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
      this.weightValue = Math.max(0, this.weightValue - change)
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
    this.element.querySelectorAll('.rep-btn').forEach(btn => {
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
      this.repsDisplayTarget.textContent = `${this.repsValue} reps`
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
      equipment: this.equipmentValue
    }
  }

  // Public method to set values (for preset from planned set)
  setValues(weight, reps) {
    this.weightValue = weight
    this.repsValue = reps
    this.updateDisplay()
  }
}
