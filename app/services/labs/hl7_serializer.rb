module Labs
  class Hl7Serializer
    # Generates a minimal HL7 v2.5 ORM^O01 (Order Message) string
    def self.serialize(payload)
      patient   = payload[:patient]
      provider  = payload[:ordering_provider]
      tests     = payload[:tests]
      timestamp = Time.current.strftime("%Y%m%d%H%M%S")

      lines = []

      # MSH - Message Header
      lines << "MSH|^~\\&|LAB_SYS|HOSPITAL|LAB|#{payload[:order_id]}|#{timestamp}||ORM^O01|#{payload[:order_id]}|P|2.5"

      # PID - Patient Identification
      lines << "PID|1||#{patient[:id]}^^^MRN||#{patient[:name].gsub(' ', '^')}||#{patient[:dob]&.to_s&.gsub('-', '')}|"

      # PV1 - Patient Visit (minimal)
      lines << "PV1|1|O"

      # ORC - Common Order
      lines << "ORC|NW|#{payload[:order_id]}|||#{payload[:priority]&.upcase}|||#{timestamp}|||#{provider[:npi]}^#{provider[:name].gsub(' ', '^')}"

      # OBR - Observation Request (one per test)
      tests.each_with_index do |test, idx|
        lines << "OBR|#{idx + 1}|#{payload[:order_id]}||#{test[:loinc_code]}^#{test[:name]}|||#{timestamp}"
      end

      lines.join("\r")
    end
  end
end
