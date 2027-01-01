This is an Expo/React Native mobile application. Prioritize mobile-first patterns, performance, and cross-platform compatibility.

## Project links

Tangent (repo: `wikiweb`). Keep this list current; add new links here, not in chat.

| What | Where |
|------|-------|
| Production (web) | https://gotangent.app (`www` 308s to apex; old `tangent-rose.vercel.app` still live) |
| Kanban board | https://github.com/users/prathamudeshmukh/projects/2 |
| Repo | https://github.com/prathamudeshmukh/wikiweb |
| Vercel project | `tangent` (`.vercel/project.json`); CI deploys, Git deploys off |
| EAS project | owner `prathamudeshmukh`, id `cb3128fc-3c20-4bbe-b34a-cb9610fab9c4` |
| Android package | `com.prathamudeshmukh.tangent` |
| Analytics | PostHog US (`us.i.posthog.com`), project *Default project* (688663) |
| Privacy policy | https://gotangent.app/about |
| DNS | Cloudflare, DNS-only CNAMEs to Vercel |
| Spec | `SPEC.md` (source of truth for product decisions) |
| Design system | `DESIGN.md` |
| Agent workflow (Noodle) | `docs/agent-workflow.md` |

## Backlog — what to work on next

The [kanban board](https://github.com/users/prathamudeshmukh/projects/2) is the backlog. Don't keep a copy in the repo.

- **"What next?"** Read the board live, don't answer from memory or docs: `gh project item-list 2 --owner prathamudeshmukh --limit 100 --format json`. Rank by Status (*In progress* → *In review* → *Ready* → *Backlog*), then Priority (P0 → P2) when set, then the `launch-blocker` label, then dependencies stated in the issue bodies. Recommend one item, with the reason.
- **Moving cards:** set *In progress* when work starts and *In review* when its PR opens. Set *Done* only when the PR is merged **and** CI's *Promote to production* job on `main` has succeeded. Merged but not promoted stays *In review*. Use `gh project item-edit` (field and option IDs from `gh project field-list 2 --owner prathamudeshmukh --format json`).
- New issues go on the board (`gh project item-add 2 --owner prathamudeshmukh --url <issue-url>`).

## Expo has changed — do not trust your training data

Expo ships breaking changes every SDK release. APIs you remember are likely renamed, moved, or removed. Before writing any code that touches an Expo, EAS, or React Native API:

1. Read the major version of the `expo` package in `package.json`.
2. Fetch the matching versioned docs: `https://docs.expo.dev/versions/v<major>.0.0/`
3. For anything else, fetch https://docs.expo.dev/llms.txt — an index of all Expo docs with corrections to common LLM misconceptions. Follow its links to the specific page you need; never answer from memory.

## Commands

Use `bunx` instead of `npx` if the project uses bun (`bun.lock` present).

```bash
npx expo install <package>  # ALWAYS use instead of npm/yarn/pnpm/bun add — resolves SDK-compatible versions
npx expo start              # start the dev server
npx expo lint               # lint
npx tsc --noEmit            # typecheck
npx expo-doctor             # diagnose dependency and config issues
npx expo install --fix      # fix incompatible package versions
```

Run lint and typecheck before declaring any task done.

## Navigation & Routing

- Use **Expo Router** for all navigation. Routes live in `src/app/` — every file there is a screen, `_layout.tsx` files define navigators. Keep non-route code (components, hooks, utils) outside `src/app/`.
- Import `Link`, `router`, and `useLocalSearchParams` from `expo-router`.
- Docs: https://docs.expo.dev/router/introduction.md

## Building with EAS

Use EAS to build, sign, and submit the app in the cloud (`eas build`, `eas submit`) and to ship over-the-air updates (`eas update`) — no local Xcode or Android Studio required. Run EAS CLI as `bunx eas-cli <command>` in Bun projects, or `npx eas-cli@latest <command>` otherwise; substitute that for bare `eas` in docs examples.
Docs: https://docs.expo.dev/eas/index.md

## Rules

- If `ios/` and `android/` directories do not exist, they are generated (Continuous Native Generation). Never create or edit them by hand — configure native behavior in `app.json` and config plugins.
- Expo Go only includes its bundled native modules. After adding a library with native code, the app needs a development build: `npx expo run:ios|android` locally, or `eas build --profile development`.
- Prefer recommended Expo modules over third-party libraries, and check your available skills before adding dependencies. Docs: https://docs.expo.dev/versions/latest/index.md

# Brain

The `brain/` directory is an Obsidian vault — persistent memory across sessions.

- **Read first.** Read brain files relevant to your task before acting.
- **Write** after mistakes, corrections, or notable codebase learnings.
- **Structure:** One topic per file. Directories with `[[wikilink]]` indexes — no inlined content.
- **Maintain:** Delete outdated notes and stale artifacts.
