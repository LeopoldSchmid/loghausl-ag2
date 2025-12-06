import { Controller } from "@hotwired/stimulus"

/**
 * Workout Controller
 * Handles workout logging interactions
 * 
 * Per UX_DESIGN.md Section 3:
 * - Double-tap set card → Quick complete with planned values
 * - Single-tap set card → Select for editing
 * - Swipe left/right → Navigate between phases
 * - Long-press set → Edit/delete
 */
export default class extends Controller {
    static targets = ["phases", "phaseContainer", "setCards"]

    static values = {
        currentPhase: { type: Number, default: 0 },
        currentSet: { type: Number, default: 0 },
        totalPhases: { type: Number, default: 3 }
    }

    connect() {
        this.setupSwipeGestures()
        this.startTimer()
    }

    disconnect() {
        if (this.timerInterval) {
            clearInterval(this.timerInterval)
        }
    }

    // Navigate to specific phase
    goToPhase(event) {
        const phaseIndex = parseInt(event.currentTarget.dataset.phase)
        if (isNaN(phaseIndex)) return

        this.currentPhaseValue = phaseIndex
        this.updatePhaseDisplay()
    }

    // Update phase indicator and show correct phase card
    updatePhaseDisplay() {
        // Update phase dots
        this.element.querySelectorAll('.phase-dot').forEach((dot, index) => {
            dot.classList.toggle('active', index === this.currentPhaseValue)
        })

        // Show active phase card
        this.element.querySelectorAll('.phase-card').forEach((card, index) => {
            card.classList.toggle('active', index === this.currentPhaseValue)
        })
    }

    // Setup swipe gesture detection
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

            // Only trigger if horizontal swipe is dominant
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
        }
    }

    previousPhase() {
        if (this.currentPhaseValue > 0) {
            this.currentPhaseValue--
            this.updatePhaseDisplay()
        }
    }

    // Select a set for editing
    selectSet(event) {
        const setCard = event.currentTarget
        const setIndex = parseInt(setCard.dataset.setIndex)

        // Update visual state
        this.element.querySelectorAll('.set-card').forEach(card => {
            card.classList.remove('current')
        })
        setCard.classList.add('current')

        // Update plate selector with planned values
        const plannedWeight = parseFloat(setCard.dataset.plannedWeight)
        const plannedReps = parseInt(setCard.dataset.plannedReps)

        // Dispatch event for plate selector to pick up
        this.dispatch('setSelected', {
            detail: { weight: plannedWeight, reps: plannedReps, setIndex }
        })

        // Update current set
        this.currentSetValue = setIndex
    }

    // Quick complete - double-tap to log with planned values
    quickComplete(event) {
        const setCard = event.currentTarget

        // Prevent if already completed
        if (setCard.classList.contains('completed')) return

        // Mark as completed
        setCard.classList.remove('current', 'pending')
        setCard.classList.add('completed')

        // Update status indicator
        const statusEl = setCard.querySelector('.set-status')
        if (statusEl) {
            statusEl.textContent = '✓'
        }

        // Move to next set
        this.advanceToNextSet()

        // Show toast feedback
        this.showToast('Set gespeichert!')
    }

    // Complete set with current values (from plate selector)
    completeSet() {
        const currentSetCard = this.element.querySelector('.set-card.current')
        if (!currentSetCard) return

        // Get current values from plate selector controller
        // For now, mark as completed
        currentSetCard.classList.remove('current', 'pending')
        currentSetCard.classList.add('completed')

        const statusEl = currentSetCard.querySelector('.set-status')
        if (statusEl) {
            statusEl.textContent = '✓'
        }

        this.advanceToNextSet()
        this.showToast('Set gespeichert!')
    }

    // Add extra set
    addSet() {
        // TODO: Implement adding extra sets
        this.showToast('Extra Set hinzugefügt')
    }

    // Advance to the next pending set
    advanceToNextSet() {
        const allSets = this.element.querySelectorAll('.set-card')
        let foundNext = false

        for (const setCard of allSets) {
            if (setCard.classList.contains('pending')) {
                setCard.classList.remove('pending')
                setCard.classList.add('current')

                const statusEl = setCard.querySelector('.set-status')
                if (statusEl) {
                    statusEl.textContent = '●'
                }

                foundNext = true
                break
            }
        }

        // If no more pending sets in current phase, maybe advance to next phase
        if (!foundNext) {
            // Check if there are more phases
            if (this.currentPhaseValue < this.totalPhasesValue - 1) {
                this.nextPhase()
            }
        }
    }

    // Show workout menu
    showMenu() {
        // TODO: Implement menu (pause, end workout, etc.)
        console.log('Show workout menu')
    }

    // Pick exercise for accessories
    pickExercise() {
        // TODO: Implement exercise search modal
        console.log('Open exercise picker')
    }

    // Select accessory from suggestions
    selectAccessory(event) {
        const exerciseName = event.currentTarget.textContent
        // TODO: Implement accessory selection
        this.showToast(`${exerciseName} ausgewählt`)
    }

    // Start workout timer
    startTimer() {
        this.workoutStartTime = Date.now()
        const timerDisplay = document.querySelector('[data-timer-target="time"]')

        if (timerDisplay) {
            this.timerInterval = setInterval(() => {
                const elapsed = Math.floor((Date.now() - this.workoutStartTime) / 1000)
                const minutes = Math.floor(elapsed / 60)
                const seconds = elapsed % 60
                timerDisplay.textContent = `${minutes}:${seconds.toString().padStart(2, '0')}`
            }, 1000)
        }
    }

    // Show toast notification
    showToast(message) {
        // Create toast element
        const toast = document.createElement('div')
        toast.className = 'toast'
        toast.textContent = message
        toast.style.cssText = `
      position: fixed;
      bottom: 100px;
      left: 50%;
      transform: translateX(-50%);
      padding: 12px 24px;
      background: var(--color-surface-elevated);
      border: 1px solid var(--color-border);
      border-radius: 9999px;
      font-size: 14px;
      font-weight: 600;
      color: var(--color-text-primary);
      box-shadow: 0 4px 12px rgba(0,0,0,0.3);
      z-index: 1000;
      animation: toastIn 0.3s ease-out;
    `

        document.body.appendChild(toast)

        // Remove after delay
        setTimeout(() => {
            toast.style.animation = 'toastOut 0.2s ease-in forwards'
            setTimeout(() => toast.remove(), 200)
        }, 2000)
    }
}
