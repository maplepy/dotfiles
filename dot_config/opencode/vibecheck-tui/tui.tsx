/** @jsxImportSource @opentui/solid */
import { Plugin } from "@opencode/plugin/tui"
import { createSignal, onCleanup } from "solid-js"
import fs from "fs"
import os from "os"
import path from "path"

const statePath = path.join(
  process.env.XDG_CONFIG_HOME || path.join(os.homedir(), ".config"),
  "opencode",
  ".vibecheck-active",
)
const read = () => {
  try {
    return fs.readFileSync(statePath, "utf8").trim() === "on"
  } catch {
    return false
  }
}

export default Plugin.define({
  id: "vibecheck.tui",
  setup: (ctx) => {
    ctx.ui.slot({
      append: "prompt.footer.status",
      render: () => {
        const [on, setOn] = createSignal(read())
        const timer = setInterval(() => setOn(read()), 500)
        onCleanup(() => clearInterval(timer))
        return (
          <text>
            <span style={{ fg: ctx.theme.text.base }}> vc: </span>
            <span style={{ fg: on() ? ctx.theme.text.feedback.success.base : ctx.theme.text.muted }}>
              {on() ? "on" : "off"}
            </span>
          </text>
        )
      },
    })
  },
})
