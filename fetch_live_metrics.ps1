# PowerShell script to connect to the local clinical_db PostgreSQL database,
# run analytical queries for all 10 problem statements, and generate a live dashboard.

$env:PGPASSWORD="12345"
$psql = "C:\Program Files\PostgreSQL\17\bin\psql.exe"
$db = "clinical_db"
$user = "postgres"

Write-Host "==========================================================" -ForegroundColor Green
Write-Host " CONNECTING TO LOCAL CLINICAL_DB & COMPUTING DASHBOARD " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Write-Host ""

# Helper function to run psql and get clean output
function Query-DB($sql) {
    return & $psql -U $user -d $db -t -A -c "$sql"
}

# 1. Draft Correction Rate
Write-Host "Calculating AI Draft Correction Rate..." -ForegroundColor Cyan
$edits = [long](Query-DB "SELECT COUNT(*) FROM public.discharge_summary_edits;")
$summaries = [long](Query-DB "SELECT COUNT(*) FROM public.discharge_summaries;")
$eps = [math]::Round(($edits / [math]::Max($summaries, 1)), 2)

# 2. OCR Latency
Write-Host "Calculating OCR Processing Latency..." -ForegroundColor Cyan
$docs = [long](Query-DB "SELECT COUNT(*) FROM public.documents;")
$docsCompleted = [long](Query-DB "SELECT COUNT(CASE WHEN status = 'completed' THEN 1 END) FROM public.documents;")
$docsFailed = [long](Query-DB "SELECT COUNT(CASE WHEN status = 'failed' THEN 1 END) FROM public.documents;")
$ocrLatency = Query-DB "SELECT ROUND(AVG(processing_time_ms)::numeric / 1000, 2) FROM public.documents WHERE status = 'completed';"
if (-not $ocrLatency) { $ocrLatency = 0 }

# 3. Revenue Leakage
Write-Host "Analyzing Revenue Leakage Alerts..." -ForegroundColor Cyan
$insSummaries = [long](Query-DB "SELECT COUNT(*) FROM public.insurance_summaries;")
$leakageWarnings = [long](Query-DB "SELECT COUNT(CASE WHEN revenue_leakage_warning IS NOT NULL AND revenue_leakage_warning != '' AND revenue_leakage_warning != '\N' THEN 1 END) FROM public.insurance_summaries;")
$leakageRate = [math]::Round((100.0 * $leakageWarnings / [math]::Max($insSummaries, 1)), 2)

# 4. ICD Code Review Status
Write-Host "Scanning ICD Code Review Queue..." -ForegroundColor Cyan
$totalICD = [long](Query-DB "SELECT COUNT(*) FROM public.icd_codes;")
$pendingICD = [long](Query-DB "SELECT COUNT(CASE WHEN status = 'pending' THEN 1 END) FROM public.icd_codes;")
$reviewedICD = [long](Query-DB "SELECT COUNT(CASE WHEN status = 'reviewed' THEN 1 END) FROM public.icd_codes;")

# 5. Token Costs
Write-Host "Summing LLM Token Consumption..." -ForegroundColor Cyan
$tokenDischarge = [long](Query-DB "SELECT COALESCE(SUM(total_tokens), 0) FROM public.discharge_summaries;")
$tokenAudit = [long](Query-DB "SELECT COALESCE(SUM(total_tokens), 0) FROM public.auditor_logs;")
$tokenDiet = [long](Query-DB "SELECT COALESCE(SUM(total_tokens), 0) FROM public.diet_plans_new;")
$tokenInsurance = [long](Query-DB "SELECT COALESCE(SUM(total_tokens), 0) FROM public.insurance_summaries;")
$grandTotalTokens = $tokenDischarge + $tokenAudit + $tokenDiet + $tokenInsurance

# Estimated dollar cost ($0.15 per 10k tokens as blended average)
$estCost = [math]::Round(($grandTotalTokens * 0.000015), 2)

# 6. Signature Turnaround
Write-Host "Analyzing Signature Latency..." -ForegroundColor Cyan
$signedSummaries = [long](Query-DB "SELECT COUNT(CASE WHEN approved_at IS NOT NULL THEN 1 END) FROM public.discharge_summaries;")
$mtts = Query-DB "SELECT ROUND(AVG(EXTRACT(EPOCH FROM (approved_at - created_at)) / 3600)::numeric, 2) FROM public.discharge_summaries WHERE approved_at IS NOT NULL;"
if (-not $mtts) { $mtts = "N/A" }

# 7. Dislikes & Quality
Write-Host "Analyzing Summary Feedback..." -ForegroundColor Cyan
$totalFeedback = [long](Query-DB "SELECT COUNT(*) FROM public.summary_feedback;")
$dislikes = [long](Query-DB "SELECT COUNT(CASE WHEN feedback_type = 'dislike' THEN 1 END) FROM public.summary_feedback;")
$likes = [long](Query-DB "SELECT COUNT(CASE WHEN feedback_type = 'like' THEN 1 END) FROM public.summary_feedback;")
$dislikeRate = [math]::Round((100.0 * $dislikes / [math]::Max($totalFeedback, 1)), 2)

# 8. Setup Activation
Write-Host "Analyzing Organization Activation..." -ForegroundColor Cyan
$totalOrgs = [long](Query-DB "SELECT COUNT(*) FROM public.organization;")
$customLetterhead = [long](Query-DB "SELECT COUNT(CASE WHEN custom_letter_head = true THEN 1 END) FROM public.organization;")
$aiEnabled = [long](Query-DB "SELECT COUNT(CASE WHEN ai_enabled = true THEN 1 END) FROM public.organization;")

# 9. Local Translation Compliance
Write-Host "Checking Bilingual Rules..." -ForegroundColor Cyan
$totalRules = [long](Query-DB "SELECT COUNT(*) FROM public.organization_note_rules;")
$activeRules = [long](Query-DB "SELECT COUNT(CASE WHEN enabled = true THEN 1 END) FROM public.organization_note_rules;")
$tamilRules = [long](Query-DB "SELECT COUNT(CASE WHEN note_tamil IS NOT NULL AND note_tamil != '' THEN 1 END) FROM public.organization_note_rules;")

# 10. Diet Plan Biometrics
Write-Host "Scanning Diet Plan BMI metrics..." -ForegroundColor Cyan
$totalDiets = [long](Query-DB "SELECT COUNT(*) FROM public.diet_plans_new;")
$avgBMI = Query-DB "SELECT ROUND(AVG(bmi), 2) FROM public.diet_plans_new;"
$highBMI = [long](Query-DB "SELECT COUNT(CASE WHEN bmi >= 25.0 THEN 1 END) FROM public.diet_plans_new;")
$highBMIRate = [math]::Round((100.0 * $highBMI / [math]::Max($totalDiets, 1)), 2)

# Evaluate Status variables to prevent subexpression complexity in Heredocs (and remove all non-ASCII emoji bytes)
$eps_status = if ($eps -gt 10.0) { "[CRITICAL] HIGH FRICTION: Doctors are heavily editing summaries." } else { "[OK] LOW FRICTION: AI drafts require minimal adjustment." }
$ocr_status = if ($docsFailed -gt 0) { "[WARNING] STABILITY WARNING: $docsFailed document parsing tasks failed." } else { "[OK] EXCELLENT: Zero document failures detected." }
$icd_status = if ($pendingICD -gt 1000) { "[CRITICAL] QUEUE CONGESTION: Massive review backlog stalling insurance claims." } else { "[OK] QUEUE CLEAR: Billing review queue is active." }
$cost_status = if ($estCost -gt 1000.0) { "[WARNING] MARGIN WARNING: Heavy API usage. Consider switching to fine-tuned Llama 3." } else { "[OK] ECONOMICAL: Margin costs are well within normal operating margins." }

$mtts_status = "[OK] FLOW ACTIVE: Quick physician signature cycle."
if ($mtts -ne "N/A") {
    $mttsVal = [double]$mtts
    if ($mttsVal -gt 24.0) {
        $mtts_status = "[CRITICAL] DISCHARGE DELAY: Average signature delays exceed 24 hours, bottlenecking bed turnover."
    }
}

$dislike_status = if ($dislikeRate -gt 15.0) { "[CRITICAL] QUALITY ALERT: Negative feedback is high. Inspect prompt templates." } else { "[OK] HIGH SATISFACTION: Dislike rate is below 15%." }
$activation_status = if ($customLetterhead -lt ($totalOrgs / 2)) { "[WARNING] ONBOARDING FRICTION: Over half of onboarded hospitals have generic letterheads." } else { "[OK] HEALTHY ONBOARDING: High template customization rate." }

Write-Host ""
Write-Host "All metrics collected. Writing to c:\Users\codew\.antigravity\dashboard_live.md..." -ForegroundColor Green

# Construct content with plain-text status lines and clean symbol formatting
$mdContent = @"
# [DASHBOARD] Live Clinical AI Dashboard Reports
**Computed on:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Data Source:** Local PostgreSQL (\`clinical_db\`)

---

## [KPI] Executive Summary KPI Cards

| Metric | Live Database Value | Status / Indicator |
| :--- | :---: | :--- |
| **Active Hospital Tenants** | **$totalOrgs** | $totalOrgs onboarded |
| **Total Patient Cases** | **$summaries** | $summaries patient summaries generated |
| **AI Unit Economic Costs** | **$estCost USD** | Blended API Cost across $grandTotalTokens tokens |
| **Summary Approval Rate** | **$signedSummaries / $summaries** | Approved summaries signed by clinical staff |
| **AI Quality Satisfaction** | **$likes Likes / $dislikes Dislikes** | $((100.0 - $dislikeRate))% Satisfaction Rate |

---

## [DETAILED] Detailed Dashboard Problem Indicators

### 1. AI Draft Correction Overhead (Clinical Friction)
* **Problem**: Too many manual edits per summary draft.
* **Live Indicator**: **$eps edits/summary** ($edits total edits across $summaries summaries).
* **Evaluation**: $eps_status

### 2. OCR Pipeline Performance & Latency
* **Problem**: OCR job failures or lagging parsing queues.
* **Live Indicator**: **$ocrLatency seconds** average processing latency (**$docsCompleted** completed, **$docsFailed** failed).
* **Evaluation**: $ocr_status

### 3. Revenue Leakage Warnings (Preventive Claims ROI)
* **Problem**: Uncaptured billing opportunities in insurance paperwork.
* **Live Indicator**: **$leakageRate% Warning Density** ($leakageWarnings warnings flagged out of $insSummaries summaries).
* **Evaluation**: [INFO] **ROI VALUE**: Catching billing gaps in $leakageRate% of discharge procedures represents a major financial saving.

### 4. ICD-10 Code Review Queue Aging
* **Problem**: Billing codes remaining in 'pending' status due to manual review backlog.
* **Live Indicator**: **$pendingICD Pending Codes** ($reviewedICD reviewed out of $totalICD total).
* **Evaluation**: $icd_status

### 5. AI Token Usage & Unit Economics
* **Problem**: Cost leakage from high-volume token usage.
* **Live Indicator**: **$grandTotalTokens total tokens consumed** (Est. Cost: **$estCost USD**).
  * Discharge Summaries: $tokenDischarge tokens
  * Audit Logs: $tokenAudit tokens
  * Diet Plans: $tokenDiet tokens
  * Insurance Summaries: $tokenInsurance tokens
* **Evaluation**: $cost_status

### 6. Signature Latency (Draft-to-Signature)
* **Problem**: Drafts completed instantly by AI but left unsigned by physicians for too long.
* **Live Indicator**: **$mtts hours** average signature turnaround time.
* **Evaluation**: $mtts_status

### 7. AI Performance Dislikes (Clinical Quality)
* **Problem**: Explicit doctor complaints about AI summaries.
* **Live Indicator**: **$dislikeRate% Dislike Rate** ($dislikes dislikes out of $totalFeedback reviews).
* **Evaluation**: $dislike_status

### 8. Hospital Onboarding Setup Activation
* **Problem**: Registered hospitals failing to customize setups (custom letterheads/settings).
* **Live Indicator**: **$customLetterhead / $totalOrgs** organizations have configured custom letterheads.
* **Evaluation**: $activation_status

### 9. Bilingual Note Rule Translation Adoption
* **Problem**: Regional patients receiving non-localized instructions due to inactive rules.
* **Live Indicator**: **$tamilRules / $totalRules** active note rules contain bilingual translation (Tamil/English).
* **Evaluation**: [INFO] **Bilingual Rules**: Supporting regional patient populations via $tamilRules localized note templates.

### 10. Preventative Care Diet Planning BMI Alignment
* **Problem**: Diet planners missing targets for overweight or high-risk patients.
* **Live Indicator**: **$highBMIRate% High-Risk BMI Rate** ($highBMI patients with BMI >= 25 out of $totalDiets plans; Avg BMI: **$avgBMI**).
* **Evaluation**: [INFO] **PREVENTATIVE CARE**: Active diet planning targeting $highBMIRate% high-risk patients to reduce recovery readmissions.

---

## [ACTIONS] Actionable Operational Next Steps
1. **Reduce Draft Correction Friction**: Focus immediately on template prompts. The **$eps edits per summary** indicates prompt engineering is our highest leverage product improvement.
2. **Setup Custom Success Auto-Reach**: Reach out to the **$($totalOrgs - $customLetterhead)** organizations that haven't customized their PDF letterheads to guide them through system settings.
3. **Billing Speed up**: Accelerate A/R cycles by introducing a multi-approve action for the **$pendingICD** pending ICD-10 codes.
"@

Set-Content -Path "c:\Users\codew\.antigravity\dashboard_live.md" -Value $mdContent
Write-Host "SUCCESS: Live markdown report created at c:\Users\codew\.antigravity\dashboard_live.md!" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
