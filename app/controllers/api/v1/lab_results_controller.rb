module Api
  module V1
    class LabResultsController < BaseController
      def index
        results = LabResult.includes(lab_order: [ :doctor, :laboratory ])
                           .order(received_at: :desc)
        render json: results.as_json(
          include: {
            lab_order: {
              only: [ :id, :patient_name, :status ],
              include: {
                doctor:     { only: [ :id, :name ] },
                laboratory: { only: [ :id, :name ] }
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
                doctor:     { only: [ :id, :name, :npi ] },
                laboratory: { only: [ :id, :name ] },
                lab_tests:  { only: [ :id, :name, :loinc_code ] }
              }
            }
          }
        )
      rescue ActiveRecord::RecordNotFound
        render_error("Lab result not found", status: :not_found)
      end
    end
  end
end
