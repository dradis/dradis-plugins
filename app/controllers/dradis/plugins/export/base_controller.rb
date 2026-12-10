module Dradis
  module Plugins
    module Export
      class BaseController < Rails.application.config.dradis.base_export_controller_class_name.to_s.constantize
        include Exportable
        include ProjectScoped
        include UsageTracking if defined?(Dradis::Pro)

        # The file type recorded with file.downloaded. Exporters that send
        # something other than a report set their own.
        class_attribute :download_type, default: :report

        after_action :track_export, only: [:create], if: -> { defined?(Dradis::Pro) }
        after_action :track_sent_file, if: -> { defined?(Dradis::Pro) && @sent_file }

        protected

        def export_params
          params.permit(:project_id, :scope, :template)
        end

        private

        def send_data(data, options = {})
          super
          @sent_file = { filename: options[:filename], size: data.bytesize }
        end

        def send_file(path, options = {})
          super
          @sent_file = { filename: options[:filename] || File.basename(path), size: File.size(path) }
        end

        def set_exporter
          @exporter = "#{self.class.to_s.deconstantize}::Engine".constantize.plugin_name.to_s
        end

        def track_sent_file
          track_download(**@sent_file, type: download_type)
        end
      end
    end
  end
end
