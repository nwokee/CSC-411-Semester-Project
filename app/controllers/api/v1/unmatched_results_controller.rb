module Api
  module V1
    class UnmatchedResultsController < BaseController
      before_action :require_admin!

      def index
        render json: UnmatchedResult.order(created_at: :desc).as_json
      end

      def show
        render json: UnmatchedResult.find(params[:id]).as_json
      rescue ActiveRecord::RecordNotFound
        render_error("Unmatched result not found", status: :not_found)
      end

      def update
        record = UnmatchedResult.find(params[:id])
        record.update!(reviewed: true)
        render json: record.as_json
      rescue ActiveRecord::RecordNotFound
        render_error("Unmatched result not found", status: :not_found)
      end
    end
  end
end
