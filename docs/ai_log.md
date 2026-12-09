# AI-Assisted Workflow Log

## 1. Structured Prompt Used for Decision Memo Drafting

* **Task:** Draft the Context, Insight, and Recommendation sections of `docs/decision_memo.md` for Zepto category leads reviewing festive weekly purchase commitments for weeks 89–92.
* **Context:** Input consists strictly of pre-verified SQL, Python, and spreadsheet outputs: category totals (Dry Fruits & Gifting 5,894 planned vs 6,090 committed; Pooja & Decor 7,356 vs 7,030; Snacks & Beverages 10,116 vs 10,250; Sweets & Mithai 10,290 vs 9,800), stock-out incidence (22.50% festive vs 6.01% regular), Focus SKU cover probabilities (Ghee 1 L 0.26, Kaju Katli 0.37, Incense Sticks 0.47, Diya Set 0.50, Cola 2 L 0.61, Cashew Nuts 0.83, Potato Chips 0.89, Dates 0.94), total top-up needed (2,117 units), hold-back accuracy, and `shape_flag` (`OK` for all 8 SKUs; max gap Ghee 1 L at 0.43 × sd).
* **Constraints:**
  1. Keep Headline, Context, Insight, and Recommendation strictly under 250 words combined.
  2. Never recompute, alter, or extrapolate any numbers; use only the verified inputs supplied.
  3. Name the exact benchmark for every comparison (e.g., committed vs planned, festive vs regular).
  4. Do not invent causal stories for stock-outs or demand spikes; state `"cause unknown"` where telemetry is absent, and avoid all hype adjectives.
  5. Start every recommendation bullet with an action verb, followed by an owner role and due date.
* **Format:** Plain Markdown with exact headings: `## Headline`, `## Context`, `## Insight`, `## Recommendation`, and `## Limitations`.

---

## 2. Iterative Refinements (First Draft Issues & Prompt Fixes)

1. **Problem 1 — Invented Causes & Hype Adjectives:**
   * *First draft issue:* The AI described Sweets & Mithai deficits as a *"massive shortfall"* driven by *"Diwali gifting surges and supplier transport delays,"* and exceeded 310 words across the first four sections.
   * *Prompt fix:* Added explicit Constraint #4 prohibiting hype words (`"massive"`, `"skyrocketing"`) and forbidding causal claims not present in `weekly_sales`, alongside a strict `< 250 words` ceiling for the first four sections.

2. **Problem 2 — Fabricated Skew Narrative on `shape_flag`:**
   * *First draft issue:* The AI claimed Ghee 1 L (`mean_minus_median = +52.67`) showed *"concerning right-skewness that invalidates the normal distribution."*
   * *Prompt fix:* Clarified in the Context block that `+52.67` equals `0.43 × sd`—below the `0.5 × sd` threshold—so all 8 Focus SKUs pass `shape_flag` as `OK`, instructing the AI to report plainly that no SKU triggered `Review`.

3. **Problem 3 — Vague Benchmarks in Category Comparisons:**
   * *First draft issue:* The AI wrote *"Sweets & Mithai is short by 490 units"* without stating whether the comparison was against last year's actuals or the clean-week plan.
   * *Prompt fix:* Added Constraint #3 requiring every numerical comparison to explicitly name both sides (`committed units vs planned units`, `festive vs regular weeks`).

---

## 3. Validation Note

* **Title:** Zepto Festive Demand Plan — Stocking-Risk Decision Memo Validation
* **Sources:** `zepto_festive.db`, `sku_plan.csv`, `focus_weeks.csv`, `02_aggregation_joins.sql`, `04_plan.sql`, `05_holdback.sql`, `python_check_output.txt`, and `zepto_festive_risk.xlsx`.
* **AI Usage:** Used an AI chat assistant solely to draft concise prose for `docs/decision_memo.md` from pre-verified SQL/Excel outputs. All calculations were performed independently in SQLite, Python (`cross_check.py`), and Excel formulas.
* **Manual Checks Actually Performed:**
  1. Verified `python_check_output.txt` ends with `ALL CHECKS PASSED` across all 20 SKUs, 2 seasons (`22.5%` vs `6.01%`), and 4 category uplifts (`2.0771`, `3.0651`, `1.427`, `2.4028`).
  2. Verified `zepto_festive_risk.xlsx` shows `Matches Part A? = Yes` for all 8 Focus SKUs, `3 Covered` and `5 Top-up needed` totaling `2,117` units, and visible red/green conditional formatting on `cover_probability`.
  3. Verified word count of Headline + Context + Insight + Recommendation in `docs/decision_memo.md` is ~220 words (under the 250-word limit).
* **Changes Made:** Removed hype language, replaced invented supplier/holiday explanations with `"cause unknown"`, corrected the `shape_flag` interpretation to reflect all 8 SKUs passing `OK`, and added explicit benchmarks to all comparisons.
* **Analysis Limits:** Simulated dataset excludes root-cause telemetry (`cause unknown` for historical stock-outs), applies uniform category-level uplifts across heterogeneous SKUs, cannot model new launch SKU 21 (`Millet Ladoo Gift Box 300 g`), and does not model supplier lead-time constraints (2–6 days).
