# frozen_string_literal: true

module ModelInfo
  module Api
    module V1
      class BaseController < ActionController::API
        rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

        private

        def set_model
          @model = ModelInfo.find_model_class(params[:model_name])
          render json: { error: "Model '#{params[:model_name]}' not found" }, status: :not_found unless @model
        end

        def model_attributes_for(klass)
          except = %w[id created_at updated_at]
          klass.attribute_names.reject { |attr| except.include?(attr) }
        end

        def permit_params_for(klass)
          key = klass.model_name.param_key
          source = params[key].is_a?(ActionController::Parameters) ? params.require(key) : params
          source.permit(model_attributes_for(klass))
        end

        def render_not_found
          render json: { error: 'Record not found' }, status: :not_found
        end
      end
    end
  end
end
