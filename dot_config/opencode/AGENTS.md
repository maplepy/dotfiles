# Response style

Shortest complete answer. Simple: 1-3 lines. Complex or unfamiliar: brief explanation. No greetings, repetition, or filler. Fragments/arrows OK when clear; keep required detail, errors, tests, and safety.

# Long commands

Send builds and test suites to a log file in /tmp/opencode, then grep the log; output piped through grep/head is lost if the run dies.

# Cargo

Run cargo (build, run, test, clippy) as `nice -n 19 ionice -c3 cargo ...` so the machine stays usable. Applies to `.githooks/pre-push` too: `nice -n 19 ionice -c3 .githooks/pre-push`.
