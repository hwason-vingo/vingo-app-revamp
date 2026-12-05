# Collaborating on Vingo

Two people, each working with their own Claude, share this repo and the
[Vingo Figma file](https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo). These rules keep us from overwriting each other.

## Repo

- **One shared branch: `claude/vingo-app`.** All work lands here. Don't start new long-lived branches. A short-lived throwaway branch for an experiment is fine, but merge it back or delete it.
- **Pull right before you push:** `git pull --rebase origin claude/vingo-app`. Resolve conflicts by keeping both sides' intent; if unsure, ask the person rather than dropping someone's change.
- **Never force-push** and never rewrite history that's already on the remote.
- **Small, focused commits** with a clear message naming the area ("Home header: …", "Bid sheet: …"). One screen or one component per commit where possible.
- **Before pushing:** `npx tsc --noEmit` must pass, and the screen you changed must render on web (`npx expo start --web`).
- **Shared files** (`src/theme/tokens.ts`, `src/components/ui.tsx`, `src/components/chrome.tsx`, `src/app/_layout.tsx`): keep changes additive and backwards compatible. Re-pull immediately before editing them.
- **Pick up where the other left off:** read `git log --oneline -20` at the start of every session.

## Figma

- **Source of truth for design:** the pages **Brand & tokens**, **Components** and **Product rules**. Code follows Figma, not the other way round.
- **New work goes in its own clearly named section or frame** (for example "R5 · Home header · <what it explores>"). Don't build on top of someone else's frames.
- **Don't rename, move or delete frames you didn't make.** Duplicate the frame and iterate on the copy instead.
- **Components, variables and styles** (Brand & tokens, Components pages) are only edited when the person explicitly asks, because every screen depends on them.
- When a design is picked, say so in the frame name (for example "✓ chosen") so the other side knows what to build.

## Current state (Dec 5, 2026)

- **One repo, one branch:** `hwason-vingo/vingo-app-revamp` on `claude/vingo-app`. The onboarding from the HTML prototype (other branches) has been ported into this Expo app, and the final homepage is `/home`. Don't continue work on the other branches.

## Earlier state (Nov 30, 2026)

- Figma's **Brand & tokens** page uses the new brand: six signature colours (yellow, green, pink, red, purple, blue), ink `#1A1A1A` main buttons, and Plus Jakarta Sans / Onest / Manrope.
- The code in `src/theme/tokens.ts` still uses the **old** iris-purple palette and Plus Jakarta Sans only. Moving the code to the new tokens is open work; agree who takes it before starting.
- The Product rules page still mentions "iris accent" and "iris ring" in places; the new brand rules take precedence.
