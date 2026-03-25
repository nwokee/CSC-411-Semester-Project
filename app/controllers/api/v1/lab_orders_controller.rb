module Api
  module V1
    class LabOrdersController < BaseController
      def index
        orders = LabOrder.includes(:doctor, :laboratory, :lab_tests, :lab_result)
                         .order(created_at: :desc)
        render json: orders.as_json(
          include: {
            doctor:     { only: [ :id, :name, :npi ] },
            laboratory: { only: [ :id, :name, :adapter_type ] },
            lab_tests:  { only: [ :id, :name, :loinc_code ] },
            lab_result: { only: [ :id, :status, :received_at ] }
          }
        )
      end

      def show
        order = LabOrder.includes(:doctor, :laboratory, :lab_tests, :lab_result).find(params[:id])
        render json: order.as_json(
          include: {
            doctor:     { only: [ :id, :name, :npi, :specialty ] },
            laboratory: { only: [ :id, :name, :adapter_type, :order_format ] },
            lab_tests:  { only: [ :id, :name, :loinc_code, :cpt_code ] },
            lab_result: {}
          }
        )
      rescue ActiveRecord::RecordNotFound
        render_error("Lab order not found", status: :not_found)
      end

      def create
        order = LabOrder.new(lab_order_params)

        # Assign tests if test_ids provided
        if params[:lab_order][:test_ids].present?
          tests = LabTest.where(id: params[:lab_order][:test_ids], laboratory_id: order.laboratory_id)
          order.lab_tests = tests
        end

        if order.save
          render json: order.as_json(include: { lab_tests: { only: [ :id, :name ] } }), status: :created
        else
          render_errors(order.errors.full_messages)
        end
      end

      def transmit
        order = LabOrder.find(params[:id])
        result = Labs::OrderTransmissionService.new(order).call

        if result[:success]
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
    end
  end
end
