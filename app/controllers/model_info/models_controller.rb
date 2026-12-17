module ModelInfo
  class ModelsController < ApplicationController
    before_action :model_class_and_name
    before_action :set_model_data, only: %i[show edit update destroy]

    def index
      @model_class = params[:model_class].presence || @model_array.first
      @page = params[:page] || 1
      model_klass = ModelInfo.find_model_class(@model_class)
      @model_pagination = model_klass ? model_klass.page(@page).per(10) : []
    end

    def new
      @model_data = @model_class.new
    end

    def create
      @model_data = @model_class.new(permit_params)
      if @model_data.save
        redirect_to model_show_path(model_class: @model_class, model_object_id: @model_data.id)
      else
        flash[:error] = @model_data.errors.full_messages
        redirect_back(fallback_location: root_path)
      end
    end

    def edit; end

    def show; end

    def update
      if @model_data.update(permit_params)
        redirect_to model_show_path(model_class: @model_class, model_object_id: @model_data.id)
      else
        flash[:error] = @model_data.errors.full_messages
        redirect_back(fallback_location: root_path)
      end
    end

    def destroy
      @model_data.destroy
      redirect_back(fallback_location: root_path)
    end

    private

    def permit_params
      params.require(@model_name).permit!
    end

    def model_class_and_name
      @model_class = ModelInfo.find_model_class(params[:model_class])
      @model_name = @model_class&.model_name&.param_key
    end

    def set_model_data
      return redirect_to(root_path, alert: 'Model not found') unless @model_class

      @model_data = @model_class.find(params[:model_object_id])
    end
  end
end
