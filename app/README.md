# Ship's status board

A small Python web app with no dependencies.

```bash
python3 app.py               # then open http://localhost:8000
python3 -m unittest          # run the tests
```

| File | What it does |
|---|---|
| `app.py` | the web server: `/` is the board, `/health` answers `{"status": "ok"}` |
| `board.py` | builds the page |
| `settings.py` | the ship's name, motto and alert |
| `crew/*.json` | one card per crew member |

**How we work:** nobody pushes to `main`. Make a branch, open a pull request, get one review, merge.
