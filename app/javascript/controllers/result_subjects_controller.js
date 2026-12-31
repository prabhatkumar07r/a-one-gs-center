
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "template", "subjectSelect"]

  connect() {
    let items = this.activeItems()

    if (items.length === 0) {
      this.appendSubject()
      items = this.activeItems()
    }

    items.forEach(item => {
      const select = item.querySelector("select[name$='[subject_name]']")

      if (select?.value) {
        this.applySubjectRules(item, select.value, false)
      }
    })

    if (items.length > 0) {
      this.showSubject(items[0])
    }

    this.refresh()
    this.updatePositions()
  }

  activeItems() {
    return Array.from(this.containerTarget.children).filter(item => {
      if (!item.classList.contains("subject-fields")) return false

      const destroy = item.querySelector("input[name$='[_destroy]']")
      return destroy?.value !== "1"
    })
  }

  appendSubject() {
    if (this.activeItems().length >= 7) {
      alert("Maximum 7 subjects allowed.")
      return null
    }

    const uniqueId =
      Date.now().toString() + Math.random().toString(36).slice(2)

    const content = this.templateTarget.innerHTML.replace(
      /NEW_RECORD/g,
      uniqueId
    )

    this.containerTarget.insertAdjacentHTML("beforeend", content)

    const items = this.activeItems()
    const item = items[items.length - 1]

    if (item) {
      this.showSubject(item)
      this.updatePositions()
    }

    return item
  }

  showSubject(current) {
    this.activeItems().forEach(item => {
      item.hidden = item !== current
    })

    this.currentItem = current
    this.refresh()
  }

  refresh() {
    const selects = this.element.querySelectorAll(
      "select[name$='[subject_name]']"
    )

    const activeSelects = Array.from(selects).filter(select => {
      const item = select.closest(".subject-fields")
      const destroy = item?.querySelector("input[name$='[_destroy]']")
      return item && destroy?.value !== "1"
    })

    const selected = activeSelects
      .map(select => select.value)
      .filter(Boolean)

    activeSelects.forEach(select => {
      Array.from(select.options).forEach(option => {
        if (!option.value) return

        option.disabled =
          selected.includes(option.value) &&
          select.value !== option.value
      })
    })
  }

  subjectChanged(event) {
    const select = event.currentTarget
    const item = select.closest(".subject-fields")

    if (!item || !select.value) return

    this.applySubjectRules(item, select.value, true)
    this.refresh()
  }

  applySubjectRules(item, name, resetObtained = false) {
    const hasPractical =
      name === "Geography" || name === "Home Science"

    const theoryFull = hasPractical ? 70 : 100
    const theoryPass = hasPractical ? 22 : 30
    const practicalFull = hasPractical ? 30 : 0
    const practicalPass = hasPractical ? 12 : 0

    this.setField(item, "theory_full_marks", theoryFull)
    this.setField(item, "theory_pass_marks", theoryPass)
    this.setField(item, "practical_full_marks", practicalFull)
    this.setField(item, "practical_pass_marks", practicalPass)

    const practicalObtained = item.querySelector(
      "input[name$='[practical_obtained_marks]']"
    )

    if (practicalObtained) {
      practicalObtained.value = hasPractical
        ? (resetObtained ? "" : practicalObtained.value)
        : "0"

      practicalObtained.readOnly = !hasPractical
      practicalObtained.required = hasPractical
    }

    if (resetObtained) {
      this.setField(item, "theory_obtained_marks", "")
    }

    this.togglePracticalFields(item, hasPractical)
  }

  setField(item, name, value) {
    const field = item.querySelector(
      `input[name$='[${name}]']`
    )

    if (!field) return

    field.value = value
    field.readOnly = true
  }

  togglePracticalFields(item, visible) {
    const fullField = item.querySelector(
      "input[name$='[practical_full_marks]']"
    )

    if (!fullField) return

    const firstColumn = fullField.closest(".col-md-4")
    if (!firstColumn) return

    const heading = firstColumn.previousElementSibling

    const fields = [
      firstColumn,
      firstColumn.nextElementSibling,
      firstColumn.nextElementSibling?.nextElementSibling
    ]

    if (heading) heading.hidden = !visible

    fields.forEach(field => {
      if (field) field.hidden = !visible
    })
  }

  next(event) {
    event.preventDefault()

    const item = event.currentTarget.closest(".subject-fields")
    if (!item) return

    const select = item.querySelector("select[name$='[subject_name]']")

    if (!select?.value) {
      alert("Please select a subject first.")
      select?.focus()
      return
    }

    const theory = item.querySelector(
      "input[name$='[theory_obtained_marks]']"
    )

    if (!theory || theory.value.trim() === "") {
      alert("Please enter Theory Obtained Marks.")
      theory?.focus()
      return
    }

    const hasPractical =
      select.value === "Geography" || select.value === "Home Science"

    if (hasPractical) {
      const practical = item.querySelector(
        "input[name$='[practical_obtained_marks]']"
      )

      if (!practical || practical.value.trim() === "") {
        alert("Please enter Practical Obtained Marks.")
        practical?.focus()
        return
      }
    }

    const items = this.activeItems()
    const index = items.indexOf(item)

    this.updatePositions()

    if (items[index + 1]) {
      this.showSubject(items[index + 1])
    } else if (items.length < 7) {
      this.appendSubject()
    } else {
      alert("All 7 subjects have been entered. You can now save the result.")
    }
  }

  updatePositions() {
    this.activeItems().forEach((item, index) => {
      const position = item.querySelector("input[name$='[position]']")
      if (position) position.value = index + 1
    })
  }

  remove(event) {
    event.preventDefault()

    const item = event.currentTarget.closest(".subject-fields")
    if (!item) return

    const idField = item.querySelector("input[name$='[id]']")

    if (idField?.value) {
      const destroy = item.querySelector("input[name$='[_destroy]']")
      if (destroy) destroy.value = "1"
      item.hidden = true
    } else {
      item.remove()
    }

    const remaining = this.activeItems()

    if (remaining.length > 0) {
      this.showSubject(remaining[0])
    } else {
      this.appendSubject()
    }

    this.refresh()
    this.updatePositions()
  }
}
