# Deploy plan: Leo's new Lumina site (DRAFT, nothing here has been run)

Prepared 2026-12-07 (PT). **Nothing has been pushed or changed on GitHub.** The `origin` remote was removed from this local clone so an accidental push is impossible. Every step below needs Leo's explicit approval and GitHub write access via his account.

## What exists now
- Source: `/workspace/site-lumina/` (local branch `leo-site`, Astro 5 + Tailwind 4, Lumina template, MIT license). Build output goes to `dist/` (rebuildable, not source).
- Live site: repo `ssousaleo/ssousaleo.github.io`, branch `master` (commit `196d31d`, 2020-02-21) holds built Hugo/Academic HTML. It is almost certainly served with Pages "Deploy from a branch: master / (root)". I could not read the Pages settings (not signed in to GitHub), so confirm in Settings → Pages.
- Site config is already set to `url: https://ssousaleo.github.io`, `base: '/'` (user site), and robots.txt/sitemap point there.
- The bundled workflow (`.github/workflows/deploy.yml`: npm ci → npm run build → upload `dist` → deploy-pages) now triggers on pushes to `master` (template default was `main`) and on manual run.

## Recommended path: switch Pages to "GitHub Actions" (the template's intended setup)
1. **Preserve the old site (needed for rollback).**
   - `git tag legacy-hugo-2020-02-21 196d31d && git push origin legacy-hugo-2020-02-21`
   - `git push origin 196d31d:refs/heads/legacy-hugo`
2. **Stage the new site on a review branch (does not deploy).**
   - Clone the repo; `git checkout -b lumina-launch master`.
   - Replace the working tree with the Lumina source: `git rm -rq .`, then copy `/workspace/site-lumina/` in, excluding `.git`, `node_modules`, `dist`. Keep `LICENSE` (MIT requires it). Optionally drop the template docs (`docs/`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `PRODUCT_SPEC.md`, `QUICKSTART.md`, `CHANGELOG.md`, issue/PR templates) and write a short README.
   - Commit and push `lumina-launch`; open a PR into `master`. The workflow only runs on pushes to `master`, so the PR does not deploy anything and the live site is untouched.
3. **Leo reviews** the screenshots and the PR (a local preview: `cd /workspace/site-lumina && npm run build && npm run preview`) and resolves or removes the visible TODOs (see list below).
4. **Cut over (live change happens here).**
   - In GitHub: Settings → Pages → Build and deployment → Source: **GitHub Actions**.
   - Merge the PR into `master`. The workflow builds and deploys. First run may ask to approve the `github-pages` environment.
   - Check https://ssousaleo.github.io/ (home, /publications/, /teaching/, /projects/, /news/, /cv/, /files/cv.pdf). Expect at most a few minutes of stale or 404 content during the first deployment.
5. Tell Scholar/ORCID/LinkedIn/CMU pages the site is unchanged (same URL). Add the URL to ORCID's websites list.

## What changes for visitors
- Same URL (https://ssousaleo.github.io/). New design, content and navigation (About, Publications, CV, Projects, News, Teaching), dark mode, theme picker.
- **Old URLs that go away (404):** `/publication/*` (per-paper pages and `/publication/`), `/project/*`, `/post/*`, `/tags/*`, `/categories/*`, `/talk/`, `/index.xml`, `/home/`. New equivalents: `/publications/`, `/projects/`, `/news/`, `/rss.xml`.
- **URL kept:** `/files/cv.pdf` (the old 2020 CV is copied to `public/files/cv.pdf`, marked outdated on the CV page).
- Old per-paper detail pages (abstracts, BibTeX cite buttons) and the "Skills" block are not carried over. Publications now come from `src/content/publications/papers.bib`.
- Optional: add redirect stub pages for `/publication/` and `/project/` if old links matter (GitHub Pages has no server redirects; use small HTML pages with a meta refresh).

## Rollback
- **Fast (settings only):** Settings → Pages → Source: "Deploy from a branch" → `legacy-hugo` / (root). The old site is served again within minutes, without touching `master`.
- **Full:** on `master`, `git revert -m 1 <merge-commit>` (or `git checkout legacy-hugo-2020-02-21 -- .` and commit), push, and set Pages Source back to "Deploy from a branch: master / (root)".
- The tag and `legacy-hugo` branch keep the old HTML permanently; do not delete them.

## Maintenance notes
- Edit `site.config.yml` for profile, links, theme and which pages are on. Content is in `src/content/`: `about.md`, `publications/papers.bib`, `news/*.md`, `projects/*/index.md`, `teaching/courses.yml`, `cv/cv.yml`.
- Theme: `classic` style with the default palette (cream background, serif type, Carnegie-red accent). Change `theme.style` / `theme.palette` (e.g., `classic` + `navy`; `modern` + `indigo`).
- Local edits I made to template code: social-link labels and a generic link icon (Hero, Footer) for DBLP and CMU Bio; an "outdated PDF" note on the CV page; sample blog posts and sample data removed.
- Node 20 in CI; local build used Node 24 without issues. `npm test` passes (8 tests).
- Screenshots tool: `tools/screenshots.sh`.
