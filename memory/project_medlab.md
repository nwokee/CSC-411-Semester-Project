---
name: project_medlab
description: CSC 411 medical lab integration project — stack, architecture, adapter pattern, file structure
type: project
---

Rails 8.1 API + PostgreSQL backend for a medical lab order/result integration system.

**Stack:**
- Ruby 4.0.2 (Homebrew: `/opt/homebrew/opt/ruby/bin/ruby`)
- Rails 8.1.3
- PostgreSQL 14
- To run Rails commands, prefix with `PATH="/opt/homebrew/opt/ruby/bin:$PATH"`

**Architecture:**
- MVC with `api/v1` namespace for all controllers
- Adapter pattern for lab communication (`app/services/labs/`)
- Static HTML/JS frontend in `public/frontend/`

**Models:** Doctor, Laboratory, LabTest, LabOrder, LabOrderTest (join), LabResult

**Adapter Pattern:**
- `Labs::BaseAdapter` — interface definition
- `Labs::RestAdapter` — sends orders via HTTP (uses HTTParty)
- `Labs::FileAdapter` — writes HL7/JSON files to `storage/lab_outbox/`
- `Labs::AdapterFactory` — instantiates correct adapter based on `laboratory.adapter_type`
- `Labs::Hl7Serializer` — builds HL7 v2.5 ORM^O01 strings
- `Labs::OrderTransmissionService` — orchestrates order transmit flow
- `Labs::ResultPollingService` — fetches results from lab

**Lab Order Status flow:** draft → submitted → acknowledged → in_progress → resulted | error

**Frontend pages:** index.html (dashboard), order.html (new order), results.html (results)

**Why:** CSC 411 semester project requirement for US healthcare lab integration supporting different labs and communication formats (REST and file-based).

**How to apply:** When adding new lab types, implement a new class inheriting `Labs::BaseAdapter` and register in `AdapterFactory::ADAPTERS`. When changing order flow, follow the status machine in LabOrder model.
