import { Controller } from "@hotwired/stimulus"

const SUBMIT_DELAY = 250
const MONTHS_PER_YEAR = 12
const MAX_YEARS = 40

// Keeps each number box and its slider in step, and recalculates as the user
// types. The sums are done on the server; the form works without this script.
// Number and slider targets are paired by their order in the form.
export default class extends Controller {
  static targets = ["number", "slider", "tenure", "tenureSlider"]

  disconnect() {
    this.cancel()
  }

  syncSliders() {
    this.numberTargets.forEach((number, i) => { this.sliderTargets[i].value = number.value })
  }

  syncNumbers({ target }) {
    this.numberTargets[this.sliderTargets.indexOf(target)].value = target.value
  }

  convertTenure({ target }) {
    const toMonths = target.value === "months"
    this.tenureSliderTarget.max = toMonths ? MAX_YEARS * MONTHS_PER_YEAR : MAX_YEARS

    const tenure = this.tenureTarget.valueAsNumber
    if (Number.isNaN(tenure)) return

    this.tenureTarget.value = toMonths
      ? Math.round(tenure * MONTHS_PER_YEAR)
      : Number((tenure / MONTHS_PER_YEAR).toFixed(2))
    this.syncSliders()
  }

  queue() {
    this.cancel()
    this.timer = setTimeout(() => this.element.requestSubmit(), SUBMIT_DELAY)
  }

  cancel() {
    clearTimeout(this.timer)
  }
}
