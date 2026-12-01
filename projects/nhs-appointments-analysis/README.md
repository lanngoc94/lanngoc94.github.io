# NHS Appointments: Capacity and Utilisation Analysis

**Tools:** Python (pandas, NumPy, Matplotlib, Seaborn, TextBlob)
**Case study:** [lanngoc94.github.io/nhs.html](https://lanngoc94.github.io/nhs.html)

## Business question

Does the NHS need more staff, or can it make better use of the capacity it already has? Using NHS England GP appointment data (August 2021 to June 2022), I looked for monthly and seasonal patterns, benchmarked the highest-volume Integrated Care Boards (ICBs), and diagnosed why NHS Buckinghamshire, Oxfordshire and Berkshire West (BOB) ICB saw the steepest fall in appointments.

## Key findings

- **Steepest decline:** BOB ICB's appointments fell 23.4% from the November 2021 peak to April 2022, the largest drop among the ten highest-volume ICBs (peers fell 16% to 22%). It sits 4.6% below the national average of appointments per registered patient.
- **Supply, not demand:** GP and other practice staff volumes both fell by 22% to 25%, while the split between staff types barely moved. This points to a capacity cut, not a change in patient behaviour.
- **Stable booking pattern:** same-day appointments stayed at about 46% of the total in every month, so the booking mix did not destabilise.
- **Social media:** the tweet sample was too sparse and mostly unrelated to the NHS to work as an early-warning signal.
- **Data quality:** a large share of appointments is recorded as "Unmapped" or "Inconsistent Mapping", which limits analysis by service type.

## Explanations tested

| Explanation | Result | Evidence |
|---|---|---|
| Patients changed which staff they saw | Ruled out | GP and Other Practice Staff fell by similar amounts (22.8% and 25.2%); their share barely moved |
| The booking system broke down | Ruled out | Same-day appointments stayed at about 46% of the total every month |
| A switch between phone and face-to-face | Ruled out | Same-day telephone (210K to 180K) and face-to-face (165K to 140K) fell together |
| Just the national seasonal dip | Ruled out | All large ICBs fell after November, but BOB ICB fell furthest (23.4% against 16% to 22%) |
| Less capacity was offered | Supported | Volumes fell across staff and booking types at once while the mix held steady |
| Funding after the financial year ended | Open | Timing fits, but the data has no funding or staffing records to test it |

## Recommendations

1. **Use existing capacity better before hiring.** The drop came from capacity, not demand, so start by redesigning the booking system rather than adding headcount.
2. **Set a trackable target.** BOB ICB would need about 213 more appointments per 1,000 registered patients over the period to match the national rate (4,433 against 4,646).
3. **Learn from same-sized peers.** Humber and North Yorkshire ICB and Hampshire and Isle of Wight ICB had almost the same volume in November 2021 but lost less capacity by April 2022.
4. **Fix service mapping.** About 13.5% of appointments have no usable context type, which hides where capacity goes.
5. **Send automated reminders.** A low-cost way to cut missed appointments and get more out of the capacity that already exists.

## Charts

![Top 10 ICBs, November 2021 vs April 2022](images/icb-benchmark-dumbbell.png)

*Average daily appointments in November 2021 and April 2022 for the ten highest-volume ICBs. Peers fell 16% to 22%; BOB ICB (bottom) fell furthest at 23.4%.*

![GP and other practice staff appointments over time](images/staff-type-trend.png)

*GP and Other Practice Staff volumes rose and fell together, so the drop was not a shift in which staff patients saw.*

![Waiting-time mix over time](images/waiting-time-mix.png)

*BOB ICB's booking lead-time mix barely moved: same-day stayed at about 46% to 48%, so fewer appointments were offered rather than patients waiting longer.*

## Approach

1. Imported and validated three datasets (missing values, data types, date ranges, record counts).
2. Answered descriptive questions: locations, service settings, context types, national categories, busiest months.
3. Built monthly and seasonal trend charts (business days only, UK bank holidays removed) for service settings, context types and national categories.
4. Investigated outliers, such as a spike in planned clinics, by checking whether one ICB drove it and normalising by registered patients.
5. Analysed healthcare-related tweets: hashtag frequency, grouped hashtag categories and TextBlob sentiment.
6. Compared daily utilisation with the NHS planning benchmark of 1.2 million appointments per day, then drilled into BOB ICB by national category, staff type, appointment mode and lead time.

## Method choices

- **Peer group:** the ten highest-volume ICBs in November 2021, the busiest month.
- **Working days for trends:** seasonal trend charts use business days only, with weekends and UK bank holidays removed.
- **Capacity:** each ICB's daily volume (monthly total divided by 30) as a share of the NHS planning guideline of 1.2M appointments a day. November and April both have 30 days, so they compare like for like.
- **Fair size comparisons:** outliers checked as appointments per 1,000 registered patients before being called outliers.
- **Volume and share:** staff-type and lead-time breakdowns checked as both counts and percentage shares, to separate a fall in volume from a change in mix.

## Limitations

- **Unclassified records:** about 13.5% of appointments (40.0M of 296.0M) have no usable context type: 9.8% "Inconsistent Mapping" and 3.7% "Unmapped".
- **Lead times are reliable:** only about 0.06% have an unknown booking lead time.
- **Patient list from a later year:** per-patient rates use a January 2025 registered-patient extract, around two and a half years after the appointment data, so the 4.6% gap and the 213 figure are approximate.
- **Daily figures are estimates:** monthly totals divided by 30, not actual working days.
- **Unusual period:** 11 months straight after the COVID-19 lockdowns may not be a typical year.
- **No reasons recorded:** the data has no reasons for missed appointments and no funding or staffing records.

## Files

| File | Contents |
|---|---|
| [`nhs_appointments_analysis.ipynb`](nhs_appointments_analysis.ipynb) | Full analysis as a Jupyter notebook, with all charts and outputs |
| `images/` | Key charts used in the case study |

## Data

The datasets are not included in this repository. The analysis used `actual_duration.csv`, `appointments_regional.csv`, `national_categories.xlsx` and `tweets.csv` (NHS England appointments in general practice data and a tweet sample), plus `gp-reg-pat-prac-all.csv` (NHS Digital registered patients). Place the files in the same folder as the notebook to run it.

---
Lan Ngoc Mau · [Portfolio](https://lanngoc94.github.io) · [LinkedIn](https://www.linkedin.com/in/lan-ngoc-mau-a2000316b/)
