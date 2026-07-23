# Enterprise Multi-Agent Procurement & Exception-Handling Pipeline

A production-ready, fault-tolerant procurement and supplier quote-processing pipeline built in **n8n**, featuring hybrid deterministic/AI evaluation, confidence-based routing, interactive human-in-the-loop approvals, and automated database/ERP error recovery. Designed specifically for construction and AEC (Architecture, Engineering, and Construction) operations to handle messy supplier bids, track project budgets, and prevent cost overruns.

---

## Architecture & Workflow Flow

1. **Intake & Extraction**: Form trigger captures supplier PDF quotations (`supplier_quote`), extracts text, and parses unstructured quote data into structured JSON via LLM.
2. **Parallel Database Lookups**: Concurrently queries PostgreSQL for:
   * **Supplier Status** (Preferred status, credit ratings, payment terms)
   * **Purchase History** (Historical pricing and variance analysis)
   * **Procurement Policies** (Active compliance rules and thresholds)
   * **Project Budgets** (Real-time remaining budget checks)
3. **Hybrid Evaluation Engine**: 
   * **Rules Engine**: Deterministically calculates risk scores, hard violations, and threshold flags.
   * **Analyst AI**: Formats structured reasoning and applies guardrails without altering underlying scores.
4. **Confidence-Based Routing**:
   * **Confidence > 90**: Auto-approves and triggers mock ERP purchase order generation.
   * **Confidence 80–90**: Pauses execution, generates interactive Slack action links, and awaits human approval.
   * **Confidence < 80 / Failures**: Diverts directly to the `manual_review_queue`, logs events, and alerts operations via Slack.

---

## Robust Error Handling & Fault Tolerance

* **Database Layer**: Individual Postgres nodes use native retries (`retryOnFail`) and error catching (`onError: "continueRegularOutput"`). If any database lookup fails, a dedicated branch logs the critical error, populates the manual review queue, broadcasts an alert to Slack, and safely terminates.
* **ERP Abstraction**: Mock ERP integration includes built-in retries and failure fallback pathways to ensure no transaction drops silently.
* **AI & Parsing Safeguards**: Includes fallback mechanisms for malformed JSON outputs from LLMs and structural schema validation.

---

## Database Schema (PostgreSQL / Supabase)

The pipeline interacts with a fully normalized relational schema, featuring:
* `manual_review_queue`: Stores failed validations, policy breaches, and raw JSON payloads for operations teams.
* `procurement_decisions`: Comprehensive audit and BI reporting table capturing financial metrics, risk scores, confidence levels, decision outcomes, and budget deltas.
* `audit_logs`: System-wide event tracking across components (`IntakeAgent`, `DatabaseEngine`, `RoutingEngine`, `ApprovalEngine`, `MockERP`).