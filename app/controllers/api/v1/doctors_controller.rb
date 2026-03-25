module Api
  module V1
    class DoctorsController < BaseController
      def index
        doctors = Doctor.all.select(:id, :name, :npi, :email, :specialty, :created_at)
        render json: doctors
      end

      def show
        doctor = Doctor.find(params[:id])
        render json: doctor.as_json(except: :password_digest)
      rescue ActiveRecord::RecordNotFound
        render_error("Doctor not found", status: :not_found)
      end

      def create
        doctor = Doctor.new(doctor_params)
        if doctor.save
          render json: doctor.as_json(except: :password_digest), status: :created
        else
          render_errors(doctor.errors.full_messages)
        end
      end

      private

      def doctor_params
        params.require(:doctor).permit(:name, :npi, :email, :specialty, :password, :password_confirmation)
      end
    end
  end
end
