require 'model_info/engine'

module ModelInfo
  EXCLUDED_MODEL_PREFIXES = %w[
    ActiveRecord::
    ActiveStorage::
    ActionText::
    ActionMailbox::
  ].freeze

  def self.available_models
    Rails.application.eager_load! unless Rails.application.config.eager_load

    ActiveRecord::Base.descendants.filter_map do |model|
      name = model.name
      next if name.blank?
      next if model.abstract_class?
      next if EXCLUDED_MODEL_PREFIXES.any? { |prefix| name.start_with?(prefix) }
      next if name.split('::').last.start_with?('HABTM_')
      next unless model.table_exists?

      name
    end.uniq.sort
  rescue ActiveRecord::NoDatabaseError, ActiveRecord::StatementInvalid, ActiveRecord::ConnectionNotEstablished
    []
  end

  def self.find_model_class(name)
    return nil if name.blank?

    models = available_models
    matched = models.find { |m| m == name || m.underscore == name.underscore || m.tableize == name.downcase || m.pluralize.downcase == name.downcase }
    matched&.safe_constantize
  end
end
