import { execFile } from "node:child_process"

// In a Herdr worktree (~/.herdr/worktrees/<repo>/<branch>), report the repo as $repo for the sidebar.
const reportRepo = () => {
  const repo = process.cwd().match(/\/\.herdr\/worktrees\/([^/]+)\//)?.[1]
  const pane = process.env.HERDR_PANE_ID
  if (repo && pane)
    execFile("herdr", ["pane", "report-metadata", pane, "--source", "maplepy:repo", "--token", `repo=${repo}`], () => {})
}

// Drops the hardcoded "OC | " from the terminal title (anomalyco/opencode#60415).
export default {
  id: "maplepy.strip-title",
  setup({ renderer }) {
    reportRepo()
    const set = renderer.setTerminalTitle.bind(renderer)
    renderer.setTerminalTitle = (title) => set(title.replace(/^OC \| /, ""))
    return () => {
      renderer.setTerminalTitle = set
    }
  },
}
