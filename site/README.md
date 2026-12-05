# Ekimei website kit

Static, no build step. Host `site/` anywhere (GitHub Pages, Netlify, Cloudflare Pages).

- `index.html` landing page. Set `APP_STORE_URL` at the bottom once the app is live.
- `privacy.html` and `support.html` are required by App Store Connect. Replace `support@example.com`.
- `style.css` colours are CSS variables at the top (`--green`, `--deep`, `--cream`, `--red`). Dark mode is automatic.
- `lines-lite.json` feeds the line chips. Regenerate after changing `data/lines.json`:
  `python3 -c "import json;L=json.load(open('data/lines.json'));open('site/lines-lite.json','w').write(json.dumps([{'n':l['name'],'c':l['company'],'k':l['color'],'s':len(l['stations']),'ch':l['ch']} for l in L],ensure_ascii=False))"`
- Don't use Apple's App Store badge artwork without following Apple's marketing guidelines. The buttons are plain text.
