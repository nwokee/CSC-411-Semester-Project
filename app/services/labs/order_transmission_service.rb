module Labs
  class OrderTransmissionService
    def initialize(lab_order)
      @lab_order = lab_order
    end

    def call
      return failure("Order is not in draft status") unless @lab_order.draft?
      return failure("Order has no tests") if @lab_order.lab_tests.empty?

      adapter = Labs::AdapterFactory.for(@lab_order.laboratory)
      result  = adapter.transmit_order(@lab_order)

      if result[:success]
        @lab_order.update!(
          status:            "submitted",
          external_order_id: result[:external_order_id],
          submitted_at:      Time.current
        )
        success(result[:message])
      else
        @lab_order.update!(status: "error")
        failure(result[:message])
      end
    end

    private

    def success(message) = { success: true, message: message }
    def failure(message) = { success: false, message: message }
  end
end
