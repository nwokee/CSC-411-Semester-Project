module Api
  module V1
    class AuditLogsController < BaseController
      before_action :require_admin!

      def index
        logs = AuditLog.order(created_at: :desc).limit(200)
        logs = logs.where(doctor_id: params[:doctor_id]) if params[:doctor_id].present?
        logs = logs.where(resource_type: params[:resource_type]) if params[:resource_type].present?
        render json: logs.as_json
      end
    end
  end
end
