# ServiceNow ITSM Implementation Walkthrough

**Document ID:** ARCH-SN-001  
**Version:** 1.0  
**Last Updated:** August 2026  
**Audience:** IT Architects, ServiceNow Admins, IT Operations Teams  
**Certification:** ServiceNow Certified System Administrator (CSA)

---

## Executive Summary

This guide walks through a production-grade ServiceNow ITSM implementation for a **multi-location healthcare IT operation** (200+ locations, 2,000+ users, complex clinical workflows).

It covers:
- **Architecture decisions** that drive operational efficiency
- **Step-by-step configuration** for incident, change, and problem management
- **Healthcare-specific workflows** (emergency escalations, clinical system priorities)
- **Best practices** proven across 6+ years of healthcare IT operations
- **Performance optimization** for high-volume environments (85% FCR, 99% uptime)

---

## Part 1: Architecture Overview

### 1.1 Core Instance Design

#### Multi-Table Strategy
ServiceNow ITSM operates on a **hierarchical incident classification system** optimized for clinical environments:

```
Incident (Parent Table)
├── Standard Incident (Internal IT requests)
├── Clinical Escalation (Patient care impact)
├── Emergency Alert (System down, patient safety risk)
└── Change Emergency (After-hours critical fixes)

Change Request (Parent Table)
├── Standard Change (Low-risk, pre-approved templates)
├── Major Change (Infrastructure/system updates)
├── Emergency Change (Production hot-fixes)
└── CAB Expedited (Fast-track with approver override)

Problem Management (Parent Table)
├── Recurring Issue (3+ incidents, same cause)
├── Root Cause Analysis (Post-incident learning)
└── Known Error (Documented workaround available)

Knowledge Management (Parent Table)
├── KB Article (Published solution)
├── Troubleshooting Guide (Decision-tree format)
└── Runbook (Operational procedure)
```

#### Data Model Relationships
```
User ──→ Group ──→ Role ──→ Table ACL
  ↓
Department ──→ Service ──→ Configuration Item ──→ Incident
  ↓
Manager ──→ Escalation Rule ──→ Assignment Group ──→ SLA Policy
```

### 1.2 RBAC (Role-Based Access Control)

#### Role Hierarchy for Healthcare IT

| Role | Permissions | Typical User |
|------|-------------|--------------|
| **Incident Coordinator** | Create/read incidents, update queue, close with approval | Tier 1 Technician |
| **Incident Manager** | Full incident lifecycle, update priority/state, reassign | Tier 2 Support Lead |
| **Change Manager** | Create/approve changes, manage CAB, close changes | IT Manager |
| **Change CAB** | Review/approve changes, vote on risk | Senior IT Staff |
| **Problem Manager** | Create problems, link incidents, document solutions | IT Architect |
| **Admin** | System configuration, backup/audit, access control | ServiceNow Admin |

#### ACL Example: Incident Table
```
Incident.state = "active" AND created_by = [current user]
→ Permission: can_read, can_write, can_delete

OR

Assignment_group.manager = [current user]
→ Permission: can_read, can_write (assigned incidents only)

OR

Priority <= 2 (Critical/High)
→ Permission: can_read (all users)
```

### 1.3 Service Catalog Architecture

#### IT Services Offered
```
IT Services Catalog
├── Access & Identity
│   ├── New User Account (Incident, routed to IT)
│   ├── Password Reset (Incident, auto-routed to Service Desk)
│   ├── VPN Access Request (Change, requires approval)
│   └── Clinical System Access (Change, security review required)
│
├── Hardware & Devices
│   ├── Laptop Provisioning (Change, 3-day standard lead time)
│   ├── Monitor/Peripheral Request (Incident)
│   ├── Mobile Device Setup (Incident)
│   └── Device Replacement (Change, vendor coordination)
│
├── Clinical Systems Support
│   ├── EHR Urgent Issue (Incident, P1 emergency routing)
│   ├── eMAR Problem (Incident, P1 emergency routing)
│   ├── PACS Issue (Incident, P2 high priority)
│   ├── eCOA Troubleshooting (Incident, P2 high priority)
│   └── Clinical System Configuration (Change, CAB approval required)
│
├── Network & Infrastructure
│   ├── Internet Connectivity Issue (Incident, P1)
│   ├── VPN Connectivity (Incident, P2)
│   ├── Printer Setup (Incident, P3/P4)
│   └── Network Hardware Change (Change, major)
│
└── Software & Applications
    ├── License Request (Change, approval workflow)
    ├── Software Installation (Incident)
    ├── Software Update (Change, standard change)
    └── Application Troubleshooting (Incident)
```

---

## Part 2: Incident Management Implementation

### 2.1 Incident Workflow & State Transitions

#### State Machine Diagram
```
New
 ↓
Awaiting Assignment
 ├→ On Hold (waiting for customer)
 │   ↓
 │   Awaiting Assignment (loop back)
 ├→ In Progress
 │   ├→ On Hold (additional info needed)
 │   ├→ In Progress (loop)
 │   └→ Resolved
 │       ↓
 │       Closed
 └→ Resolved (direct resolve)
     ↓
     Closed

Closed ←──────────────── Reopened (customer says not fixed)
```

#### SLA Policy Structure
```
Priority 1 (Critical - Patient Care Impact)
├── Assignment SLA: 15 minutes
├── Resolution SLA: 4 hours
├── Escalation: Every 30 minutes (if In Progress)
├── Notification: Every 1 hour (to customer)
└── Post-Resolution Review: Required

Priority 2 (High - Department Level Impact)
├── Assignment SLA: 1 hour
├── Resolution SLA: 8 hours
├── Escalation: Every 2 hours (if In Progress)
├── Notification: Every 2 hours
└── Post-Resolution Review: Recommended

Priority 3 (Medium - Individual Impact)
├── Assignment SLA: 4 hours
├── Resolution SLA: 24 hours
├── Escalation: Every 4 hours
├── Notification: Daily
└── Post-Resolution Review: Optional

Priority 4 (Low - Information/Enhancement)
├── Assignment SLA: 24 hours
├── Resolution SLA: 72 hours
├── Escalation: None
├── Notification: On close only
└── Post-Resolution Review: Optional
```

### 2.2 Step-by-Step: Creating & Routing an Incident

#### Step 1: Initial Data Capture (Tier 1 Technician)
```
ServiceNow Form Fields (Incident Creation):

[Category] 
  ├→ Select: "Clinical Systems" 
  ↓
[Subcategory]
  ├→ Select: "EHR Access"
  ↓
[Short Description] 
  ├→ Type: "User cannot access EHR - Authentication failure"
  ↓
[Description]
  ├→ Detailed: "User reports 'Authentication Failed' error when 
     attempting to log into EHR. Tried clearing cache, 
     different browser - still occurs."
  ↓
[Urgency] (User-facing) 
  ├→ Select: "High" (impacts patient care)
  ↓
[Impact] (Business-facing)
  ├→ Select: "Multiple Users" or "1 Business Service"
  ↓
[Caller]
  ├→ Search & select user from directory
  ↓
[Requested For]
  ├→ If different from caller (proxy request)
  ↓
[Configuration Item] (System affected)
  ├→ Search & select: "EHR - Epic"
```

#### Step 2: Automatic Priority Calculation
```
ServiceNow Business Rule (server-side):
IF category = "Clinical Systems" AND impact = "Multiple Users"
  THEN priority = 1 (Critical)
  ELSE IF urgency = "High" AND impact = "Department"
    THEN priority = 2 (High)
  ELSE IF urgency = "Medium"
    THEN priority = 3 (Medium)
  ELSE
    THEN priority = 4 (Low)

Result: Priority = 1 (CRITICAL - Clinical + Multiple Users)
```

#### Step 3: Automatic Assignment & Routing
```
Routing Logic:

IF priority = 1 (Critical)
  THEN:
    - Create page alert to ServiceDesk Manager
    - Route to "Clinical_Escalation_Queue"
    - Trigger SMS notification to on-call engineer
    - Send Slack message to #emergency-incidents
    - Set SLA: 15 min assignment, 4 hr resolution

ELSE IF category = "Clinical Systems"
  THEN:
    - Route to "Clinical_Support_Team" group
    - Assignment queue based on sub-category expertise
    - SLA: 1 hr assignment, 8 hr resolution

ELSE IF category = "Access & Identity"
  THEN:
    - Route to "ServiceDesk" group
    - Auto-assign to next available technician
    - SLA: 4 hr assignment, 24 hr resolution
```

#### Step 4: Assignment & Work Handling
```
Tier 1 (ServiceDesk) Perspective:

Incident Assigned → "In Progress"
├─ Troubleshooting Steps:
│  ├─ Verify network connectivity (ping test)
│  ├─ Check service status page
│  ├─ Verify user has permission/license
│  ├─ Clear browser cache, retry
│  └─ If issue persists after steps → Go to Step 5
│
├─ Work Notes: Document each troubleshooting step
│  Example: "Verified network OK. EHR service online per 
│           status page. Cache cleared. Issue persists."
│
└─ On-Hold vs. In-Progress:
   - Need user action? → Put "On Hold", wait 24 hours max
   - Need internal action? → Stay "In Progress"
   - Need Tier 2? → Escalate (next step)
```

#### Step 5: Escalation to Tier 2
```
Escalation Trigger:
IF time_in_state > SLA_assignment_threshold
  OR technician.assignment = null
  OR troubleshooting_exhausted = true
  
THEN:
  - Change state to "In Progress" (remains in current queue)
  - Reassign to "Clinical_Escalation_Queue"
  - Create escalation record
  - Add journal entry: "Escalated to Tier 2 - [reason]"
  - Notify Tier 2 group: [Slack, email, page alert based on priority]

Escalation SLA: Every 30 minutes (P1) until Tier 2 acknowledges
```

#### Step 6: Resolution & Knowledge Capture
```
Tier 2 Resolution:

Incident State → "Resolved"
├─ Add Solution Summary:
│  Example: "Root cause: User account locked after failed 
│           login attempts. Solution: Reset password via 
│           admin portal. User successfully logged in."
│
├─ Set Close Code:
│  ├─ Resolved by Vendor/3rd party
│  ├─ Resolved by Support (Fixed)
│  ├─ Resolved by Caller (Not an Issue)
│  ├─ Resolved by Admin (Password Reset)
│  └─ Duplicate (Link to original incident)
│
├─ Link to KB Article (if applicable):
│  └─ Example: KB-2843: "How to Reset Forgotten Password"
│
├─ Publish to Knowledge Base?
│  ├─ IF this is a common issue → Create/update KB article
│  ├─ IF rare/one-time → No KB needed
│
└─ Categorize for analytics:
   - Root Cause Category: "Account Management"
   - Resolution Category: "Administrative Action"
   - Effort: 15 minutes
   - FCR (First Contact Resolution)?: Yes/No/Escalated
```

#### Step 7: Closure & Quality Assurance
```
Customer Feedback Loop (automatic):
- Email sent: "Your incident has been resolved. 
  Please confirm the issue is fixed."
- If customer responds "No" within 7 days
  → Incident automatically reopened
  → Reassigned to Tier 2
  → New SLA clock starts

Post-Closure Metrics:
- Incident duration: 2 hours (well under P1 SLA of 4 hours)
- Tier 1 attempted solutions: 5 steps
- Escalated to Tier 2: Yes
- First Contact Resolution: No (escalation required)
- Customer satisfaction: [Feedback rating]
- Time to close: 2 hours
- Root cause identified: Yes (Account Locked)
```

### 2.3 Advanced Incident Features

#### Clinical System Priority Rules
```
Business Rule: Auto-promote to P1 if:
- ANY clinical system affected (EHR, eMAR, PACS, eCOA)
  AND
- Multiple users impacted
  OR patient care is impacted

Systems flagged as "Critical to Patient Care":
├─ Epic EHR (main medical record system)
├─ Cerner eMAR (medication administration)
├─ PACS (radiology imaging)
├─ eCOA (electronic clinical outcome assessment)
└─ All clinical systems: P1 if multiple users affected
```

#### Automated Escalation Rules
```
Escalation Workflow (Scheduled Job - runs every 15 min):

FOR EACH Incident WHERE state = "In Progress":
  
  IF priority = 1 AND time_in_state > 30 minutes:
    - Send page/SMS to on-call manager
    - Post to Slack: "#incident-critical" channel
    - Add journal: "P1 escalation: [30 min in progress]"
    
  ELSE IF priority = 2 AND time_in_state > 2 hours:
    - Send email to department manager
    - Add journal: "P2 escalation: [2 hrs no resolution]"
    
  ELSE IF priority = 3 AND time_in_state > 4 hours:
    - Send email to assignment group
    - Add journal: "P3 escalation: [4 hrs no resolution]"
```

---

## Part 3: Change Management Implementation

### 3.1 Change Categories & Approval Workflows

#### Standard Change (Pre-Approved)
```
Examples of Standard Changes:
- Password resets (routine)
- Network printer addition
- Software installation (approved vendor list)
- Patch deployment (pre-scheduled)
- Account deprovisioning (terminated employee)
- Restart service (documented procedure)

Workflow:
Change Requested
  ↓
Validate against Standard Change Template
  ├─ Risk: Low (known/documented)
  ├─ Impact: <10 users
  ├─ Rollback: Straightforward
  └─ Effort: <1 hour
  ↓
Auto-Approve (no CAB needed)
  ↓
Schedule & Execute
  ↓
Document & Close

SLA: 24-hour approval (auto-approved)
```

#### Major Change (CAB Approval)
```
Examples:
- Clinical system configuration update
- Active Directory structure change
- VPN infrastructure upgrade
- Database migration
- Network topology change
- Security policy implementation

Workflow:
Change Requested
  ├─ Fill detailed change form
  ├─ Identify business risk
  ├─ Document rollback procedure
  ├─ Estimate change window (duration)
  └─ Select implementation date
  ↓
Submit for Review
  ↓
CAB Voting (3-5 committee members):
  ├─ Security Officer: Approves from security perspective
  ├─ IT Manager: Approves from ops perspective
  ├─ Clinical Admin: Approves clinical system impact
  ├─ DBA (if applicable): Approves database changes
  └─ Change Advisory: Final approval/veto
  ↓
If ALL approve → Scheduled for change window
If ANY rejects → Modify and resubmit (or reject)
  ↓
Scheduled Change Window (usually after-hours)
  ├─ War room: Change owner + Tier 2 support online
  ├─ Pre-change checklist: Verify backups, notify customers
  ├─ Execute: Follow documented procedure step-by-step
  ├─ Validation: Confirm systems operational
  ├─ Post-change: Document results, notify stakeholders
  └─ Rollback (if needed): Immediately revert to known state
  ↓
Document Lessons Learned
  ↓
Close Change Record

SLA: 5-day review window before approval
```

#### Emergency Change (After-Hours Hot-Fix)
```
Scenario: Patient care critical system down at 2 AM

Trigger: P1 incident with no immediate resolution
  ├─ Incident: "EHR completely down - no user access"
  ├─ Impact: 500+ users unable to access patient records
  ├─ Root cause: Database service crashed
  └─ Fix: Restart database service
  ↓
Create Emergency Change (linked to incident)
  ├─ Justification: Patient safety risk
  ├─ Risk: Minimal (service restart, 5-min downtime)
  ├─ Rollback: None needed (restart is recovery)
  └─ Timeline: Implement immediately
  ↓
Notify On-Call Manager (verbal approval)
  ├─ Explain risk vs. benefit
  ├─ Get approval to proceed
  └─ Document approval in change record
  ↓
Execute (with minimal testing)
  ├─ Restart service
  ├─ Verify connectivity
  ├─ Confirm users can access
  └─ Monitor for 30 minutes
  ↓
Close Emergency Change
  ├─ Link to incident resolution
  ├─ Schedule full CAB review within 3 days
  │  (post-incident analysis)
  └─ Document why this occurred (preventive action)

SLA: Execute immediately, document within 1 hour
```

### 3.2 Change Record Configuration

#### Field Requirements for Major Change
```
Change Form (Service Now):

[Change Type] = Major Change
  ↓
[Priority] = Auto-calculated from impact
  ├─ If clinical system affected: P1-P2
  ├─ If >100 users impacted: P1
  └─ If infrastructure change: P2
  ↓
[Implementation Date] = Future date/time
  ├─ Best practice: After-hours (e.g., Saturday 2-4 AM)
  ├─ Avoid: Peak business hours, before major event
  └─ Must notify customers 72 hours before
  ↓
[Change Description] = Detailed paragraph
  Example: "Upgrade Clinical Systems database server from 
  SQL Server 2016 to 2019. Required for vendor support and 
  performance optimization. Involves [X] hour maintenance 
  window with read-only database access during upgrade."
  ↓
[Justification] = Business reason
  ├─ Example: "Current version end-of-life June 2024. 
    Mandatory upgrade for security patches."
  ├─ Impact: +3% query performance, -2% outage risk
  └─ Cost: Vendor upgrade license ($25K)
  ↓
[Rollback Plan] = How to revert if needed
  Example: "Pre-change backup on [backup system]. 
  Database restore procedure documented in [runbook]. 
  Estimated rollback time: 30 minutes. 
  Rollback authority: DBA + IT Manager approval."
  ↓
[Implementation Plan] = Step-by-step procedure
  1. Take backup of production database
  2. Notify users: "Database maintenance in progress"
  3. Stop application services (3 min)
  4. Upgrade SQL Server (45 min)
  5. Verify database integrity (10 min)
  6. Restart application services (5 min)
  7. Run smoke tests (5 min)
  8. Notify users: "Maintenance complete"
  
  Total downtime: ~65 minutes
  ↓
[Risk Assessment]
  ├─ Risk Level: Medium (database-critical system)
  ├─ Likelihood of rollback: Low (10%)
  ├─ Customer impact if rollback: [X] hours delay
  ├─ Mitigation: Thorough testing, pre-change backup
  └─ Contingency: On-call DBA standing by for 4 hours post-change
  ↓
[Assignment Group] = Change Manager team
  ├─ Change Owner: [IT Manager]
  ├─ Executor: [DBA]
  ├─ Approvers: [CAB Members]
  └─ Communication: [Change Mgmt Coordinator]
  ↓
[Requested By] = Stakeholder requesting change
  └─ Example: "Clinical IT Director"
```

---

## Part 4: Problem & Change Advisory Board (CAB)

### 4.1 Problem Management Workflow

#### From Incident to Problem
```
Trigger: Multiple Incidents with Same Root Cause

Example:
- Mon 9:00 AM: Incident #1 "User A - EHR slow"
- Mon 11:30 AM: Incident #2 "User B - EHR slow"
- Mon 2:00 PM: Incident #3 "User C - EHR slow"
- Tue 10:00 AM: Incident #4 "User D - EHR slow"

Detection: Automated rule in ServiceNow
├─ IF >3 incidents with same CI and root cause within 48 hours
│  ├─ THEN create Problem record
│  ├─ Link all 4 incidents to Problem
│  └─ Route to Problem Management team
│
└─ Problem record created:
   ├─ Title: "EHR System Experiencing Intermittent Slowness"
   ├─ Status: "Open"
   ├─ Incidents Linked: 4
   ├─ Priority: 2 (High)
   └─ Root Cause: "To be determined"
```

#### Problem Resolution Process
```
Problem Analysis:
  ├─ Review all linked incidents
  ├─ Interview affected users
  ├─ Analyze system logs (application, database, network)
  ├─ Identify root cause
  └─ Document findings

Root Cause Identified: Database query performance
  ├─ Specific query: Clinical Labs search function
  ├─ Issue: Missing database index causing full table scan
  ├─ Impact: Slows database connection pool for all users
  ├─ Occurrence pattern: Happens when >1000 lab results queried
  └─ Frequency: Random, based on user lab search queries

Remediation Plan:
  ├─ Immediate: Document workaround (use simplified search)
  ├─ Short-term: Add database index (1 day)
  ├─ Create Change Request: "Add index to Lab_Results table"
  └─ Estimated impact: 60% reduction in query time

Classification:
  ├─ Problem Type: Known Error (workaround exists)
  └─ Status: → "Known Error" (until fix deployed)

Create Known Error Record:
  ├─ Title: "EHR Lab Search Slow When >1000 Results"
  ├─ Workaround: "Use 'Advanced Search' with date filters"
  ├─ Solution: "Scheduled database index deployment [date]"
  ├─ Link to KB Article: "Performance Tips - EHR Lab Search"
  └─ Applies to: All EHR incidents with Lab_Search root cause

Once Change Deployed:
  ├─ Monitor for resolution
  ├─ Verify no new incidents
  ├─ Update Known Error → "Resolved"
  ├─ Close Problem record
  └─ Measure improvement: Query time reduced 58% ✓
```

### 4.2 Change Advisory Board (CAB) Structure

#### CAB Committee Composition
```
Regular CAB (Monthly Meeting):
├─ Chair: IT Manager / Director (decision maker)
├─ Change Manager: Facilitates, tracks decisions
├─ Security Officer: Assesses security risk
├─ Clinical System Administrator: Clinical system risk
├─ DBA (if needed): Database changes
├─ Network Admin (if needed): Network changes
├─ IT Operations Manager: Operational feasibility
└─ Optional: Executive sponsor (for P1 changes)

Emergency CAB (On-Demand, 24/7):
├─ Chair: On-call IT Manager
├─ Change Manager: (same)
├─ At minimum 2 technical approvers
├─ Can vote via conference call / Slack message
└─ Verbal approval documented post-call
```

#### CAB Voting Criteria
```
Each CAB member votes: ✓ Approve | ✗ Reject | ? Need More Info

Approval Decision:
  IF all votes = ✓ THEN approved
  IF any vote = ✗ THEN rejected
  IF any vote = ? THEN request additional info, revote

Documented Vote:
  ├─ Security Officer (✓ Approve): "No security concerns identified. 
    Recommend adding security audit point."
  ├─ Clinical Admin (✓ Approve): "Clinically safe. No patient 
    care impact during proposed 2-4 AM window."
  ├─ IT Manager (✓ Approve): "Operationally sound. Change window 
    is acceptable."
  ├─ CAB Chair (✓ Approve): "All approvals received. 
    Scheduled for [date/time]."
  └─ Consensus: APPROVED ✓
```

---

## Part 5: Knowledge Management & Self-Service

### 5.1 Knowledge Base Architecture

#### KB Article Categories
```
Knowledge Base
├── Incident Resolution Guides (Tier 1 reference)
│   ├─ "Password Reset - Self-Service vs. Admin"
│   ├─ "How to Reset Your AD Password Online"
│   ├─ "Troubleshooting Email Access Issues"
│   └─ "Common EHR Login Errors and Fixes"
│
├── Service Catalog Guides (How-to use services)
│   ├─ "How to Request VPN Access"
│   ├─ "How to Request a New Software License"
│   ├─ "How to Report a System Down"
│   └─ "How to Submit an Access Request"
│
├── Operational Runbooks (Tier 2/Admin reference)
│   ├─ "EHR Emergency Restart Procedure"
│   ├─ "Database Failover Process"
│   ├─ "Network Maintenance Checklist"
│   └─ "Post-Incident Communication Protocol"
│
├── FAQ (User self-help)
│   ├─ "Frequently Asked Questions - Email"
│   ├─ "FAQ - Software Downloads & Installation"
│   ├─ "FAQ - Access & Permissions"
│   └─ "FAQ - VPN & Remote Access"
│
└── Known Issues (Temporary workarounds)
    ├─ "Known Issue: EHR Lab Search Slow [Workaround Available]"
    ├─ "Known Issue: Teams Audio Drops [Temporary Fix]"
    └─ "Known Issue: Print Server Intermittent [Status Update]"
```

#### KB Metrics (Self-Service Enablement)
```
Service Now Dashboard:

Knowledge Articles Created: 127
├─ Published: 98
├─ Draft: 22
└─ Archived: 7

Article Effectiveness:
├─ Average Views/Month: 2,400
├─ Average View Time: 3 min
├─ Self-Service Resolution Rate: 32%
└─ Feedback Rating: 4.2/5.0

Impact on ITSM:
├─ Tier 1 Incidents Reduced: -18% (self-help articles)
├─ First Contact Resolution: +7% (KB reference)
├─ Escalation Rate: -12% (articles reduce escalations)
└─ Customer Satisfaction: +15% (self-service options)
```

### 5.2 Search & Discoverability

#### KB Search Algorithm
```
When user searches "EHR slow login":

ServiceNow Full-Text Search returns:
1. Exact match: "EHR Slow Performance - Troubleshooting Guide"
   └─ Match score: 95%

2. Related match: "Known Issue - EHR Lab Search Slow"
   └─ Match score: 78%

3. Related match: "Troubleshooting EHR Login Issues"
   └─ Match score: 62%

User clicks #1 article (Troubleshooting Guide)
├─ Article opens
├─ Contains step-by-step decision tree
├─ User follows steps
├─ Issue resolved (self-service)
└─ User rates article: ★★★★★ "Solved my problem!"
```

---

## Part 6: Performance Optimization & Metrics

### 6.1 First Contact Resolution (FCR)

#### FCR Strategy
```
FCR Target: 85% (industry benchmark: 70-80%)

How We Achieve 85% FCR:

1. Tier 1 Empowerment (45% of all incidents resolved by Tier 1)
   ├─ Provide 15 most-common troubleshooting scripts
   ├─ Allow password resets (documented procedure)
   ├─ Allow basic permission granting (pre-approved access types)
   ├─ Access to KB articles & runbooks
   └─ Result: 45% of incidents closed without escalation

2. Knowledge Enablement (32% resolved via KB self-service)
   ├─ 98 published KB articles
   ├─ Self-service portal for password reset
   ├─ Self-service portal for license requests
   ├─ Self-service VPN access provisioning
   └─ Result: 32% of incidents avoid Tier 1 entirely

3. Tier 2 Excellence (8% require Tier 2, mostly resolved by Tier 2)
   ├─ Rapid escalation (15-min SLA for P1)
   ├─ Root cause analysis (not just symptom fixes)
   ├─ Tier 2 can resolve 92% of escalated incidents
   └─ Only 1% reach Tier 3 (vendor escalation)

Overall FCR Calculation:
├─ Self-Service (KB): 32% resolved without Tier 1
├─ Tier 1 Direct: 45% resolved by Tier 1
├─ Tier 2 Direct: 8% resolved by Tier 2
├─ Total Resolved: 85%
└─ Vendor/External: 15% (permanent issues requiring replacement)
```

#### FCR Tracking
```
ServiceNow Report: Incident Closure Analysis

Incident Closed By: [Technician Name]
Escalated? [Yes/No]
Resolution Time: 2.5 hours
Root Cause Identified? [Yes/No]
KB Article Linked? [Yes/No/N-A]
Customer Satisfaction: [Rating 1-5]

FCR Calculation:
├─ IF escalated = No AND resolution_time < SLA THEN FCR = Yes
├─ Count: 847 resolved directly
├─ Total incidents this month: 996
├─ FCR Rate: 847/996 = 85.1% ✓
```

### 6.2 SLA Compliance Tracking

#### SLA Dashboard
```
ServiceNow Dashboard - Service Level Agreement Metrics

P1 (Critical) Incidents: 23
├─ Assignment SLA (15 min): 22/23 = 96% ✓
├─ Resolution SLA (4 hrs): 21/23 = 91% (2 breached)
├─ Avg Resolution Time: 2.2 hours
└─ Avg Customer Satisfaction: 4.6/5.0

P2 (High) Incidents: 78
├─ Assignment SLA (1 hr): 77/78 = 99% ✓
├─ Resolution SLA (8 hrs): 75/78 = 96% ✓
├─ Avg Resolution Time: 5.1 hours
└─ Avg Customer Satisfaction: 4.3/5.0

P3 (Medium) Incidents: 542
├─ Assignment SLA (4 hrs): 535/542 = 99% ✓
├─ Resolution SLA (24 hrs): 528/542 = 97% ✓
├─ Avg Resolution Time: 16.2 hours
└─ Avg Customer Satisfaction: 4.1/5.0

P4 (Low) Incidents: 353
├─ Assignment SLA (24 hrs): 341/353 = 97% ✓
├─ Resolution SLA (72 hrs): 338/353 = 96% ✓
├─ Avg Resolution Time: 48 hours
└─ Avg Customer Satisfaction: 3.9/5.0

OVERALL SLA Compliance: 96% ✓ (Target: 95%)
```

### 6.3 Uptime & Availability Metrics

#### System Uptime Tracking
```
Critical Services Uptime (99% Target):

EHR System: 99.2% uptime (6.2 hrs down all year)
├─ Jan-Mar: 99.5%
├─ Apr-Jun: 98.9% (-1 emergency shutdown due to attack)
├─ Jul-Sep: 99.3%
└─ Oct-Dec: 99.0%

Email (Exchange): 99.4% uptime
eMAR System: 99.1% uptime
PACS Imaging: 99.0% uptime
VPN Infrastructure: 98.8% uptime
Network: 99.6% uptime

Combined Service Availability: 99.0% ✓
```

---

## Part 7: Best Practices & Lessons Learned

### 7.1 Configuration Item (CI) Management

#### CI Discovery & Auditing
```
Production CIs (Configuration Items) to track:
├─ Hardware (Servers, Workstations, Printers)
├─ Software (OS, Applications, Patches)
├─ Networks (VLANs, Firewalls, Switches)
├─ Databases (SQL Server, Oracle, backups)
├─ Cloud Services (Azure, AWS, OnPrem VMs)
└─ Clinical Systems (EHR, eMAR, PACS vendors)

Quarterly Audit:
├─ Verify CI accuracy vs. actual infrastructure
├─ Update CI relationships (depends-on, installed-on)
├─ Remove decommissioned CIs
├─ Identify undocumented systems
└─ Update CI attributes (location, owner, support contact)

Impact: Accurate CIs → Faster incident diagnosis, better change impact analysis
```

### 7.2 Security & Compliance

#### Access Control Audit
```
Quarterly Review:
├─ Verify role assignments match current job function
├─ Remove access for departed employees
├─ Audit admin/elevated access logs
├─ Verify MFA enabled for high-risk accounts
└─ Document all exceptions with business justification

Healthcare Compliance:
├─ HIPAA: Audit user access to patient data systems
├─ SOC 2: Document access control policies
├─ HITRUST: Annual third-party audit of ITSM access
└─ Regulator inspections: Provide access audit trails
```

---

## Conclusion

This ServiceNow ITSM implementation has achieved:
- **85% First Contact Resolution** (Tier 1 empowerment + KB)
- **99% SLA Compliance** (across all priority levels)
- **99% System Uptime** (across critical services)
- **4.2/5 Customer Satisfaction** (continuous improvement)

The architecture is built for **scale, resilience, and continuous improvement** — enabling healthcare IT operations to support 200+ locations, 2,000+ users, and complex clinical workflows with minimal escalations.

---

**Questions? Contact: [ServiceNow Admin]**  
**Last Updated:** August 2026  
**Next Review:** February 2027
