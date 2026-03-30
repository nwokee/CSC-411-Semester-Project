module Labs
  # US3, US11: Transmit orders to external labs with retry logic and audit logging.
  class OrderTransmissionService
    MAX_ATTEMPTS = 3

    def initialize(lab_order, doctor = nil)
      @lab_order = lab_order
      @doctor    = doctor
    end

    def call
      return failure("Order is not in draft status") unless @lab_order.draft?
      return failure("Order has no tests") if @lab_order.lab_tests.empty?

      adapter    = Labs::AdapterFactory.for(@lab_order.laboratory)
      last_error = nil

      MAX_ATTEMPTS.times do |i|
        result = adapter.transmit_order(@lab_order)
        @lab_order.increment!(:transmission_attempts)

        if result[:success]
          @lab_order.update!(
            status:            "submitted",
            external_order_id: result[:external_order_id],
            submitted_at:      Time.current,
            last_error:        nil
          )
          AuditLog.create!(
            doctor:        @doctor,
            action:        "order_transmitted",
            resource_type: "LabOrder",
            resource_id:   @lab_order.id,
            metadata:      {
              attempt:    i + 1,
              lab_id:     @lab_order.laboratory_id,
              format:     @lab_order.laboratory.order_format,
              http_code:  result[:http_code]
            }
          )
          return success(result[:message])
        end

        last_error = result[:message]
        # Exponential backoff between retries (skip sleep on last attempt)
        sleep(2 ** (i + 1)) if i < MAX_ATTEMPTS - 1
      end

      @lab_order.update!(status: "error", last_error: last_error)
      AuditLog.create!(
        doctor:        @doctor,
        action:        "order_transmission_failed",
        resource_type: "LabOrder",
        resource_id:   @lab_order.id,
        metadata:      { attempts: MAX_ATTEMPTS, error: last_error }
      )
      failure("Transmission failed after #{MAX_ATTEMPTS} attempts: #{last_error}")
    end

    private

    def success(message) = { success: true, message: message }
    def failure(message) = { success: false, message: message }
  end
end
