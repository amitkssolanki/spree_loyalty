module SpreeLoyalty
  # Events & Subscribers is the preferred pattern for this kind of side
  # effect (per this app's own CLAUDE.md conventions) — react to
  # order.completed without touching Spree::Order itself. Mirrors
  # SpreeSquare::OrderCompletedSubscriber / SpreeDoordash's own subscriber
  # shape exactly; fully independent of both — Spree's Events system fires
  # every subscriber for the same event, confirmed live this session
  # watching all three fire for the same real order.
  class OrderCompletedSubscriber < Spree::Subscriber
    subscribes_to 'order.completed'

    def handle(event)
      order = Spree::Order.find_by_prefix_id(event.payload['id'])
      return unless order

      SpreeLoyalty::Accrual.call(order)
    end
  end
end
