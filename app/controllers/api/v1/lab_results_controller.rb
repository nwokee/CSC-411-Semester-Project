module Api
  module V1
    class LabResultsController < BaseController
      # US4: inbound webhook does not require doctor JWT (external labs call it)
      skip_before_action :authenticate_request!, only: [ :inbound ]

      def index
        results = LabResult.includes(lab_order: [ :doctor, :laboratory, :lab_tests ])
                           .order(received_at: :desc)
        render json: results.as_json(
          include: {
            lab_order: {
              only: [ :id, :patient_name, :patient_dob, :patient_id, :status ],
              include: {
                doctor:     { only: [ :id, :name, :npi ] },
                laboratory: { only: [ :id, :name ] },
                lab_tests:  { only: [ :id, :name, :loinc_code ] }
              }
            }
          }
        )
      end

      def show
        result = LabResult.includes(lab_order: [ :doctor, :laboratory, :lab_tests ]).find(params[:id])
        render json: result.as_json(
          include: {
            lab_order: {
              include: {
                doctor:     { only: [ :id, :name, :npi, :specialty ] },
                laboratory: { only: [ :id, :name, :adapter_type, :order_format ] },
                lab_tests:  { only: [ :id, :name, :loinc_code, :cpt_code ] }
              }
            }
          }
        )
      rescue ActiveRecord::RecordNotFound
        render_error("Result not found", status: :not_found)
      end

      # US4 & US5: Inbound webhook from external labs
      def inbound
        service = Labs::InboundResultService.new(
          raw_payload: request.raw_post,
          raw_format:  detect_format(request),
          parsed_data: inbound_params.to_h.with_indifferent_access
        )
        outcome = service.call

        if outcome[:success]
          render json: { message: "Result received", lab_result_id: outcome[:lab_result_id] }, status: :created
        else
          render json: { message: outcome[:message] }, status: :accepted
        end
      end

      # US9: Doctor acknowledges critical/abnormal result
      def acknowledge
        result = LabResult.find(params[:id])
        if result.acknowledged?
          render json: { message: "Already acknowledged" }
        else
          result.update!(acknowledged_at: Time.current, acknowledged_by_id: current_doctor.id)
          log_audit(action: "result_acknowledged", resource: result,
                    metadata: { abnormal: result.abnormal_flag })
          render json: { message: "Result acknowledged", result: result.as_json }
        end
      rescue ActiveRecord::RecordNotFound
        render_error("Result not found", status: :not_found)
      end

      # US14: PDF export
      def export
        result = LabResult.includes(lab_order: [ :doctor, :laboratory, :lab_tests ]).find(params[:id])
        log_audit(action: "result_exported", resource: result)
        pdf = Labs::PdfExportService.new(result).generate
        send_data pdf,
                  filename:    "lab_result_#{result.id}.pdf",
                  type:        "application/pdf",
                  disposition: "attachment"
      rescue ActiveRecord::RecordNotFound
        render_error("Result not found", status: :not_found)
      end

      private

      def inbound_params
        params.permit(
          :order_id, :accession_number, :status,
          observations: [ :loinc_code, :test_name, :value, :unit,
                          :reference_range_low, :reference_range_high, :result_timestamp ]
        )
      end

      def detect_format(request)
        request.content_type&.include?("hl7") ? "hl7" : "json"
      end
    end
  end
end
