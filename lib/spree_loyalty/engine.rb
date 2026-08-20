module SpreeLoyalty
  class Engine < Rails::Engine
    require 'spree/core'
    isolate_namespace Spree
    engine_name 'spree_loyalty'

    config.generators do |g|
      g.test_framework :rspec
    end

    initializer 'spree_loyalty.environment', before: :load_config_initializers do |_app|
      SpreeLoyalty::Config = SpreeLoyalty::Configuration.new
    end

    # No external API, no encrypted credentials — unlike spree_square/
    # spree_doordash this extension never talks outbound, so it has no
    # equivalent of their ACTIVE_RECORD_ENCRYPTION_* initializer to run
    # before Active Record's own encryption-configuration initializer.

    # Force-loads decorator files the same way spree_square/spree_doordash's
    # engines do — Zeitwerk's lazy autoloading never triggers a decorator
    # file's `prepend` line on its own (nothing references the exact
    # `Spree::XyzDecorator` constant name), so each engine has to eager-load
    # its own app/ tree explicitly. See spree_square/lib/spree_square/engine.rb
    # for the full rationale.
    def self.activate
      Dir.glob(File.join(File.dirname(__FILE__), '../../app/**/*_decorator*.rb')) do |c|
        Rails.application.config.cache_classes ? require(c) : load(c)
      end
    end

    config.to_prepare(&method(:activate).to_proc)
  end
end
