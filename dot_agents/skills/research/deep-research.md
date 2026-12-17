# Choice research

Show the user `[Tier: X] N queries` plus the query list before spawning.

| Tier | When | Queries | Pages per agent |
|---|---|---|---|
| **Quick** | Single entity, no tradeoffs | 2-3 | 1-2 |
| **Standard** | Best choice among options (default when unsure) | 4-6 | 2-3 |
| **Deep** | Broad, multi-faceted, "design X for Y" | 7-9 | 3-4 |

## Queries

Cover these angles in proportion to the query count: direct, comparison ("X vs Y", alternatives), reviews (pros/cons, site:reddit.com), technical (setup, guide), pitfalls (issues, limitations).

Standard example, "best OIDC for homelab":
1. best OIDC provider homelab comparison 2026
2. Authentik vs Authelia vs Keycloak self-hosted
3. Authentik review pros cons reddit
4. lightweight OIDC server homelab
5. self-hosted OIDC alternatives
6. Keycloak vs Authentik resource usage

## Spawn

Launch one `researcher` subagent per query, all in parallel in a single message:

`subagent(prompt="Query: <query>\n\nUse websearch then webfetch. Return structured findings.", agent="researcher")`

Deep tier: add "fetch 3-4 pages per query".

## Reassess

Thin results (few sources, weak consensus) → tell the user, then run a second wave on new angles.

## Report sections

Recommendation (pick + differentiators), comparison table (features, pros, cons), setup complexity, community consensus, gotchas, sources grouped by section.
