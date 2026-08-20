require 'spree'
require 'spree_loyalty/engine'
require 'spree_loyalty/version'
require 'spree_loyalty/configuration'

module SpreeLoyalty
  mattr_accessor :queue

  def self.queue
    @@queue ||= Spree.queues.default
  end
end
