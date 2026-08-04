# Clinical IT Support Knowledge Base

**KB Document:** Clinical Operations Reference  
**Version:** 2.1  
**Last Updated:** August 2026  
**Audience:** IT Support Team, Clinical Staff, IT Management  
**Scope:** 200+ healthcare locations, 2,000+ clinical users

---

## Table of Contents

1. [Clinical Systems Overview](#1-clinical-systems-overview)
2. [EHR (Electronic Health Record) Support](#2-ehr-support)
3. [eMAR (Electronic Medication Administration Record) Support](#3-emar-support)
4. [PACS (Picture Archiving & Communication System) Support](#4-pacs-support)
5. [eCOA (Electronic Clinical Outcome Assessment) Support](#5-ecoa-support)
6. [Emergency Escalation Procedures](#6-emergency-escalation-procedures)
7. [HIPAA & Security Considerations](#7-hipaa--security-considerations)
8. [Troubleshooting Decision Trees](#8-troubleshooting-decision-trees)
9. [Tier 1 vs Tier 2 Responsibilities](#9-tier-1-vs-tier-2-responsibilities)

---

## 1. Clinical Systems Overview

### 1.1 Priority & Criticality Ratings

| System | Vendor | Version | Users | Criticality | Patient Care Impact |
|--------|--------|---------|-------|-------------|-------------------|
| **EHR** | Epic | 2024 | 1,800+ | **CRITICAL** | Direct (medical records access) |
| **eMAR** | Cerner | 2024.1 | 950+ | **CRITICAL** | Direct (medication administration) |
| **PACS** | Philips | Enterprise 3.0 | 650+ | **HIGH** | Direct (diagnostic images) |
| **eCOA** | Atom5 | 8.2 | 300+ | **HIGH** | Clinical trials/outcomes |
| **Lab Info System** | Medidata | 2024 | 400+ | **HIGH** | Support (lab results delivery) |
| **Pharmacy Info** | IV One | 7.5 | 200+ | **HIGH** | Support (pharmacy management) |

### 1.2 System Dependencies & Failover

```
Critical Path for Patient Care:

Active Directory (User Authentication)
  ↓
EHR (Epic) — PRIMARY SYSTEM
  ├─ Depends on: Database Server, Network, VPN
  ├─ Failover: Secondary data center (DR site)
  └─ Recovery Time Objective (RTO): 15 minutes
    (patients can't wait longer without manual charting)

  ├→ eMAR (Cerner) — INTEGRATES WITH EHR
  │   ├─ Receives med orders from EHR
  │   ├─ Sends completion records to EHR
  │   └─ If down: Nurses must print orders (manual administration)
  │
  ├→ PACS (Philips) — INTEGRATES WITH EHR
  │   ├─ Receives imaging orders from EHR
  │   ├─ Sends image links to EHR
  │   └─ If down: Radiologists view via web interface (slower)
  │
  └→ Lab Info (Medidata)
      ├─ Receives lab orders from EHR
      ├─ Sends results to EHR
      └─ If down: Results delayed until system recovery
```

---

## 2. EHR Support

### 2.1 Common EHR Issues & Solutions

#### Issue: User Cannot Log In
```
Symptom: "Authentication Failed" or "Invalid Credentials"

Tier 1 Troubleshooting:
├─ Step 1: Verify EHR service status
│  └─ Go to: [status.epic.company.com]
│  └─ If RED: System down → Wait for recovery
│
├─ Step 2: Test network connectivity
│  └─ Ping: [epic-server.company.com]
│  └─ If fails: Network issue → Escalate to Network team
│
├─ Step 3: Verify user credentials
│  └─ Check: User email matches directory
│  └─ Check: User license is active (not expired)
│  └─ Check: User is member of "EHR_Users" group
│  └─ If issues found: Contact IT to fix
│
├─ Step 4: Clear browser cache
│  └─ Ctrl + Shift + Delete (select "Cached images/files")
│  └─ Retry login
│
├─ Step 5: Try different browser
│  └─ If it works in Chrome but not Edge: Browser issue
│  └─ Clear browser extensions, update to latest version

Tier 2 Escalation (if still failing):
├─ Check AD account status (locked? password expired?)
├─ Verify EHR user account is provisioned
├─ Check application logs for auth errors
├─ Contact Epic support if application error
└─ Alternative: Temporary account reset + password change

Expected Resolution Time: 15-30 minutes (P1)
```

#### Issue: EHR Slow/Hanging
```
Symptom: "Page loading slowly", "System timeout", "504 error"

Tier 1 Troubleshooting:
├─ Step 1: Check if it's your device or system-wide
│  └─ Ask: "Can colleagues access EHR normally right now?"
│  └─ If YES (others fine): Device-specific → Go to step 2
│  └─ If NO (others also slow): System issue → Go to step 3
│
├─ Step 2: Device-specific troubleshooting
│  ├─ Restart browser
│  ├─ Clear cache + cookies
│  ├─ Check device CPU/memory (Task Manager)
│  │  └─ If >85% usage: Close unnecessary programs
│  ├─ Restart computer
│  └─ Retry EHR
│
├─ Step 3: System-wide performance check
│  ├─ Check EHR monitoring dashboard: [monitoring.epic.company.com]
│  ├─ Look for: High CPU, Memory, Disk usage
│  ├─ Check database response time: Should be <500ms
│  ├─ If high: System overloaded
│  │  ├─ Notify EHR team: "System slow, response times elevated"
│  │  └─ Check if planned maintenance happening
│  └─ If normal: Application issue → Escalate to Tier 2

Tier 2 Escalation:
├─ Review database query performance logs
├─ Identify slow-running queries
├─ Optimize or kill blocking queries
├─ Contact Epic vendor support if endemic issue
└─ May require planned maintenance (after-hours)

Expected Resolution Time: 30-60 minutes (P1 or P2)
```

#### Issue: Clinical Orders Not Appearing in eMAR
```
Symptom: Nurse placed medication order in EHR, 
         but order doesn't appear in eMAR for 5+ minutes

Tier 1 Troubleshooting:
├─ Step 1: Verify order was placed in EHR
│  └─ Have prescriber check: "Was order submitted (green checkmark)?"
│  └─ If NO: Order not saved → Tell them to submit
│  └─ If YES: Go to step 2
│
├─ Step 2: Check eMAR for the order
│  └─ Nurse opens eMAR → "Medication Admin" tab
│  └─ Refresh: F5 or "Refresh Orders"
│  └─ If order appears: Resolved (just delay)
│  └─ If order still missing: Go to step 3
│
├─ Step 3: Check integration status
│  └─ EHR→eMAR integration status: [monitoring dashboard]
│  └─ If RED (integration down): 
│     ├─ Wait for integration service to restart
│     └─ eMAR and EHR cannot sync
│  └─ If GREEN: Go to step 4
│
├─ Step 4: Check order status in EHR
│  └─ Prescriber logs into EHR → Order details
│  └─ Look for error message (e.g., "eMAR sync failed")
│  └─ If error visible: Note error code → Escalate

Tier 2 Escalation:
├─ Check EHR→eMAR integration logs
├─ Verify HL7 message was sent
├─ Check if eMAR received message
├─ Restart integration service (if needed)
├─ Contact Epic + Cerner vendor support
└─ Manual order entry in eMAR (if time-critical for patient)

Expected Resolution Time: 10-15 minutes (P1)
NOTE: Patient safety risk if meds are time-critical
```

### 2.2 EHR Emergency Procedures

#### EHR Total Outage Response
```
Detection: EHR completely down (no users can access)

IMMEDIATE ACTIONS (First 5 minutes):
├─ Tier 1 confirms: "EHR down for everyone, not just 1 user"
├─ Create P1 incident: "EHR System Down - Multiple Users"
├─ Notify EHR Tier 2 team (page alert)
├─ Activate war room: [Slack channel] #incident-ehr-down
├─ Inform clinical leadership: "EHR unavailable for [X] minutes"
│  └─ This enables manual charting workflow

DURING OUTAGE (Ongoing):
├─ Every 5 minutes: Check EHR status
├─ Every 15 minutes: Update clinical staff
│  └─ "Still investigating. Meds are critical. 
│      Please use manual order forms."
├─ Tier 2 investigating root cause:
│  ├─ Check if services crashed
│  ├─ Check database connectivity
│  ├─ Check network connectivity
│  └─ Review recent changes/deployments
│
RECOVERY & VERIFICATION (Upon Restart):
├─ Tier 2 restarts services
├─ Test system accessibility: [test.epic.company.com]
├─ Verify database integrity
├─ Test critical workflows (order entry, results)
├─ Notify staff: "EHR is back online"
├─ Monitor for issues (100% availability assurance)
│  └─ Watch logs for errors during startup

POST-INCIDENT (Within 24 hours):
├─ Root cause analysis
├─ Was it preventable?
├─ Any data corruption?
├─ Need emergency change? (hardware replacement, config fix)
├─ Notification to Epic vendor (if it's their bug)
└─ Schedule post-incident meeting with clinical leadership
```

---

## 3. eMAR Support

### 3.1 Common eMAR Issues

#### Issue: Medication Cannot Be Marked as Administered
```
Symptom: Nurse tries to click "Administered" button in eMAR, 
         nothing happens (button frozen or error)

Tier 1 Troubleshooting:
├─ Step 1: Verify network connectivity
│  └─ Can you access other systems? (EHR, email)
│  └─ If NO: Network issue → Check WiFi/VPN
│
├─ Step 2: Try different medication on same patient
│  └─ If other meds work: Issue is specific to this med order
│  └─ If all meds frozen: eMAR system issue → Step 3
│
├─ Step 3: Check eMAR service status
│  └─ Go to: [status.cerner.company.com]
│  └─ If RED: eMAR down → Wait for recovery
│  └─ If GREEN: Go to step 4
│
├─ Step 4: Refresh eMAR / Restart browser
│  └─ Close eMAR window
│  └─ Clear browser cache
│  └─ Log back into eMAR
│  └─ Retry administering med

Tier 2 Escalation:
├─ Check eMAR database locks
├─ Verify patient med order is synced from EHR
├─ Check for pending integration sync
├─ Contact Cerner support if application error
└─ Possible temporary workaround: Mark med as held, retry later

Expected Resolution Time: 10-15 minutes (P1/P2)
NOTE: Medication administration delays require notification
```

#### Issue: Medication Allergy Alert Not Appearing
```
Symptom: Nurse entering order for patient with known allergy,
         eMAR does not show allergy warning

Tier 1 Troubleshooting:
├─ Step 1: Verify allergy is in EHR
│  └─ EHR check: Patient chart → Allergies tab
│  └─ If allergy missing: Add it immediately in EHR
│  └─ Allow 5-10 min for sync to eMAR
│
├─ Step 2: Verify allergy is marked "Active"
│  └─ EHR allergy status: Should say "Active" not "Resolved"
│  └─ If "Resolved": Mark as Active
│
├─ Step 3: Check eMAR allergy profile
│  └─ eMAR patient chart → Allergies
│  └─ If it's there: Alert may be silenced → Go to step 4
│  └─ If missing: Wait for sync, retry
│
├─ Step 4: Check if alert is suppressed for this med
│  └─ Some antibiotics safe despite penicillin allergy
│  └─ Verify pharmacist allowed override

Tier 2 Escalation:
├─ Check EHR→eMAR allergy sync logs
├─ Verify HL7 allergy message sent
├─ Restart sync service
├─ Contact vendor support
└─ Temporary: Add manual warning note in patient chart

Expected Resolution Time: 5-10 minutes (URGENT - Patient Safety Risk)
SAFETY NOTE: Do NOT administer med without verifying allergy status
```

---

## 4. PACS Support

### 4.1 Common PACS Issues

#### Issue: Radiology Images Not Displaying
```
Symptom: Radiologist opens imaging study in PACS web viewer,
         images appear as black boxes or fail to load

Tier 1 Troubleshooting:
├─ Step 1: Verify PACS service is online
│  └─ Check: [status.pacs.company.com]
│  └─ If RED: PACS down → Wait for recovery
│
├─ Step 2: Check browser compatibility
│  └─ Required: Java plugin OR modern browser (Chrome 90+)
│  └─ Test in Chrome first
│  └─ If Chrome works: Browser/plugin issue
│  └─ If Chrome also fails: PACS issue
│
├─ Step 3: Clear browser cache + restart
│  └─ Ctrl + Shift + Delete (clear cache)
│  └─ Restart browser
│  └─ Retry PACS login
│
├─ Step 4: Test download speed
│  └─ PACS performance depends on network bandwidth
│  └─ Run speedtest.net to verify >10 Mbps download
│  └─ If slower: Bandwidth issue → Network team

Tier 2 Escalation:
├─ Check PACS image storage availability
├─ Verify DICOM image format is standard
├─ Check network connectivity to PACS server
├─ Restart image viewer service
└─ Contact Philips vendor support

Expected Resolution Time: 15-30 minutes (P2)
NOTE: Diagnostic delays may impact patient care
```

---

## 5. eCOA Support

### 5.1 Common eCOA Issues

#### Issue: Patient Cannot Complete eCOA Assessment
```
Symptom: Patient opens eCOA link on mobile/tablet,
         form won't load or freezes during completion

Tier 1 Troubleshooting:
├─ Step 1: Verify patient link is valid
│  └─ Check: Link hasn't expired (usually 7-14 days)
│  └─ Check: Link QR code is readable
│  └─ If expired: Generate new link for patient
│
├─ Step 2: Test with different device/browser
│  └─ Try: Desktop browser, different tablet
│  └─ If it works elsewhere: Original device issue
│  └─ If it fails everywhere: eCOA issue
│
├─ Step 3: Check network connectivity
│  └─ Patient WiFi must be working
│  └─ Have patient test: Can they access google.com?
│  └─ If no internet: WiFi issue → Patient to resolve
│
├─ Step 4: Verify eCOA service is online
│  └─ Check: [status.ecoa.company.com]
│  └─ If GREEN and device works elsewhere: Device issue

Tier 2 Escalation:
├─ Check patient record in eCOA database
├─ Verify assessment isn't already completed
├─ Check form logic (any fields blocking completion?)
├─ Regenerate patient link if needed
├─ Contact Atom5 vendor support
└─ May need IT to send new link via secure email

Expected Resolution Time: 15-30 minutes (P2)
```

---

## 6. Emergency Escalation Procedures

### 6.1 Escalation Triggers for Clinical Systems

```
IMMEDIATE P1 ESCALATION (Page alert to on-call manager):

Trigger: Patient Safety Risk

Scenarios:
├─ EHR completely down (users can't access patient records)
├─ eMAR down (nurses can't administer medications)
├─ Lab results not displaying (lab values inaccessible)
├─ Medication allergy alert not working
├─ PACS images not displaying (diagnostic delay)
├─ Any system affecting critical patient care decision
│
Action on Detection:
├─ Tier 1 confirms: "This affects patient care"
├─ Create P1 incident immediately
├─ Send page alert: "[System] Down - Patient Safety Risk"
├─ Jump to Tier 2 (no Tier 1 troubleshooting)
├─ Activate war room
├─ Notify clinical leadership (CNO, Medical Director)
└─ Expected response time: 5-10 minutes (on-call Tier 2)
```

### 6.2 Communication Protocols During Clinical Emergencies

```
P1 Incident Communication Timeline:

T+0 min: Incident detected
└─ Page alert sent to on-call manager

T+3 min: War room initiated
├─ Message to: #incident-critical Slack channel
├─ Content: "[System] down affecting patient care. Investigating."
├─ Include: Incident number, systems affected, # of users

T+10 min: First update to clinical leadership
├─ Message to: Clinical Operations Center (phone call + email)
├─ Content: "Issue identified. [System] is [down/slow/partial]. 
  ETA for resolution: [time]. Workaround: [if available]."

T+20 min: Update every 10 minutes
├─ To: Clinical ops + IT leadership
├─ Include: Progress, % restored, ongoing issues

Resolution: "All users restored. System stable for 30 min."
├─ Message to: Clinical ops + IT leadership
├─ Include: Root cause, duration, preventive action

Post-incident: Within 24 hours
├─ Schedule meeting with clinical leadership
├─ Review impact, preventive measures
├─ Discuss backup procedures if applicable
```

---

## 7. HIPAA & Security Considerations

### 7.1 Access Control for Clinical Systems

#### Principle: Minimum Necessary Access
```
EHR Access Rules:

Nurse can see: Patient charts for patients on their unit
Physician can see: Only their assigned patients (specialty-specific)
Pharmacist can see: Med orders + drug interactions only
IT Admin can see: NO patient data (need special approval for troubleshooting)

Audit Trail:
├─ Every access to patient record is logged
├─ Report: "Who accessed [patient] chart and when"
├─ Unusual access (e.g., IT looking at celebrity patient) 
│  → Requires manager approval or legal review
│
Enforcement:
├─ Role-based access (IT grants access by job role)
├─ Audit monthly for terminated employees
├─ Annual training: "HIPAA & Confidentiality Awareness"
└─ Violation consequences: Termination + potential legal action
```

### 7.2 Incident Reporting & Documentation

#### HIPAA Breach Response
```
If a security incident may expose PHI (Protected Health Information):

Definition of Breach:
├─ Unauthorized access to patient medical records
├─ Unencrypted laptop with patient data lost/stolen
├─ Email with patient names sent to wrong recipient
├─ Ransomware affecting patient database
└─ Insider accessing records they shouldn't

Response Protocol:
├─ T+0: Escalate immediately to Chief Security Officer (CSO)
├─ T+1 hour: Determine scope (how many patients affected?)
├─ T+4 hours: Notify Privacy Officer + Legal
├─ T+24 hours: Determine if breach notification required
│  └─ If >10 patients: Notify media + patients + HHS
│  └─ If <10 patients: Document, notify patients privately
├─ T+30 days: Complete incident investigation
├─ T+60 days: File breach report with HHS
└─ Ongoing: Monitor for misuse of exposed data

Documentation Requirement:
├─ What happened (technical details)
├─ When it was discovered
├─ Who was affected (patient count)
├─ What data was exposed (PHI types)
├─ Root cause analysis
├─ Preventive measures implemented
└─ Regulatory notifications sent

No unauthorized disclosures without patient consent
```

---

## 8. Troubleshooting Decision Trees

### 8.1 "Clinical System Not Working" Decision Tree

```
User reports: "I can't access [clinical system]"

Is the system critical to patient care RIGHT NOW?
├─ YES → P1 Priority (immediate escalation)
│   ├─ Page alert to on-call manager
│   ├─ Notify clinical leadership
│   └─ Begin Tier 2 investigation immediately
│
└─ NO (Can use workaround) → P2 Priority (standard escalation)
    └─ Continue troubleshooting

Can you access the system (does it load)?
├─ NO (completely inaccessible)
│  ├─ Check service status page
│  ├─ Is system down for everyone? 
│  │  ├─ YES → System is down, wait for recovery
│  │  └─ NO → User-specific issue, check next steps
│  └─ Check network connectivity
│
└─ YES (system loads but has issues) → Application issue, escalate to Tier 2

Is this just you or are others affected?
├─ JUST ME → Device/user account issue
│  ├─ Clear cache, restart browser
│  ├─ Verify user account is active/licensed
│  ├─ Try different device
│  └─ If still fails: Tier 2 investigates account
│
└─ MULTIPLE PEOPLE → System/infrastructure issue
   ├─ Check system status page
   ├─ Check database performance
   ├─ Notify Tier 2 + clinical leadership
   └─ Escalate immediately (P1 if patient care impact)
```

### 8.2 "Clinical System Slow" Decision Tree

```
User reports: "[System] is slow today"

Is it affecting patient care (time-critical)?
├─ YES → P1 / P2 Priority
└─ NO → P3 Priority (can wait)

Is it just you or everyone?
├─ JUST YOU
│  ├─ Device problem
│  ├─ Network problem (check bandwidth)
│  ├─ Browser issue (clear cache, update)
│  └─ Restart computer, retry
│
└─ EVERYONE
   ├─ Check system monitoring dashboard
   ├─ Is CPU/Memory/Disk high?
   ├─ Is database response time >500ms?
   ├─ Notify Tier 2: "System slow, investigate DB"
   └─ Check if maintenance happening
```

---

## 9. Tier 1 vs Tier 2 Responsibilities

### 9.1 Responsibility Matrix

| Task | Tier 1 | Tier 2 |
|------|--------|--------|
| Initial incident intake | ✓ | |
| Troubleshoot network/browser issues | ✓ | |
| Restart browser/clear cache | ✓ | |
| Verify user account active/licensed | ✓ | |
| Reset password (documented procedure) | ✓ | |
| Check service status pages | ✓ | |
| Notify clinical leadership (P1 incident) | | ✓ |
| Escalate P1 incidents | ✓ → | ← ✓ |
| Investigation application logs | | ✓ |
| Database investigation/optimization | | ✓ |
| Vendor escalation (Epic, Cerner, etc.) | | ✓ |
| Emergency service restart | | ✓ |
| Post-incident root cause analysis | | ✓ |

### 9.2 Escalation Checklist for Tier 1

Before escalating to Tier 2, Tier 1 should verify:

```
Escalation Checklist:

□ Service status page checked (is system actually down?)
□ Network connectivity verified (ping test)
□ Browser cache cleared and browser restarted
□ User account verified active and licensed
□ Troubleshooting steps documented in ticket
□ Gathered: Error message (if any), username, system name, time issue started
□ Determined: Is this patient-care critical? (P1 vs P2)
□ Documented: Did other users confirm same issue? (system vs user issue)
□ No additional Tier 1 steps available

Add to ticket before escalation:
├─ Summary of steps already tried
├─ Error codes/messages (copy exactly)
├─ User contact info + clinical role
├─ System affected + # users impacted
├─ Business impact (patient care at risk? Yes/No)
└─ Suggested Tier 2 next steps (if known)

Result: Tier 2 doesn't re-do Tier 1 work, can jump straight to investigation
```

---

## Appendix: Quick Contact Reference

| Role | System | Contact | Availability |
|------|--------|---------|--------------|
| EHR Tier 2 Team | Epic | [Slack: #epic-support] | 24/7 |
| eMAR Tier 2 Team | Cerner | [Slack: #cerner-support] | 24/7 |
| PACS Tier 2 Team | Philips | [Slack: #pacs-support] | 24/7 |
| eCOA Tier 2 Team | Atom5 | [Email: ecoa-support@company.com] | Business hours |
| On-Call Manager | Emergency | [Phone: +1-XXX-XXX-XXXX] | 24/7 |
| Security Officer | HIPAA/Breach | [Email: security@company.com] | Business hours |
| Clinical Leadership | P1 Escalation | [Phone: CNO direct line] | 24/7 |

---

**Last Updated:** August 2026  
**Next Review:** February 2027  
**Maintained By:** Clinical IT Support Team
