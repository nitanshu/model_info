require 'kaminari'
require 'csv'
module ModelInfo
  class Engine < ::Rails::Engine
    isolate_namespace ModelInfo

    initializer 'model_info.assets', before: :load_config_initializers do |app|
      if app.config.respond_to?(:assets) && app.config.assets.present?
        app.config.assets.precompile += %w[model_info/application.js model_info/application.css]
      end
    end

    initializer 'model_info.routes', after: :add_routing_paths do |app|
      app.routes.append do
        mount ModelInfo::Engine, at: '/model_info' unless has_named_route?(:model_info)
      end
    end
  end
end
