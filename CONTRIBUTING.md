# Editing this site

`README.md` and `zh-tw.md` are the sources of <https://newsleopard.github.io/claude-mcp-docs/>. Keep the two languages in step.

GitHub Actions is disabled for this organization, so GitHub Pages cannot build the pages. It publishes `index.html`, `zh-tw.html`, and `assets/` exactly as committed. After you change a source file or `_config.yml`:

1. Run `tools/site/build.sh` (needs Ruby and Bundler; the first run takes a few minutes).
2. Commit the rebuilt files in the same pull request.

`tools/site/build.sh --check` fails when the committed pages do not match the sources. Do not edit the built files by hand, and do not delete `.nojekyll`: without it the site stops updating.
