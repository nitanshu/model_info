module ModelInfo
  class DownloadsController < ApplicationController
    before_action :set_model_instance
    before_action :fetch_data

    def download_csv
      csv_string = CSV.generate do |csv|
        csv << @model_class.column_names
        Array(@model_data).each do |model|
          csv.add_row model.attributes.values
        end
      end
      send_data csv_string,
                type: 'text/csv; charset=utf-8; header=present',
                disposition: "attachment; filename=#{@model_name}-#{DateTime.now}.csv"
    end

    def download_json
      send_data @model_data.to_json,
                type: 'application/json; charset=utf-8',
                disposition: "attachment; filename=#{@model_name}-#{DateTime.now}.json"
    end

    def download_xml
      xml_payload = if @model_data.respond_to?(:map)
                      @model_data.map(&:attributes).to_xml(root: @model_name.pluralize)
                    else
                      (@model_data&.attributes || {}).to_xml(root: @model_name)
                    end
      send_data xml_payload,
                type: 'application/xml; charset=utf-8',
                disposition: "attachment; filename=#{@model_name}-#{DateTime.now}.xml"
    end

    private

    def set_model_instance
      @model_class = ModelInfo.find_model_class(params[:model_class])
      return redirect_to(root_path, alert: 'Model not found') unless @model_class

      @model_name = @model_class.model_name.param_key
    end

    def fetch_data
      if params[:associated_model_name].present?
        @model_data = @model_class.find(params[:model_object_id]).send(params[:associated_model_name])
      else
        @model_data = @model_class.all
      end
    end
  end
end
