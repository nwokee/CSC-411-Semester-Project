module Api
  module V1
    class LabOrdersController < BaseController
      # US13: Filter by doctor_id, status, date range
      def index
        orders = LabOrder.includes(:doctor, :laboratory, :lab_tests, :lab_result)

        orders = orders.where(doctor_id: params[:doctor_id])     if params[:doctor_id].present?
        orders = orders.where(status: params[:status])           if params[:status].present?
        orders = orders.where("created_at >= ?", params[:from_date]) if params[:from_date].present?
        orders = orders.where("created_at <= ?", Date.parse(params[:to_date]).end_of_day) if params[:to_date].present?

        orders = orders.order(created_at: :desc)

        render json: orders.map { |o|
          o.as_json(
            include: {
              doctor:     { only: [ :id, :name, :npi ] },
              laboratory: { only: [ :id, :name, :adapter_type ] },
              lab_tests:  { only: [ :id, :name, :loinc_code ] },
              lab_result: { only: [ :id, :status, :received_at, :abnormal_flag ] }
            }
          ).merge("delayed" => o.delayed?)
        }
      end

      # US8: Full order detail with status history
      def show
        order = LabOrder.includes(:doctor, :laboratory, :lab_tests, :lab_result, :order_status_histories).find(params[:id])
        render json: order.as_json(
          include: {
            doctor:                  { only: [ :id, :name, :npi, :specialty ] },
            laboratory:              { only: [ :id, :name, :adapter_type, :order_format ] },
            lab_tests:               { only: [ :id, :name, :loinc_code, :cpt_code ] },
            lab_result:              {},
            order_status_histories:  { only: [ :from_status, :to_status, :created_at ] }
          }
        ).merge("delayed" => order.delayed?)
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      # US8: Timestamped status history endpoint
      def status
        order = LabOrder.includes(:order_status_histories).find(params[:id])
        render json: {
          id:      order.id,
          status:  order.status,
          delayed: order.delayed?,
          history: order.order_status_histories.order(:created_at).as_json(
            only: [ :from_status, :to_status, :created_at ]
          )
        }
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      # US2: Create order with LOINC validation
      def create
        order = LabOrder.new(lab_order_params)

        if params[:lab_order][:test_ids].present?
          tests = LabTest.where(id: params[:lab_order][:test_ids], laboratory_id: order.laboratory_id)
          missing_loinc = tests.select { |t| t.loinc_code.blank? }
          if missing_loinc.any?
            return render_errors(missing_loinc.map { |t| "#{t.name} is missing a valid LOINC code" })
          end
          order.lab_tests = tests
        end

        if order.save
          log_audit(action: "order_created", resource: order)
          render json: order.as_json(include: { lab_tests: { only: [ :id, :name, :loinc_code ] } }), status: :created
        else
          render_errors(order.errors.full_messages)
        end
      end

      # US10: Modify order (draft or submitted only)
      def update
        order = LabOrder.find(params[:id])

        unless order.modifiable?
          return render_error("Order can only be modified when in draft or submitted status")
        end

        if params[:lab_order][:test_ids].present?
          tests = LabTest.where(id: params[:lab_order][:test_ids], laboratory_id: order.laboratory_id)
          missing_loinc = tests.select { |t| t.loinc_code.blank? }
          if missing_loinc.any?
            return render_errors(missing_loinc.map { |t| "#{t.name} is missing a valid LOINC code" })
          end
          order.lab_tests = tests
        end

        if order.update(lab_order_update_params)
          log_audit(action: "order_updated", resource: order)
          render json: order.as_json
        else
          render_errors(order.errors.full_messages)
        end
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      # US3: Transmit to external lab
      def transmit
        order  = LabOrder.find(params[:id])
        result = Labs::OrderTransmissionService.new(order, current_doctor).call

        if result[:success]
          log_audit(action: "order_transmitted", resource: order)
          render json: { message: result[:message], order: order.reload.as_json }
        else
          render_error(result[:message])
        end
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      # US10: Cancel order
      def cancel
        order = LabOrder.find(params[:id])

        unless order.modifiable?
          return render_error("Order can only be cancelled when in draft or submitted status")
        end

        # Best-effort cancellation notification if already submitted to a REST lab
        if order.submitted? && order.laboratory.adapter_type == "rest"
          begin
            adapter = Labs::AdapterFactory.for(order.laboratory)
            adapter.cancel_order(order) if adapter.respond_to?(:cancel_order)
          rescue => e
            Rails.logger.warn("Cancellation notification to lab failed: #{e.message}")
          end
        end

        order.update!(status: "error", last_error: "Cancelled by doctor #{current_doctor.name}")
        log_audit(action: "order_cancelled", resource: order)
        render json: { message: "Order ##{order.id} cancelled", order: order.as_json }
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      # US11: Manual retry for failed orders
      def retry_transmission
        order = LabOrder.find(params[:id])

        unless order.status == "error"
          return render_error("Only failed orders can be retried")
        end

        order.update!(status: "draft", transmission_attempts: 0, last_error: nil)
        result = Labs::OrderTransmissionService.new(order, current_doctor).call

        if result[:success]
          log_audit(action: "order_retried", resource: order)
          render json: { message: result[:message], order: order.reload.as_json }
        else
          render_error(result[:message])
        end
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      private

      def lab_order_params
        params.require(:lab_order).permit(
          :doctor_id, :laboratory_id, :patient_name, :patient_dob,
          :patient_id, :patient_insurance_id, :clinical_notes, :priority
        )
      end

      def lab_order_update_params
        params.require(:lab_order).permit(
          :patient_name, :patient_dob, :patient_id,
          :patient_insurance_id, :clinical_notes, :priority
        )
      end
    end
  end
end
