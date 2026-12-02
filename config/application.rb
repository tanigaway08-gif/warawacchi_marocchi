require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module WarawacchiMarocchi
  class Application < Rails::Application
    config.load_defaults 8.1

    config.autoload_lib(ignore: %w[assets tasks])

    # タイムゾーンを日本時間（JST）に統一
    config.time_zone = "Tokyo"
    config.active_record.default_timezone = :local

    # デフォルト言語を日本語に設定
    config.i18n.default_locale = :ja
  end
end