module Labs
  class RestAdapter < BaseAdapter
    include HTTParty

    def transmit_order(lab_order)
      payload = build_order_payload(lab_order)
      body    = format_payload(payload)

      response = self.class.post(
        "#{laboratory.endpoint_url}/orders",
        body:    body,
        headers: request_headers
      )

      if response.success?
        parsed = safe_parse(response.body)
        {
          success:           true,
          external_order_id: parsed.dig("order_id") || parsed.dig("id"),
          message:           "Order transmitted successfully"
        }
      else
        {
          success: false,
          external_order_id: nil,
          message: "Lab returned HTTP #{response.code}: #{response.body}"
        }
      end
    rescue StandardError => e
      { success: false, external_order_id: nil, message: e.message }
    end

    def fetch_result(lab_order)
      return { success: false, message: "No external order ID" } unless lab_order.external_order_id

      response = self.class.get(
        "#{laboratory.endpoint_url}/orders/#{lab_order.external_order_id}/results",
        headers: request_headers
      )

      if response.success?
        parsed = safe_parse(response.body)
        {
          success:     true,
          result_data: parsed,
          raw_payload: response.body,
          raw_format:  laboratory.result_format
        }
      else
        { success: false, message: "HTTP #{response.code}: #{response.body}" }
      end
    rescue StandardError => e
      { success: false, message: e.message }
    end

    private

    def request_headers
      headers = { "Content-Type" => content_type, "Accept" => "application/json" }
      headers["Authorization"] = "Bearer #{laboratory.api_key_encrypted}" if laboratory.api_key_encrypted.present?
      headers
    end

    def content_type
      laboratory.order_format == "hl7" ? "application/hl7-v2" : "application/json"
    end

    def format_payload(payload)
      return payload.to_json if laboratory.order_format == "json"
      Labs::Hl7Serializer.serialize(payload)
    end

    def safe_parse(body)
      JSON.parse(body)
    rescue JSON::ParserError
      { "raw" => body }
    end
  end
end
