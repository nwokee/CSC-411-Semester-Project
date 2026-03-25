module Api
  module V1
    class LabTestsController < BaseController
      def index
        tests = if params[:laboratory_id]
          LabTest.where(laboratory_id: params[:laboratory_id])
        else
          LabTest.includes(:laboratory).all
        end
        render json: tests.as_json(include: { laboratory: { only: [ :id, :name ] } })
      end

      def show
        test = LabTest.find(params[:id])
        render json: test.as_json(include: { laboratory: { only: [ :id, :name ] } })
      rescue ActiveRecord::RecordNotFound
        render_error("Lab test not found", status: :not_found)
      end
    end
  end
end
