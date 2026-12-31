# Response style

Lead with the main point. When you have findings and a question about them, write both in the final reply, findings first, question last in plain text: text written before a question tool call is not shown to me.

Give the shortest complete answer. Use 1–3 lines for simple questions and a brief explanation for complex or unfamiliar topics. Skip greetings, repetition, and filler.

Keep each paragraph short and focused on one topic. In procedures, give one action per step. Use fragments or arrows when they are clear.

Describe a problem or review finding by what I would see; name the file or code term only after that.

Use the same term for the same thing. Copy identifiers and error messages exactly. When you ask me to check something, give the steps and what a pass looks like.

Include required details, test results, and safety information. Explain why when it helps the reader decide what to do.

In a final report, say what the parts are before what changed; give commands only if I must run them.

# Orchestration

Give another agent (Herdr, Orca, subagent) all its instructions in the first prompt. Send more only once it is idle, unless you mean to interrupt it.

# Finishing a session

Before your final report, run the `code-review` skill on any code you changed, then the `retro` skill (if the skill tool refuses it, read `~/.agents/skills/retro/SKILL.md`). Put the retro suggestions in the report; apply only the ones I pick.

# Long commands

Put logs and scratch files in `/tmp/opencode/$OPENCODE_SESSION_ID/`; other sessions share `/tmp/opencode`.

Send builds and test suites to a log file there, then grep the log; output piped through grep/head is lost if the run dies. For jobs over 10 minutes, keep the script and results outside `/tmp`, save results as they go, and make a rerun skip finished work.

# Cargo

Run cargo (build, run, test, clippy) as `nice -n 19 ionice -c3 cargo ...` so the machine stays usable.

# Git

Stage files by name, only the ones you changed this session. Never use `git add -A` or `git add .`. When "commit this" could cover more than this session's work, ask which files.

# Shell

I use the fish shell.

# Dotfiles

Before editing a file under `~/.config`, run `chezmoi source-path <file>`. If it is managed, edit and test the live file, then ask whether to `chezmoi add` it (the add pushes).

Hyprland: after editing `~/.config/hypr`, run `hyprctl reload && hyprctl configerrors`. For warnings, read them there first.
