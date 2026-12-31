# PS-1: invoice in, decision out

| File | Job |
|---|---|
| `app/intake.py` | Step 1. Opens any file, unpacks ZIPs and emails, never loses one |
| `app/reader.py` | Step 2. Gemini copies the fields, then plain code checks its answers |
| `app/rules.py` | Steps 3 to 7. Plain rules, no AI. The settings are at the top |
| `app/store.py` | The database (SQLite). Start data is `app/data/reference.xlsx` |
| `app/pipeline.py` | Runs everything: `python app/pipeline.py --reset file1 file2` |
| `app/report.py` | The Excel download |
| `app/server.py`, `app/static/` | The web app: `python app/server.py`, then open http://localhost:8000 |

Set `GEMINI_API_KEY` first and run `pip install -r app/requirements.txt`. Word files also need LibreOffice.
The easiest way to try it is `PS1_app.ipynb` in Google Colab.

## Hosting
`Dockerfile` holds the app with everything it needs, and `render.yaml` sets it up on Render: New, Blueprint, choose the repository, enter `GEMINI_API_KEY`. The key lives only in Render. The paid plan and its disk keep every upload and decision through restarts and updates.

## The web app
- **Check:** drop any file. **Review:** what needs a person. **Dashboard:** invoices, purchase orders used here and uploads, each with its original file. **Vendors** and **Purchase orders:** the records every invoice is checked against. **Export:** the Excel, set up the way you want. **Rules:** the limits, checks and assumptions. **Samples** and **Settings** are at the top right.
- An invoice opens beside our records. Boxes that need attention are marked and can be typed in directly. Line amounts, tax and total are worked out as you type (`app/static/calc.js`).
- An unknown vendor joins the vendor list as New, with the details from its invoice. Nothing from it can be approved until a person confirms it. Names that only look like one of our vendors are not added.
- A purchase order file can be turned into a PO, and vendors and POs can also be uploaded as an Excel file.
- Everyone who opens the link gets their own workspace. Add `?w=some-name` to share one. Settings can reset the demo or start with empty lists.
- Every upload is read live. If Gemini isn't answering, an earlier reading of that exact file is used, and the screen says so.
- A correction writes its own note, which can be changed before saving.
- A change to a vendor or bank detail never approves an invoice by itself. A person has to confirm. Every decision and correction can be undone.
- **Purchase orders** has two tabs: the PO list, and every uploaded invoice with its file. A vendor page shows each of its POs with status and invoices. All files can be downloaded together.
- Settings can save the whole history as one backup file and restore it later, on any server (`app/backup.py`). A workspace nobody uses is removed after 30 days (`KEEP_DAYS`, 365 on Render).
- An invoice page shows all seven steps and what each one found.
- Settings for the server: `GEMINI_API_KEY`, `PORT`, `DATA_DIR`, `DAILY_READS` (documents read per day, 0 for no limit), `CONVERT_AT_ONCE` (1 on a small server), `KEEP_DAYS`, `NOTICE` (a line shown under the upload box).

## Assumptions
- Allowance over a PO: 2%, never more than INR 5,000 (USD 60, EUR 55).
- Amounts are compared before tax. Only approved invoices use up a PO.
- A PO that isn't on the invoice is used only if it scores 80% and is 20 points ahead of the next one.
- Hold means paying could be a mistake or fraud. Review means something is unclear or missing.
- The same service billed twice for the same month and amount goes to a person.
- Nothing is ever paid or emailed automatically.

## Tests
- `testkit/run_pack.py`: all 30 cases with the real AI
- `testkit/test_rules.py`, `test_process.py`, `test_reader.py`, `stress_test.py`: no key needed (also need pypdf, python-pptx)
- `testkit/test_actions.py`: random edits, undos and record changes
- `testkit/test_app.py`: clicks through the web app in Chrome (needs playwright and httpx)
- `testkit/extra.py`: the 14 later files, including unknown vendors
- `testkit/test_calc.js`: the automatic sums (`node testkit/test_calc.js`)
- `testkit/test_blind.py folder`: documents made by someone who hasn't seen the code
