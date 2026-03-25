module Labs
  class FileAdapter < BaseAdapter
    OUTBOX_DIR = Rails.root.join("storage", "lab_outbox")
    INBOX_DIR  = Rails.root.join("storage", "lab_inbox")

    def transmit_order(lab_order)
      FileUtils.mkdir_p(outbox_dir)
      payload  = build_order_payload(lab_order)
      filename = "order_#{lab_order.id}_#{Time.current.to_i}.#{file_extension}"
      path     = outbox_dir.join(filename)

      File.write(path, format_payload(payload))
      Rails.logger.info "[FileAdapter] Wrote order to #{path}"

      { success: true, external_order_id: filename, message: "Order written to #{filename}" }
    rescue StandardError => e
      { success: false, external_order_id: nil, message: e.message }
    end

    def fetch_result(lab_order)
      FileUtils.mkdir_p(inbox_dir)
      pattern = inbox_dir.join("result_#{lab_order.external_order_id.split('_').second}*")
      files   = Dir.glob(pattern)

      return { success: false, message: "No result file found yet" } if files.empty?

      raw = File.read(files.last)
      parsed = laboratory.result_format == "hl7" ? parse_hl7(raw) : JSON.parse(raw)

      { success: true, result_data: parsed, raw_payload: raw, raw_format: laboratory.result_format }
    rescue StandardError => e
      { success: false, message: e.message }
    end

    private

    def outbox_dir = OUTBOX_DIR.join(laboratory.id.to_s)
    def inbox_dir  = INBOX_DIR.join(laboratory.id.to_s)

    def file_extension
      laboratory.order_format == "hl7" ? "hl7" : "json"
    end

    def format_payload(payload)
      laboratory.order_format == "hl7" ? Labs::Hl7Serializer.serialize(payload) : payload.to_json
    end

    def parse_hl7(raw)
      # Minimal HL7 v2.x parser: split segments, return as structured hash
      segments = raw.split("\r").map { |seg| seg.split("|") }
      { "segments" => segments }
    end
  end
end
