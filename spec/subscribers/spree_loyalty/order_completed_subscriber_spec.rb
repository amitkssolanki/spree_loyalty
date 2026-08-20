RSpec.describe SpreeLoyalty::OrderCompletedSubscriber do
  describe 'registration' do
    # Same real bug spree_square/spree_doordash each hit before adding this
    # exact check — Spree::Events.register_subscribers! only ever iterates
    # the explicit Spree.subscribers array, so a subscriber class existing
    # and being correct in isolation doesn't mean it's actually wired to
    # real order.completed events without config/initializers/spree.rb.
    it 'is registered with Spree so it actually receives real order.completed events' do
      expect(Spree.subscribers).to include(described_class)
    end
  end

  describe '.call' do
    around do |example|
      Spree::LineItem.skip_callback(:save, :after, :update_inventory)
      example.run
      Spree::LineItem.set_callback(:save, :after, :update_inventory)
    end

    it 'awards points for a real logged-in order' do
      user = create(:user)
      order = create(:order, user: user, state: 'complete', completed_at: Time.current)
      create(:line_item, order: order, price: 10.00, quantity: 1)
      # Same real bug as accrual_spec.rb: a factory-created line_item
      # doesn't update the order's own cached item_total without both the
      # reload (busts a possibly-stale, already-memoized empty line_items
      # association) and update_with_updater! (persists the recomputed
      # total) — see that file's own comment for the full story.
      order.reload.update_with_updater!

      event = Spree::Event.new(name: 'order.completed', payload: { 'id' => order.to_param })

      expect { described_class.call(event) }
        .to change(SpreeLoyalty::Account, :count).by(1)

      expect(SpreeLoyalty::Account.find_by(user: user).points_balance).to eq(10)
    end

    it 'is a safe no-op when the payload id does not resolve to a real order' do
      event = Spree::Event.new(name: 'order.completed', payload: { 'id' => 'or_doesnotexist' })

      expect { described_class.call(event) }.not_to raise_error
    end
  end
end
