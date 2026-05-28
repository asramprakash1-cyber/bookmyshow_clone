# [DASHBOARD] Live Clinical AI Dashboard Reports
**Computed on:** 2026-05-22 13:05:15
**Data Source:** Local PostgreSQL (\clinical_db\)

---

## [KPI] Executive Summary KPI Cards

| Metric | Live Database Value | Status / Indicator |
| :--- | :---: | :--- |
| **Active Hospital Tenants** | **90** | 90 onboarded |
| **Total Patient Cases** | **3882** | 3882 patient summaries generated |
| **AI Unit Economic Costs** | **3781.83 USD** | Blended API Cost across 252122303 tokens |
| **Summary Approval Rate** | **0 / 3882** | Approved summaries signed by clinical staff |
| **AI Quality Satisfaction** | **80 Likes / 9 Dislikes** | 89.89% Satisfaction Rate |

---

## [DETAILED] Detailed Dashboard Problem Indicators

### 1. AI Draft Correction Overhead (Clinical Friction)
* **Problem**: Too many manual edits per summary draft.
* **Live Indicator**: **25.02 edits/summary** (97142 total edits across 3882 summaries).
* **Evaluation**: [CRITICAL] HIGH FRICTION: Doctors are heavily editing summaries.

### 2. OCR Pipeline Performance & Latency
* **Problem**: OCR job failures or lagging parsing queues.
* **Live Indicator**: **0 seconds** average processing latency (**0** completed, **44** failed).
* **Evaluation**: [WARNING] STABILITY WARNING: 44 document parsing tasks failed.

### 3. Revenue Leakage Warnings (Preventive Claims ROI)
* **Problem**: Uncaptured billing opportunities in insurance paperwork.
* **Live Indicator**: **99.86% Warning Density** (3686 warnings flagged out of 3691 summaries).
* **Evaluation**: [INFO] **ROI VALUE**: Catching billing gaps in 99.86% of discharge procedures represents a major financial saving.

### 4. ICD-10 Code Review Queue Aging
* **Problem**: Billing codes remaining in 'pending' status due to manual review backlog.
* **Live Indicator**: **21860 Pending Codes** (0 reviewed out of 21871 total).
* **Evaluation**: [CRITICAL] QUEUE CONGESTION: Massive review backlog stalling insurance claims.

### 5. AI Token Usage & Unit Economics
* **Problem**: Cost leakage from high-volume token usage.
* **Live Indicator**: **252122303 total tokens consumed** (Est. Cost: **3781.83 USD**).
  * Discharge Summaries: 176554323 tokens
  * Audit Logs: 0 tokens
  * Diet Plans: 37285598 tokens
  * Insurance Summaries: 38282382 tokens
* **Evaluation**: [WARNING] MARGIN WARNING: Heavy API usage. Consider switching to fine-tuned Llama 3.

### 6. Signature Latency (Draft-to-Signature)
* **Problem**: Drafts completed instantly by AI but left unsigned by physicians for too long.
* **Live Indicator**: **N/A hours** average signature turnaround time.
* **Evaluation**: [OK] FLOW ACTIVE: Quick physician signature cycle.

### 7. AI Performance Dislikes (Clinical Quality)
* **Problem**: Explicit doctor complaints about AI summaries.
* **Live Indicator**: **10.11% Dislike Rate** (9 dislikes out of 89 reviews).
* **Evaluation**: [OK] HIGH SATISFACTION: Dislike rate is below 15%.

### 8. Hospital Onboarding Setup Activation
* **Problem**: Registered hospitals failing to customize setups (custom letterheads/settings).
* **Live Indicator**: **13 / 90** organizations have configured custom letterheads.
* **Evaluation**: [WARNING] ONBOARDING FRICTION: Over half of onboarded hospitals have generic letterheads.

### 9. Bilingual Note Rule Translation Adoption
* **Problem**: Regional patients receiving non-localized instructions due to inactive rules.
* **Live Indicator**: **22 / 22** active note rules contain bilingual translation (Tamil/English).
* **Evaluation**: [INFO] **Bilingual Rules**: Supporting regional patient populations via 22 localized note templates.

### 10. Preventative Care Diet Planning BMI Alignment
* **Problem**: Diet planners missing targets for overweight or high-risk patients.
* **Live Indicator**: **8.03% High-Risk BMI Rate** (231 patients with BMI >= 25 out of 2878 plans; Avg BMI: **25.74**).
* **Evaluation**: [INFO] **PREVENTATIVE CARE**: Active diet planning targeting 8.03% high-risk patients to reduce recovery readmissions.

---

## [ACTIONS] Actionable Operational Next Steps
1. **Reduce Draft Correction Friction**: Focus immediately on template prompts. The **25.02 edits per summary** indicates prompt engineering is our highest leverage product improvement.
2. **Setup Custom Success Auto-Reach**: Reach out to the **77** organizations that haven't customized their PDF letterheads to guide them through system settings.
3. **Billing Speed up**: Accelerate A/R cycles by introducing a multi-approve action for the **21860** pending ICD-10 codes.
