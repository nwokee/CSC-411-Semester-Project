module Labs
  class ResultPollingService
    def initialize(lab_order)
      @lab_order = lab_order
    end

    def call
      return failure("Order not submitted") unless @lab_order.submitted? || @lab_order.status == "acknowledged" || @lab_order.status == "in_progress"

      adapter = Labs::AdapterFactory.for(@lab_order.laboratory)
      result  = adapter.fetch_result(@lab_order)

      if result[:success]
        lab_result = @lab_order.lab_result || @lab_order.build_lab_result
        lab_result.update!(
          result_data: result[:result_data],
          raw_payload: result[:raw_payload],
          raw_format:  result[:raw_format],
          status:      "final",
          received_at: Time.current
        )
        success(lab_result)
      else
        failure(result[:message])
      end
    end

    private

    def success(lab_result) = { success: true, lab_result: lab_result }
    def failure(message)    = { success: false, message: message }
  end
end
