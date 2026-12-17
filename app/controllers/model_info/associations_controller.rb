module ModelInfo
  class AssociationsController < ApplicationController
    before_action :set_variables_in_session, only: [:index]
    before_action :set_instance_variables
    before_action :set_associated_model_data, only: %i[show edit update destroy]

    def new
      @associated_model_data = if singular_association?
                                 @model_data.send("build_#{@associated_model_name}")
                               else
                                 @model_data.send(@associated_model_name).build
                               end
    end

    def index
      @page = params[:page]
      @associated_model_data = @model_data.send(@associated_model_name)
      @associated_model_pagination = if singular_association?
                                       1
                                     else
                                       @associated_model_data.page(params[:page]).per(10)
                                     end
    end

    def create
      @associated_model_data = if singular_association?
                                 @model_data.send("build_#{@associated_model_name}", permit_params)
                               else
                                 @model_data.send(@associated_model_name).build(permit_params)
                               end

      if @associated_model_data.save
        if @macro == 'has_and_belongs_to_many' && !@model_data.send(@associated_model_name).exists?(@associated_model_data.id)
          @model_data.send(@associated_model_name) << @associated_model_data
        end
        redirect_to association_show_path(associated_model_object_id: @associated_model_data.id)
      else
        flash[:error] = @associated_model_data.errors.full_messages
        redirect_back(fallback_location: root_path)
      end
    end

    def show; end

    def edit; end

    def update
      if @associated_model_data.update(permit_params)
        redirect_to association_show_path(associated_model_object_id: params[:associated_model_object_id])
      else
        flash[:error] = @associated_model_data.errors.full_messages
        redirect_back(fallback_location: root_path)
      end
    end

    def destroy
      @associated_model_data.destroy
      redirect_back(fallback_location: root_path)
    end

    private

    def set_variables_in_session
      session['param_set'] = {
        'model_class' => params[:model_class],
        'model_object_id' => params[:model_object_id],
        'associated_model_class' => params[:associated_model_class],
        'associated_model_name' => params[:associated_model_name],
        'macro' => params[:macro]
      }
    end

    def set_instance_variables
      param_set = (session['param_set'] || {}).with_indifferent_access
      model_class_name = params[:model_class].presence || param_set[:model_class]
      associated_class_name = params[:associated_model_class].presence || param_set[:associated_model_class]

      @model_class = ModelInfo.find_model_class(model_class_name)
      @model_object_id = params[:model_object_id].presence || param_set[:model_object_id]
      @associated_model_name = params[:associated_model_name].presence || param_set[:associated_model_name]

      unless @model_class && @model_object_id && @associated_model_name
        redirect_to root_path, alert: 'Missing association parameters' and return
      end

      @model_name = @model_class.model_name.param_key
      @model_data = @model_class.find(@model_object_id)
      reflection = @model_class.reflect_on_association(@associated_model_name.to_sym)
      @macro = params[:macro].presence || param_set[:macro].presence || reflection&.macro.to_s
      @associated_model_class = ModelInfo.find_model_class(associated_class_name) ||
                                (reflection&.polymorphic? ? @model_data.public_send(@associated_model_name)&.class : reflection&.klass)

      unless @associated_model_class
        redirect_to root_path, alert: 'Associated model not found' and return
      end
    end

    def singular_association?
      %w[has_one belongs_to].include?(@macro)
    end

    def set_associated_model_data
      @associated_model_data = @associated_model_class.find(params[:associated_model_object_id])
    end

    def permit_params
      params.require(@associated_model_class.model_name.param_key).permit!
    end
  end
end
