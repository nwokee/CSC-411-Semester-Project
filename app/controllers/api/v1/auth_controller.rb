module Api
  module V1
    class AuthController < ApplicationController
      def login
        doctor = Doctor.find_by(email: params[:email])
        if doctor&.authenticate(params[:password])
          token = Auth::JwtService.encode(doctor_id: doctor.id, role: doctor.role)
          AuditLog.create!(
            doctor:        doctor,
            action:        "login",
            resource_type: "Doctor",
            resource_id:   doctor.id,
            metadata:      { ip: request.remote_ip }
          )
          render json: {
            token:  token,
            doctor: doctor.as_json(only: [ :id, :name, :email, :npi, :specialty, :role ])
          }
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end
    end
  end
end
