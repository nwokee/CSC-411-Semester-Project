# CSC-411-Semester-Project

Ruby on Rails 8.1 API + HTML5/JS frontend for medical lab order integration. Allows doctors to select laboratories, send lab test orders, and receive lab results.


## Contributors
All the code was generated via prompts with Anthropic's Claude Code and Anysphere's Cursor AI. 

Prompt Engineering: Ebube Nwoke and Towah Neese

## Architecture

```
app/
  models/           # Doctor, Laboratory, LabTest, LabOrder, LabOrderTest, LabResult
  controllers/
    api/v1/         # REST API controllers
  services/
    labs/           # Adapter pattern for lab communication
      base_adapter.rb
      rest_adapter.rb       # HTTP-based labs (HTTParty)
      file_adapter.rb       # File-based labs (HL7/JSON files)
      hl7_serializer.rb     # HL7 v2.5 ORM^O01 builder
      adapter_factory.rb    # Instantiates correct adapter
      order_transmission_service.rb
      result_polling_service.rb
public/
  frontend/         # HTML5 + vanilla JS UI
    index.html      # Dashboard
    order.html      # Create lab orders
    results.html    # View lab results
```

**Lab Order Status:** `draft` → `submitted` → `acknowledged` → `in_progress` → `resulted` | `error`

## Setup

```bash
# Prerequisites: PostgreSQL running, Homebrew Ruby 4.0
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"

bundle install
rails db:create db:migrate db:seed
rails server
```

Open `public/frontend/index.html` in your browser (Rails must be running on port 3000).

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | /api/v1/laboratories | List active labs with their tests |
| GET | /api/v1/lab_tests?laboratory_id=1 | Tests for a lab |
| POST | /api/v1/lab_orders | Create a lab order |
| POST | /api/v1/lab_orders/:id/transmit | Transmit order to lab |
| GET | /api/v1/lab_results | List received results |
| GET | /api/v1/lab_results/:id | Result detail |

## Adding a New Laboratory Adapter

1. Create `app/services/labs/your_lab_adapter.rb` extending `Labs::BaseAdapter`
2. Implement `#transmit_order(lab_order)` and `#fetch_result(lab_order)`
3. Register in `Labs::AdapterFactory::ADAPTERS`
4. Add a `Laboratory` record with `adapter_type: "your_lab"`
