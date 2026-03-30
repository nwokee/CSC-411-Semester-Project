module Labs
  # US4, US5, US9: Receives inbound results, matches to orders,
  # detects abnormal values, quarantines unmatched results.
  class InboundResultService
    def initialize(raw_payload:, raw_format:, parsed_data:)
      @raw_payload = raw_payload
      @raw_format  = raw_format
      @parsed_data = parsed_data
    end

    def call
      order = find_order
      unless order
        quarantine("No matching order for order_id=#{@parsed_data[:order_id]} accession=#{@parsed_data[:accession_number]}")
        return { success: false, message: "Result quarantined: no matching order found" }
      end

      # US5: Prevent duplicate storage by accession_number
      accession = @parsed_data[:accession_number].presence
      if accession && LabResult.exists?(accession_number: accession)
        return { success: false, message: "Duplicate result: accession #{accession} already stored" }
      end

      observations = Array(@parsed_data[:observations] || [])
      abnormal     = detect_abnormal(observations)

      result = LabResult.create!(
        lab_order:        order,
        result_data:      { observations: observations },
        status:           @parsed_data[:status].presence || "final",
        raw_format:       @raw_format,
        raw_payload:      @raw_payload,
        received_at:      Time.current,
        accession_number: accession,
        abnormal_flag:    abnormal
      )

      { success: true, lab_result_id: result.id }
    end

    private

    # US5: Match by internal order_id first, then by accession = external_order_id
    def find_order
      order = LabOrder.find_by(id: @parsed_data[:order_id]) if @parsed_data[:order_id].present?
      order ||= LabOrder.find_by(external_order_id: @parsed_data[:accession_number]) if @parsed_data[:accession_number].present?
      order
    end

    # US9: Flag abnormal if any observation value falls outside its reference range
    def detect_abnormal(observations)
      observations.any? do |obs|
        value = obs[:value].to_f
        low   = obs[:reference_range_low].presence&.to_f
        high  = obs[:reference_range_high].presence&.to_f
        next false unless low || high
        (low && value < low) || (high && value > high)
      end
    end

    def quarantine(reason)
      UnmatchedResult.create!(
        raw_payload: @raw_payload,
        raw_format:  @raw_format,
        reason:      reason,
        parsed_data: @parsed_data.to_h,
        received_at: Time.current
      )
    end
  end
end
