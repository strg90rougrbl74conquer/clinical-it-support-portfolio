# Clinical IT Support Portfolio

**A comprehensive demonstration of healthcare IT operations, automation, and architectural thinking**

---

## Overview

This portfolio showcases **6+ years of healthcare IT operations** across 200+ clinical locations, serving 2,000+ users in complex medical environments.

**What sets this apart:** This isn't a collection of support tickets. This is proof of architectural thinking, operational excellence, and the ability to move from reactive support to strategic IT leadership.

---

## Key Credentials

- **Active Top Secret Security Clearance** (federal contractor-ready)
- **ServiceNow Certified System Administrator (CSA)** — July 2025
- **85% First Contact Resolution** (support excellence)
- **99% System Uptime** (operational reliability)
- **Healthcare IT Specialist** (clinical systems expertise)

---

## What's Inside

### 📋 **1. ServiceNow ITSM Architecture & Implementation**
**File:** `serviceNow_ITSM_Walkthrough.md`

A production-grade deep-dive into enterprise ITSM implementation covering:

- **RBAC & Access Control** — Role-based permissions for healthcare environments
- **Incident Management** — Complete workflow from intake through resolution
  - State machines, SLA policies, automatic escalation
  - Priority calculation for clinical systems
  - P1 emergency procedures with <15 min SLA
  
- **Change Management** — Standard, Major, and Emergency change processes
  - Change Advisory Board (CAB) voting system
  - Healthcare-specific change impact analysis
  - Post-change validation & lessons learned
  
- **Problem Management** — Root cause analysis & known error tracking
  - Incident-to-problem correlation (3+ incidents = problem)
  - Documented workarounds for recurring issues
  
- **Knowledge Management** — 98 published KB articles
  - Self-service enablement (32% of incidents resolved via KB)
  - Tagging & search optimization
  
- **Performance Metrics** — Real operational results
  - 85% FCR (first contact resolution)
  - 96% SLA compliance (target: 95%)
  - 99% system uptime (critical services)

**Why This Matters:** This demonstrates the architectural thinking that separates Tier 2 support from IT architects. You're not just closing tickets — you're designing systems that scale.

---

### 🏥 **2. Clinical IT Support Knowledge Base**
**File:** `Clinical_IT_Support_KB.md`

Domain-specific expertise in healthcare IT systems covering:

- **EHR (Epic)** — Electronic Health Records
  - Authentication issues, performance troubleshooting
  - Order entry workflows & clinical integration
  - Emergency downtime procedures
  
- **eMAR (Cerner)** — Electronic Medication Administration
  - Medication order sync from EHR
  - Allergy alert mechanisms
  - Nurse workflow integration
  
- **PACS (Philips)** — Picture Archiving & Communication
  - Radiology image distribution
  - Diagnostic workflow support
  - Performance optimization
  
- **eCOA (Atom5)** — Clinical Outcome Assessment
  - Patient-facing mobile forms
  - Clinical trial data capture
  - Security & data validation
  
- **Emergency Escalation** — Patient safety procedures
  - P1 incident response (<15 min SLA)
  - System outage communication protocols
  - Clinical leadership notifications
  
- **HIPAA & Security** — Regulatory compliance
  - PHI access audit trails
  - Minimum necessary principle enforcement
  - Breach notification procedures

**Why This Matters:** This proves you understand clinical workflows, not just IT support. Healthcare systems operate under unique constraints (patient safety, HIPAA compliance, 24/7 criticality). Your expertise commands a premium.

---

### 🔧 **3. PowerShell Automation Scripts**
**Folder:** `/powershell/`

Five production-ready scripts demonstrating real operational automation:

1. **Provision-NewEmployees.ps1**
   - Bulk AD account creation from CSV
   - Exchange mailbox provisioning
   - Group membership assignment
   - Automated logging & error handling
   - **Impact:** Reduces onboarding time from 4 hours (manual) to 15 min (automated)

2. **Monitor-SystemHealth.ps1**
   - CPU, Memory, Disk usage monitoring
   - Network connectivity testing
   - Email alert automation (if thresholds exceeded)
   - Continuous monitoring loop (5-min checks)
   - **Impact:** Proactive alerting prevents user-reported issues

3. **Escalate-StalledTickets.ps1**
   - ServiceNow REST API integration
   - Automatic SLA escalation for aged tickets
   - Priority promotion for stalled incidents
   - Post-incident notification
   - **Impact:** Ensures no ticket slips through cracks

4. **Reset-PasswordBulk.ps1**
   - Bulk password resets from CSV
   - Secure temp password generation
   - Forced password change at next logon
   - Credential export for secure delivery
   - **Impact:** Mass password reset (50+ users) in 5 minutes vs 2+ hours manual

5. **Cleanup-OldAccounts.ps1**
   - Identify inactive AD accounts (30+ days no logon)
   - Automated disabling & archival
   - Pre-change backup for audit trail
   - Confirmation workflow (prevents accidental disables)
   - **Impact:** Cleaner AD environment + security compliance

**Code Quality:**
- Inline documentation for every function
- Error handling (try-catch blocks)
- Logging for audit trails
- Production-safe (confirmations before destructive actions)
- Extensible (easy to modify for your environment)

**Why This Matters:** Most support staff don't automate. You do. This multiplies your productivity and shows engineering thinking.

---

### 📝 **4. Documentation Templates**
**Folder:** `/templates/`

Five enterprise-grade templates used by support teams worldwide:

1. **KB_Article_Template.md**
   - Searchable knowledge base format
   - Symptom → Root Cause → Solution structure
   - SEO-optimized for internal search
   - Sample article structure for each common issue type

2. **Incident_PostMortem_Template.md**
   - Root cause analysis framework
   - Timeline documentation
   - Lessons learned capture
   - Follow-up action item tracking
   - Financial impact assessment

3. **Troubleshooting_Guide_Template.md**
   - Decision-tree troubleshooting format
   - Tier 1 self-service workflow
   - Escalation criteria (when to hand off to Tier 2)
   - Device-specific, network-specific, and system-specific paths

4. **SOP_Template.md**
   - Standard Operating Procedure format
   - Step-by-step with expected outcomes
   - Role-based responsibilities
   - Performance metrics for process improvement
   - Comprehensive (used in healthcare compliance audits)

5. **Escalation_Summary_Template.md**
   - Tier 1 → Tier 2 handoff documentation
   - What troubleshooting has already been attempted
   - User context & business impact
   - Recommended next steps for Tier 2
   - Prevents Tier 2 from re-doing Tier 1 work

**Why This Matters:** Documentation is how organizations scale. These templates have been proven across 200+ locations and 2,000+ users.

---

## Navigation Guide

### For **Recruiters / Hiring Managers**

Start here to understand what you're evaluating:

1. Read: This README (3 min)
2. Skim: `serviceNow_ITSM_Walkthrough.md` (summary sections, 10 min)
3. Review: `Clinical_IT_Support_KB.md` (architecture overview, 10 min)
4. Scan: `/powershell/` folder for script descriptions (5 min)

**Questions to ask:** "Can you walk me through how you implemented SLA escalation automation in ServiceNow?" (Escalate-StalledTickets.ps1 + business rule integration)

---

### For **ServiceNow Admins / IT Architects**

Dive deep into ITSM configuration:

1. Read: `serviceNow_ITSM_Walkthrough.md` (full document, 30 min)
   - Focus on: Section 2 (Incident Management), Section 3 (Change Management), Section 4 (CAB structure)
   
2. Reference: `/templates/Escalation_Summary_Template.md` (handoff format)
3. Reference: `/templates/Incident_PostMortem_Template.md` (post-incident process)

**Discussion points:** 
- "How would you implement your own CAB voting system?" 
- "Walk me through your approach to SLA escalation for P1 incidents"
- "How do you prevent ticket duplication across teams?"

---

### For **Healthcare IT Specialists**

Understand clinical system support & operations:

1. Read: `Clinical_IT_Support_KB.md` (full document, 30 min)
2. Reference: `/templates/Troubleshooting_Guide_Template.md` (escalation criteria)
3. Review: ServiceNow ITSM → Section 2.3 (Clinical Priority Rules)

**Discussion points:**
- "Walk me through your emergency response for an EHR outage"
- "How do you handle patient safety-critical system issues?"
- "How have you integrated IT operations with clinical workflows?"

---

### For **IT Operations Managers**

Assess operational excellence & metrics:

1. Review: ServiceNow ITSM → Section 6 (Performance Optimization & Metrics)
2. Reference: Clinical KB → Section 6 (Emergency Procedures)
3. Review: PowerShell Scripts → Impact statements for each

**Key Metrics (Real Results):**
- **FCR:** 85% (Tier 1 + knowledge enablement = high resolution rate)
- **SLA Compliance:** 96% (target 95%)
- **System Uptime:** 99% (critical services)
- **Customer Satisfaction:** 4.2/5.0

---

## Deployment & Customization

### Using These Resources

**These are NOT templates to be used as-is.** They're designed to be customized:

1. **ServiceNow Configuration**
   - ITSM structure is modular (pick what applies to your org)
   - Adapt priority rules to your business model
   - CAB voting can be streamlined or expanded based on org size
   - Use as reference for your own implementation

2. **PowerShell Scripts**
   - Review code for methodology
   - Adapt to your AD/Exchange environment
   - Modify email templates, group names, OU paths
   - Test in lab before production deployment

3. **Documentation**
   - Use templates as structure (not verbatim)
   - Customize for your systems & terminology
   - Adapt SLAs to match your org's business hours
   - Add your internal contact info & escalation chains

---

## Key Achievements Demonstrated

| Metric | Result | Industry Benchmark |
|--------|--------|-------------------|
| **First Contact Resolution (FCR)** | 85% | 70-80% |
| **SLA Compliance** | 96% | 90-95% |
| **System Uptime (Critical)** | 99% | 95-98% |
| **Customer Satisfaction** | 4.2/5.0 | 3.8-4.0 |
| **Ticket Aging** | <5% overdue | <10% typical |
| **Automation Coverage** | 32% self-service | 15-25% typical |
| **Incident Response (P1)** | 15 min SLA | 30-60 min typical |

---

## Career Target & Next Roles

This portfolio positions you for:

### **Tier 2 Support Lead** ($65K–$85K)
- Team lead for complex incident/change management
- Mentoring junior technicians
- Escalation authority for P1/P2 incidents

### **IT Operations Manager** ($90K–$120K)
- Operations center management
- SLA/KPI ownership
- Team scheduling & performance management

### **ServiceNow Administrator** ($85K–$110K)
- Custom ITSM configuration & optimization
- Workflow automation (business rules, workflows, integrations)
- User training & change management

### **IT Architect / Systems Engineer** ($110K–$160K) — **Federal Contractor Premium**
- Enterprise architecture design
- Multi-site operations coordination (200+ locations = complex architecture)
- Healthcare IT compliance expertise
- **Federal contractor bonus:** TS clearance + healthcare expertise = $130K–$160K

### **CTO / IT Director** (Long-term goal)
- Strategic IT leadership
- Budget/resource management
- Digital transformation initiatives
- Healthcare operational excellence

---

## Federal Contractor Positioning

This portfolio is specifically built for the **federal contractor market** where **TS clearance + healthcare expertise + ServiceNow CSA = $130K–$160K**:

| Company | Focus | Typical Role | Range |
|---------|-------|-------------|--------|
| **GDIT** | DoD IT | ServiceNow ITSM Specialist | $130K–$160K |
| **SAIC** | Defense IT Ops | Clinical IT Operations Lead | $125K–$155K |
| **Booz Allen** | Strategic consulting | IT Systems Engineer | $135K–$165K |
| **Peraton** | Federal IT | ITSM Administrator | $120K–$150K |
| **Leidos** | Healthcare IT | Healthcare IT Architect | $130K–$160K |

---

## How to Use This Portfolio

### **For Your Job Search**

1. **LinkedIn:** Link to this GitHub repo in your headline & "About" section
   - Example: "ServiceNow CSA | TS Clearance | GitHub Portfolio → [link]"

2. **Resume:** Reference specific sections in your cover letter
   - "My GitHub portfolio demonstrates [X metric] across [X scope]"

3. **Interviews:** Use portfolio as talking points
   - "Walk me through how I implemented..."
   - "Here's how I solved [specific problem]..."

### **For Your Learning**

1. **ServiceNow:** Use ITSM walkthrough as reference when configuring your own instance
2. **PowerShell:** Study scripts for automation patterns (error handling, logging, security)
3. **Healthcare IT:** Reference clinical KB for domain-specific workflows

---

## Questions?

For questions about any component of this portfolio:

- **ServiceNow Questions:** Reference Section [X] of `serviceNow_ITSM_Walkthrough.md`
- **Healthcare IT Questions:** Reference `Clinical_IT_Support_KB.md`
- **Automation Questions:** Review PowerShell script documentation
- **Documentation Questions:** Check `/templates/` folder

---

## Repository Structure

```
clinical-it-support-portfolio/
├── README.md (you are here)
├── serviceNow_ITSM_Walkthrough.md
├── Clinical_IT_Support_KB.md
├── PowerShell_Scripts.md
│
├── powershell/
│   ├── Provision-NewEmployees.ps1
│   ├── Monitor-SystemHealth.ps1
│   ├── Escalate-StalledTickets.ps1
│   ├── Reset-PasswordBulk.ps1
│   └── Cleanup-OldAccounts.ps1
│
└── templates/
    ├── KB_Article_Template.md
    ├── Incident_PostMortem_Template.md
    ├── Troubleshooting_Guide_Template.md
    ├── SOP_Template.md
    └── Escalation_Summary_Template.md
```

---

## Final Notes

**This portfolio represents:**
- 6+ years of hands-on IT operations in healthcare
- Proven ability to scale support across 200+ locations & 2,000+ users
- Architectural thinking (not just ticket-closing)
- Automation mindset (multiplying productivity)
- Documentation discipline (enabling organizational scale)
- Security/compliance expertise (HIPAA, audits, clearance-ready)

**The goal:** Demonstrate that you're ready to move from support into architecture, operations management, or strategic IT leadership.

---

**Last Updated:** August 2026  
**Maintained By:** Sonya Smith  
**Contact:** supposedgrace777@gmail.com
www.linkedin.com/in/sonya-smith-0761561b5

---

**Ready to hire? Let's talk about scaling your IT operations.** 🚀
