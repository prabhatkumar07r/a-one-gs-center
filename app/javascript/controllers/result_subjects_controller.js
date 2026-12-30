import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "template"]

  add(event) {
    event.preventDefault()

    const uniqueId =
      Date.now().toString() + Math.random().toString(36).slice(2)

    const content = this.templateTarget.innerHTML.replace(
      /NEW_RECORD/g,
      uniqueId
    )

    this.containerTarget.insertAdjacentHTML("beforeend", content)
  }

  remove(event) {
    event.preventDefault()

    const item = event.currentTarget.closest(".subject-fields")
    if (!item) return

    const idField = item.querySelector("input[name$='[id]']")

    if (idField && idField.value) {
      const destroyField = item.querySelector("input[name$='[_destroy]']")
      if (destroyField) destroyField.value = "1"
      item.style.display = "none"
    } else {
      item.remove()
    }
  }
}