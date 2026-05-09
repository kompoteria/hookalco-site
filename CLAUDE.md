# hookalco-site

Umbrella for generating new projects — this project is a sibling of `kompoteria-sdlc/`. Team-shared SDLC tooling lives there; project-only conventions live below.

Static landing + privacy + support pages for the Hookalco iOS app. Hosted on Cloudflare Pages, auto-deploys on push to `main`.

## SDLC reference

See [`../kompoteria-sdlc/docs/implementation.md`](../kompoteria-sdlc/docs/implementation.md) for the 8-command chain.

If you cloned this project without `kompoteria-sdlc/` as a sibling, run:

```
./fetch-claude-sdlc.sh
```

## Project-specific

- Pure static — no backend, no build step. Edit HTML/CSS directly.
- Cloudflare Pages auto-deploys `main`; preview deploys per PR.
- App Store URLs (`privacy.html`, `support.html`) are referenced from App Store Connect — do not change their paths without updating ASC.
- This project is **legacy** (predates the SDLC chain) — no `docs/idea.md`, `prd.md`, `tech-stack.md`, etc. Add them with the appropriate slash command if scope grows beyond static landing pages.
