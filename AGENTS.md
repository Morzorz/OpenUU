# Repository Guidelines for OpenUU

## Bilingual Documentation & Release Notes (Required)

1. **README files must always be maintained in both English and Simplified Chinese**:
   - `README.md` is the English version (default GitHub landing page).
   - `README.zh-CN.md` is the Simplified Chinese version.
   - Both files must keep a prominent top switcher linking to each other (`English · 简体中文`) and stay in sync whenever features, installation steps, supported platforms, or build commands change.

2. **All future release notes and `CHANGELOG.md` entries must include both English and Simplified Chinese**:
   - **GitHub Release title**: Include both English and Simplified Chinese summaries (e.g., `OpenUU vX.Y.Z — <English summary> / <简体中文摘要>`).
   - **GitHub Release body & `CHANGELOG.md`**: Include a clear `### English` section and a clear `### 简体中文` section covering the same changes accurately.
   - Keep `CHANGELOG.md` and the published GitHub Release notes in sync.

## Website Deployment (`deploy/cloudflare-worker`)

- When modifying static files in `deploy/cloudflare-worker/public/` (`styles.css`, `app.js`, `i18n.js`, or `i18n/*.json`), bump the `?v=...` cache-busting query string in both `deploy/cloudflare-worker/public/index.html` and `I18N_ASSET_VER` in `deploy/cloudflare-worker/public/i18n.js`.
- Always run `./node_modules/.bin/wrangler deploy --dry-run` before `./node_modules/.bin/wrangler deploy`.
