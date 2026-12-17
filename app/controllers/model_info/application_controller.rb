module ModelInfo
  class ApplicationController < ActionController::Base
    protect_from_forgery with: :exception

    before_action :models_tab

    private

    def models_tab
      @model_array = ModelInfo.available_models
    end
  end
end
