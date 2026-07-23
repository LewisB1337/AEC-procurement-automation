-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.suppliers (
  id integer NOT NULL DEFAULT nextval('suppliers_id_seq'::regclass),
  company_name character varying NOT NULL UNIQUE,
  preferred_supplier boolean DEFAULT false,
  credit_rating character varying,
  payment_terms_days integer,
  average_lead_time_days integer,
  CONSTRAINT suppliers_pkey PRIMARY KEY (id)
);
CREATE TABLE public.quotes (
  id integer NOT NULL DEFAULT nextval('quotes_id_seq'::regclass),
  quote_number character varying NOT NULL UNIQUE,
  supplier_name character varying,
  total_cost numeric,
  project_name character varying,
  status character varying,
  quote_date date,
  raw_payload text,
  created_at timestamp without time zone DEFAULT now(),
  CONSTRAINT quotes_pkey PRIMARY KEY (id)
);
CREATE TABLE public.purchase_history (
  id integer NOT NULL DEFAULT nextval('purchase_history_id_seq'::regclass),
  supplier_name character varying NOT NULL,
  total_cost_gbp numeric,
  unit_price_gbp numeric,
  purchase_date timestamp without time zone DEFAULT now(),
  CONSTRAINT purchase_history_pkey PRIMARY KEY (id)
);
CREATE TABLE public.budgets (
  id integer NOT NULL DEFAULT nextval('budgets_id_seq'::regclass),
  project_name character varying NOT NULL UNIQUE,
  remaining_budget numeric NOT NULL,
  CONSTRAINT budgets_pkey PRIMARY KEY (id)
);
CREATE TABLE public.procurement_policies (
  id integer NOT NULL DEFAULT nextval('procurement_policies_id_seq'::regclass),
  policy_name character varying NOT NULL,
  rule_description text,
  severity character varying,
  active boolean DEFAULT true,
  CONSTRAINT procurement_policies_pkey PRIMARY KEY (id)
);
CREATE TABLE public.purchase_orders (
  id integer NOT NULL DEFAULT nextval('purchase_orders_id_seq'::regclass),
  po_number character varying NOT NULL UNIQUE,
  quote_number character varying,
  supplier character varying,
  project character varying,
  amount numeric,
  status character varying,
  approved_by character varying,
  timestamp timestamp without time zone DEFAULT now(),
  CONSTRAINT purchase_orders_pkey PRIMARY KEY (id)
);
CREATE TABLE public.audit_logs (
  id integer NOT NULL DEFAULT nextval('audit_logs_id_seq'::regclass),
  timestamp timestamp without time zone DEFAULT now(),
  event_type character varying,
  system_component character varying,
  details text,
  execution_id character varying,
  workflow_id text,
  supplier_name character varying,
  quote_number character varying,
  amount numeric,
  decision text,
  approver text,
  risk_score numeric,
  confidence numeric,
  duration_ms integer,
  approval_id text,
  policy_violations jsonb,
  rule_flags jsonb,
  route_taken text,
  error_message text,
  CONSTRAINT audit_logs_pkey PRIMARY KEY (id)
);
CREATE TABLE public.manual_review_queue (
  id integer NOT NULL DEFAULT nextval('manual_review_queue_id_seq'::regclass),
  status character varying DEFAULT 'PENDING'::character varying,
  reason text,
  supplier_name character varying,
  quote_number character varying,
  amount numeric,
  confidence integer,
  created_at timestamp without time zone DEFAULT now(),
  priority text DEFAULT 'NORMAL'::text,
  assigned_team text DEFAULT 'Procurement Team'::text,
  risk_score numeric DEFAULT 0,
  workflow_id text,
  source_workflow text,
  policy_violations jsonb,
  rule_flags jsonb,
  error_message text,
  updated_at timestamp with time zone DEFAULT now(),
  raw_data_json jsonb,
  CONSTRAINT manual_review_queue_pkey PRIMARY KEY (id)
);
CREATE TABLE public.procurement_decisions (
  id integer NOT NULL DEFAULT nextval('procurement_decisions_id_seq'::regclass),
  execution_id character varying,
  quote_number character varying,
  supplier_name character varying,
  project_name character varying,
  total_cost numeric,
  risk_score integer,
  confidence_score integer,
  workflow_status character varying,
  approval_timestamp timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  remaining_project_budget numeric,
  workflow_id text,
  source_workflow text,
  decision text,
  approved_by text,
  approval_id text,
  routing_decision text,
  manual_review_reason text,
  policy_violations jsonb,
  rule_flags jsonb,
  budget_before numeric,
  budget_after numeric,
  processing_time_ms integer,
  erp_status text,
  erp_reference text,
  error_message text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT procurement_decisions_pkey PRIMARY KEY (id)
);