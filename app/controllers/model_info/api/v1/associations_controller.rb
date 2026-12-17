# frozen_string_literal: true

module ModelInfo
  module Api
    module V1
      class AssociationsController < BaseController
        before_action :set_model
        before_action :set_parent_and_association
        before_action :set_associated_object, only: %i[show update destroy]

        def index
          render json: @parent_object.public_send(@association_name)
        end

        def show
          render json: @associated_object
        end

        def create
          associated_object = if singular_association?
                                @parent_object.public_send("build_#{@association_name}", permit_params_for(@associated_klass))
                              else
                                @parent_object.public_send(@association_name).build(permit_params_for(@associated_klass))
                              end

          if associated_object.save
            if @reflection.macro == :has_and_belongs_to_many && !@parent_object.public_send(@association_name).exists?(associated_object.id)
              @parent_object.public_send(@association_name) << associated_object
            end
            render json: associated_object, status: :created
          else
            render json: { errors: associated_object.errors.full_messages }, status: :unprocessable_entity
          end
        end

        def update
          if @associated_object.update(permit_params_for(@associated_klass))
            render json: @associated_object, status: :ok
          else
            render json: { errors: @associated_object.errors.full_messages }, status: :unprocessable_entity
          end
        end

        def destroy
          @associated_object.destroy
          head :no_content
        end

        private

        def set_parent_and_association
          @parent_object = @model.find(params[:id])
          @association_name = params[:association_name].to_sym
          @reflection = @model.reflect_on_association(@association_name)

          unless @reflection
            render json: { error: "Association '#{@association_name}' not found on #{@model}" }, status: :not_found and return
          end

          @associated_klass = if @reflection.polymorphic?
                                @parent_object.public_send(@association_name)&.class
                              else
                                @reflection.klass
                              end
        end

        def singular_association?
          %i[has_one belongs_to].include?(@reflection.macro)
        end

        def set_associated_object
          @associated_object = if singular_association?
                                 @parent_object.public_send(@association_name)
                               else
                                 @parent_object.public_send(@association_name).find(params[:association_id])
                               end
          render_not_found unless @associated_object
        end
      end
    end
  end
end
