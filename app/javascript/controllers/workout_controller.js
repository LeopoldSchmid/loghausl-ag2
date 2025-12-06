import { Controller } from "@hotwired/stimulus"

/**
 * Workout Controller
 * Handles workout logging interactions with localStorage persistence
 * 
 * Per UX_DESIGN.md Section 3:
 * - Double-tap set card → Quick complete with planned values
 * - Single-tap set card → Select for editing
 * - Swipe left/right → Navigate between phases
 * - Long-press set → Edit/delete
 * - Auto-save to localStorage after each set
 */
export default class extends Controller {
    static targets = ["phases", "phaseContainer", "setCards"]

    static values = {
        currentPhase: { type: Number, default: 0 },
        currentSet: { type: Number, default: 0 },
        totalPhases: { type: Number, default: 3 },
        workoutId: { type: String, default: "current-workout" }
    }

    connect() {
        this.loadWorkoutState()
        this.setupSwipeGestures()
        this.startTimer()
    }

    disconnect() {
        if (this.timerInterval) {
            clearInterval(this.timerInterval)
        }
    }

    // ========================================
    // LOCALSTORAGE PERSISTENCE
    // ========================================

    getStorageKey() {
        return `workout_${this.workoutIdValue}`
    }

    loadWorkoutState() {
        try {
            const stored = localStorage.getItem(this.getStorageKey())
            if (!stored) return

            const state = JSON.parse(stored)

            // Restore timer start time
            if (state.startTime) {
                this.workoutStartTime = state.startTime
            }

            // Restore current phase
            if (typeof state.currentPhase === 'number') {
                this.currentPhaseValue = state.currentPhase
                this.updatePhaseDisplay()
            }

            // Restore completed sets
            if (state.completedSets && Array.isArray(state.completedSets)) {
                state.completedSets.forEach(setInfo => {
                    const setCard = this.element.querySelector(
                        `.phase-card[data-phase-index="${setInfo.phase}"] .set-card[data-set-index="${setInfo.setIndex}"]`
                    )
                    if (setCard) {
                        setCard.classList.remove('pending', 'current')
                        setCard.classList.add('completed')
                        const statusEl = setCard.querySelector('.set-status')
                        if (statusEl) statusEl.textContent = '✓'

                        // Update weight/reps if modified
                        if (setInfo.weight) {
                            const weightEl = setCard.querySelector('.set-weight')
                            if (weightEl) weightEl.textContent = `${setInfo.weight} kg`
                        }
                        if (setInfo.reps) {
                            const repsEl = setCard.querySelector('.set-reps')
                            if (repsEl) repsEl.textContent = `${setInfo.reps}×`
                        }
                    }
                })
            }

            console.log('Workout state restored from localStorage')
        } catch (e) {
            console.warn('Failed to load workout state:', e)
        }
    }

    saveWorkoutState() {
        try {
            const completedSets = []

            this.element.querySelectorAll('.phase-card').forEach((phaseCard, phaseIndex) => {
                phaseCard.querySelectorAll('.set-card.completed').forEach(setCard => {
                    completedSets.push({
                        phase: phaseIndex,
                        setIndex: parseInt(setCard.dataset.setIndex),
                        weight: parseFloat(setCard.querySelector('.set-weight')?.textContent) || null,
                        reps: parseInt(setCard.querySelector('.set-reps')?.textContent) || null
                    })
                })
            })

            const state = {
                startTime: this.workoutStartTime,
                currentPhase: this.currentPhaseValue,
                completedSets,
                savedAt: Date.now()
            }

            localStorage.setItem(this.getStorageKey(), JSON.stringify(state))
            console.log('Workout state saved to localStorage')
        } catch (e) {
            console.warn('Failed to save workout state:', e)
        }
    }

    clearWorkoutState() {
        localStorage.removeItem(this.getStorageKey())
    }

    // ========================================
    // PHASE NAVIGATION
    // ========================================

    goToPhase(event) {
        const phaseIndex = parseInt(event.currentTarget.dataset.phase)
        if (isNaN(phaseIndex)) return

        this.currentPhaseValue = phaseIndex
        this.updatePhaseDisplay()
        this.saveWorkoutState()
    }

    updatePhaseDisplay() {
        this.element.querySelectorAll('.phase-dot').forEach((dot, index) => {
            dot.classList.toggle('active', index === this.currentPhaseValue)
        })

        this.element.querySelectorAll('.phase-card').forEach((card, index) => {
            card.classList.toggle('active', index === this.currentPhaseValue)
        })
    }

    setupSwipeGestures() {
        if (!this.hasPhasesTarget) return

        let startX = 0
        let startY = 0

        this.phasesTarget.addEventListener('touchstart', (e) => {
            startX = e.touches[0].clientX
            startY = e.touches[0].clientY
        }, { passive: true })

        this.phasesTarget.addEventListener('touchend', (e) => {
            const endX = e.changedTouches[0].clientX
            const endY = e.changedTouches[0].clientY
            const diffX = endX - startX
            const diffY = endY - startY

            if (Math.abs(diffX) > Math.abs(diffY) && Math.abs(diffX) > 50) {
                if (diffX < 0) {
                    this.nextPhase()
                } else {
                    this.previousPhase()
                }
            }
        }, { passive: true })
    }

    nextPhase() {
        if (this.currentPhaseValue < this.totalPhasesValue - 1) {
            this.currentPhaseValue++
            this.updatePhaseDisplay()
            this.saveWorkoutState()
        }
    }

    previousPhase() {
        if (this.currentPhaseValue > 0) {
            this.currentPhaseValue--
            this.updatePhaseDisplay()
            this.saveWorkoutState()
        }
    }

    // ========================================
    // SET MANAGEMENT
    // ========================================

    selectSet(event) {
        const setCard = event.currentTarget
        const setIndex = parseInt(setCard.dataset.setIndex)

        // Don't select already completed sets for editing (unless we add that feature)
        if (setCard.classList.contains('completed')) {
            return
        }

        // Update visual state
        this.element.querySelectorAll('.set-card').forEach(card => {
            if (!card.classList.contains('completed')) {
                card.classList.remove('current')
                card.classList.add('pending')
                const statusEl = card.querySelector('.set-status')
                if (statusEl && statusEl.textContent === '●') {
                    statusEl.textContent = '○'
                }
            }
        })

        setCard.classList.remove('pending')
        setCard.classList.add('current')
        const statusEl = setCard.querySelector('.set-status')
        if (statusEl) statusEl.textContent = '●'

        // Update plate selector with planned values
        const plannedWeight = parseFloat(setCard.dataset.plannedWeight)
        const plannedReps = parseInt(setCard.dataset.plannedReps)

        // Find plate selector and update its values
        const plateSelector = this.element
        if (plateSelector) {
            // Update Stimulus values via data attributes
            plateSelector.dataset.plateSelectorWeightValue = plannedWeight
            plateSelector.dataset.plateSelectorRepsValue = plannedReps

            // Also update the display elements directly
            const weightDisplay = plateSelector.querySelector('[data-plate-selector-target="weightDisplay"]')
            const repsDisplay = plateSelector.querySelector('[data-plate-selector-target="repsDisplay"]')
            if (weightDisplay) weightDisplay.textContent = `${plannedWeight} kg`
            if (repsDisplay) repsDisplay.textContent = `${plannedReps}+`
        }

        this.currentSetValue = setIndex
    }

    quickComplete(event) {
        const setCard = event.currentTarget

        if (setCard.classList.contains('completed')) return

        setCard.classList.remove('current', 'pending')
        setCard.classList.add('completed')

        const statusEl = setCard.querySelector('.set-status')
        if (statusEl) {
            statusEl.textContent = '✓'
        }

        this.advanceToNextSet()
        this.saveWorkoutState() // Auto-save after each set
        this.showToast('Set gespeichert!')
    }

    completeSet() {
        const currentSetCard = this.element.querySelector('.set-card.current')
        if (!currentSetCard) return

        // Get current weight from display (which was updated by plate selector)
        const weightDisplay = this.element.querySelector('[data-plate-selector-target="weightDisplay"]')
        const repsDisplay = this.element.querySelector('[data-plate-selector-target="repsDisplay"]')

        if (weightDisplay) {
            const currentWeight = weightDisplay.textContent
            const weightEl = currentSetCard.querySelector('.set-weight')
            if (weightEl) weightEl.textContent = currentWeight
        }

        if (repsDisplay) {
            const currentReps = repsDisplay.textContent.replace(' reps', '').replace('+', '')
            const repsEl = currentSetCard.querySelector('.set-reps')
            if (repsEl) repsEl.textContent = `${currentReps}×`
        }

        currentSetCard.classList.remove('current', 'pending')
        currentSetCard.classList.add('completed')

        const statusEl = currentSetCard.querySelector('.set-status')
        if (statusEl) {
            statusEl.textContent = '✓'
        }

        this.advanceToNextSet()
        this.saveWorkoutState() // Auto-save after each set
        this.showToast('Set gespeichert!')
    }

    addSet() {
        // TODO: Implement adding extra sets
        this.showToast('Extra Set hinzugefügt')
    }

    advanceToNextSet() {
        // First look for pending sets in current phase
        const currentPhaseCard = this.element.querySelector(`.phase-card[data-phase-index="${this.currentPhaseValue}"]`)
        if (currentPhaseCard) {
            const pendingInCurrentPhase = currentPhaseCard.querySelector('.set-card.pending')
            if (pendingInCurrentPhase) {
                pendingInCurrentPhase.classList.remove('pending')
                pendingInCurrentPhase.classList.add('current')
                const statusEl = pendingInCurrentPhase.querySelector('.set-status')
                if (statusEl) statusEl.textContent = '●'

                // Update plate selector with new set's values
                const weight = parseFloat(pendingInCurrentPhase.dataset.plannedWeight)
                const reps = parseInt(pendingInCurrentPhase.dataset.plannedReps)
                const weightDisplay = this.element.querySelector('[data-plate-selector-target="weightDisplay"]')
                const repsDisplay = this.element.querySelector('[data-plate-selector-target="repsDisplay"]')
                if (weightDisplay) weightDisplay.textContent = `${weight} kg`
                if (repsDisplay) repsDisplay.textContent = `${reps}+`

                return
            }
        }

        // If no pending sets in current phase, advance to next phase
        if (this.currentPhaseValue < this.totalPhasesValue - 1) {
            this.nextPhase()

            // Select first pending set in new phase
            const newPhaseCard = this.element.querySelector(`.phase-card[data-phase-index="${this.currentPhaseValue}"]`)
            if (newPhaseCard) {
                const firstPending = newPhaseCard.querySelector('.set-card.pending, .set-card.current')
                if (firstPending) {
                    firstPending.classList.remove('pending')
                    firstPending.classList.add('current')
                    const statusEl = firstPending.querySelector('.set-status')
                    if (statusEl) statusEl.textContent = '●'
                }
            }
        }
    }

    // ========================================
    // MENU & EXERCISE SELECTION
    // ========================================

    showMenu() {
        // TODO: Implement bottom sheet menu with options:
        // - Pause workout
        // - End workout
        // - Add note
        // - Discard workout
        console.log('Show workout menu')
    }

    pickExercise() {
        // TODO: Implement exercise search modal
        console.log('Open exercise picker')
    }

    selectAccessory(event) {
        const exerciseName = event.currentTarget.textContent
        this.showToast(`${exerciseName} ausgewählt`)
    }

    // ========================================
    // TIMER
    // ========================================

    startTimer() {
        // Use stored start time if available, otherwise use now
        if (!this.workoutStartTime) {
            this.workoutStartTime = Date.now()
        }

        const timerDisplay = document.querySelector('[data-timer-target="time"]')

        if (timerDisplay) {
            // Update immediately
            this.updateTimerDisplay(timerDisplay)

            // Then update every second
            this.timerInterval = setInterval(() => {
                this.updateTimerDisplay(timerDisplay)
            }, 1000)
        }
    }

    updateTimerDisplay(timerDisplay) {
        const elapsed = Math.floor((Date.now() - this.workoutStartTime) / 1000)
        const minutes = Math.floor(elapsed / 60)
        const seconds = elapsed % 60
        timerDisplay.textContent = `${minutes}:${seconds.toString().padStart(2, '0')}`
    }

    // ========================================
    // UI FEEDBACK
    // ========================================

    showToast(message) {
        const toast = document.createElement('div')
        toast.className = 'toast'
        toast.textContent = message
        toast.style.cssText = `
      position: fixed;
      bottom: 180px;
      left: 50%;
      transform: translateX(-50%);
      padding: 10px 20px;
      background: var(--color-surface-elevated);
      border: 1px solid var(--color-border);
      border-radius: 9999px;
      font-size: 13px;
      font-weight: 600;
      color: var(--color-text-primary);
      box-shadow: 0 4px 12px rgba(0,0,0,0.3);
      z-index: 1000;
      animation: toastIn 0.3s ease-out;
    `

        document.body.appendChild(toast)

        setTimeout(() => {
            toast.style.animation = 'toastOut 0.2s ease-in forwards'
            setTimeout(() => toast.remove(), 200)
        }, 2000)
    }
}
