module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_request!

      attr_reader :current_doctor

      private

      def authenticate_request!
        token   = extract_token
        decoded = token ? Auth::JwtService.decode(token) : nil
        if decoded
          @current_doctor = Doctor.find_by(id: decoded[:doctor_id])
        end
        render_error("Unauthorized", status: :unauthorized) unless @current_doctor
      end

      def extract_token
        header = request.headers["Authorization"]
        header&.split(" ")&.last
      end

      def require_admin!
        render_error("Forbidden: admin access required", status: :forbidden) unless current_doctor&.admin?
      end

      def log_audit(action:, resource:, metadata: {})
        AuditLog.create!(
          doctor:        current_doctor,
          action:        action,
          resource_type: resource.class.name,
          resource_id:   resource.id,
          metadata:      metadata
        )
      end

      def render_error(message, status: :unprocessable_entity)
        render json: { error: message }, status: status
      end

      def render_errors(messages, status: :unprocessable_entity)
        render json: { errors: messages }, status: status
      end
    end
  end
end
