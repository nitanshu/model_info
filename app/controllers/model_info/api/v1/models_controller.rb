# frozen_string_literal: true

module ModelInfo
  module Api
    module V1
      class ModelsController < BaseController
        before_action :set_model
        before_action :find_model_object, only: %i[show update destroy]

        def index
          render json: @model.all
        end

        def show
          render json: @model_object
        end

        def create
          model_object = @model.new(permit_params_for(@model))
          if model_object.save
            render json: model_object, status: :created
          else
            render json: { errors: model_object.errors.full_messages }, status: :unprocessable_entity
          end
        end

        def update
          if @model_object.update(permit_params_for(@model))
            render json: @model_object, status: :ok
          else
            render json: { errors: @model_object.errors.full_messages }, status: :unprocessable_entity
          end
        end

        def destroy
          @model_object.destroy
          head :no_content
        end

        private

        def find_model_object
          @model_object = @model.find(params[:id])
        end
      end
    end
  end
end
