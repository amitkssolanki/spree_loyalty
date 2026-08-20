# Registers this extension's event subscriber with Spree's event system.
#
# Spree::Subscriber's own docstring says subscribers are "automatically
# registered during Rails initialization" — that's not what actually
# happens in spree_core 5.6.1: Spree::Events.register_subscribers! only
# ever iterates the explicit Spree.subscribers array (see
# spree_core/lib/spree/events.rb), there is no Zeitwerk-descendant scan.
# Without this file, SpreeLoyalty::OrderCompletedSubscriber is a real,
# loadable class but never actually wired to the 'order.completed' event —
# spree_square and spree_doordash both hit this live before adding their
# own identical registration file; mirroring it here from the start rather
# than rediscovering the same bug a third time.
Rails.application.config.after_initialize do
  Spree.subscribers << SpreeLoyalty::OrderCompletedSubscriber
end
