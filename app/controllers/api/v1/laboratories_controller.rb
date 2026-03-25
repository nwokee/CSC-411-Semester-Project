module Api
  module V1
    class LaboratoriesController < BaseController
      def index
        labs = Laboratory.active.includes(:lab_tests)
        render json: labs.as_json(include: { lab_tests: { only: [ :id, :name, :loinc_code, :cpt_code, :price ] } },
                                   except: :api_key_encrypted)
      end

      def show
        lab = Laboratory.find(params[:id])
        render json: lab.as_json(
          include: { lab_tests: { only: [ :id, :name, :loinc_code, :cpt_code, :description, :price ] } },
          except: :api_key_encrypted
        )
      rescue ActiveRecord::RecordNotFound
        render_error("Laboratory not found", status: :not_found)
      end

      def create
        lab = Laboratory.new(laboratory_params)
        if lab.save
          render json: lab.as_json(except: :api_key_encrypted), status: :created
        else
          render_errors(lab.errors.full_messages)
        end
      end

      def update
        lab = Laboratory.find(params[:id])
        if lab.update(laboratory_params)
          render json: lab.as_json(except: :api_key_encrypted)
        else
          render_errors(lab.errors.full_messages)
        end
      rescue ActiveRecord::RecordNotFound
        render_error("Laboratory not found", status: :not_found)
      end

      private

      def laboratory_params
        params.require(:laboratory).permit(:name, :adapter_type, :endpoint_url,
                                           :order_format, :result_format, :api_key_encrypted, :active)
      end
    end
  end
end
