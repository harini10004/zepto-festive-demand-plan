# Zepto Festive Season Stocking-Risk Decision Memo

## Headline
Across our 20 active SKUs, committed weekly orders total 33,170 units versus 33,656 planned units (-486 units), leaving 5 of our 8 top festive Focus SKUs under the 80% service-level threshold and requiring 2,117 top-up units per week.

## Context
Category leads must finalize supplier purchase commitments before festive weeks 89–92 begin. Last year's festive weeks (37–40) saw a 22.50% stock-out incidence versus 6.01% in regular weeks, depressing raw festive sales. Against clean-week demand plans, committed units show deficits in **Sweets & Mithai** (9,800 committed vs 10,290 planned, -4.76%) and **Pooja & Decor** (7,030 vs 7,356, -4.43%), while **Dry Fruits & Gifting** (+3.33%) and **Snacks & Beverages** (+1.32%) exceed category plans.

## Insight
Five Focus SKUs face high stock-out risk (`cover_probability < 0.80`): **Ghee 1 L** (0.26), **Kaju Katli 250 g** (0.37), **Incense Sticks** (0.47), **Diya Set** (0.50), and **Cola 2 L** (0.61), whereas **Dates 500 g** (0.94), **Potato Chips** (0.89), and **Cashew Nuts** (0.83) are covered. In the weeks 85–88 hold-back test, clean-week baselines tracked actuals closely within -1.5% to +1.8% across categories. All 8 Focus SKUs pass `shape_flag` as `OK` (largest gap: Ghee 1 L at +52.67 units, or 0.43 × sd), supporting the normal-distribution assumption.

## Recommendation
* **Increase** weekly supplier orders by 2,117 total units across the 5 at-risk Focus SKUs (Category Leads, due before Week 89).
* **Prioritize** immediate top-ups for **Ghee 1 L** (+776 units) and **Kaju Katli 250 g** (+597 units) first (Sweets & Mithai Lead, due in 48 hours).
* **Hold** current supplier commitments for **Dates 500 g**, **Potato Chips**, and **Cashew Nuts** without adding buffer stock (Procurement Lead, due before Week 89).

## Limitations
* **Unobserved demand censoring during stock-outs:** Even after filtering out weeks with `stockout_days > 0`, intradaily stock-outs or store-level cap effects during peak festive hours remain unobserved, and the operational root causes of historical stock-outs are cause unknown from sales logs alone.
* **Uniform category uplift assumption:** Applying a single category-wide uplift multiplier assumes all SKUs within a category scale identically during festive weeks, ignoring item-specific gifting or promotional elasticity.
* **New launch excluded from historical model:** SKU 21 (`Millet Ladoo Gift Box 300 g`) has zero sales history and no confirmed supplier lead time (`NULL`), so its festive stocking risk cannot be quantified with this method.
* **Supplier lead-time constraints:** Lead times range from 2 to 6 days (`Potato Chips` at 2 days vs `Assorted Dry Fruit Box` at 6 days); late top-up orders may not arrive before Week 89 opens.
