RSpec.describe SpreeLoyalty::Accrual do
  # Same after_save :update_inventory skip as spree_square's own
  # order_builder_spec — creating a line item directly on an already
  # "complete" order bypasses the checkout flow that normally builds a
  # matching shipment/inventory-unit graph first.
  around do |example|
    Spree::LineItem.skip_callback(:save, :after, :update_inventory)
    example.run
    Spree::LineItem.set_callback(:save, :after, :update_inventory)
  end

  let(:user) { create(:user) }
  let(:store) { Spree::Store.default }

  context 'with a logged-in customer' do
    let(:order) { create(:order, user: user, store: store, state: 'complete', completed_at: Time.current) }

    # A real bug found running this spec for the first time against actual
    # Postgres (not caught before now — this dummy app never existed on
    # this machine): creating a line_item via the factory directly does
    # NOT update the order's own cached item_total column — that only
    # happens through Spree's own order-update pipeline
    # (order.update_with_updater!), which the normal checkout flow
    # triggers but a direct factory create bypasses. Without this, every
    # example below silently computed Accrual off a real item_total of 0.
    #
    # The `order.reload` immediately before update_with_updater! matters —
    # confirmed live, intermittently, running this suite alongside its
    # siblings: `order` (Order#new_record? already false via `let`) can
    # already have a memoized, empty `line_items` association loaded from
    # whatever touched it during the order's own creation/validation,
    # *before* the line_item above was created — update_totals then sums
    # that stale empty association instead of querying fresh. Reloading
    # busts the association cache so update_totals sees the real row.
    before do
      create(:line_item, order: order, price: 19.99, quantity: 1)
      order.reload.update_with_updater!
    end

    it 'awards points_per_dollar points per dollar of item_total, floored' do
      account = described_class.call(order.reload)
      expect(account.points_balance).to eq(19)
      expect(account.lifetime_points_earned).to eq(19)
    end

    it 'creates an earned ledger transaction pointing at the order' do
      account = described_class.call(order.reload)
      txn = account.transactions.last
      expect(txn.kind).to eq('earned')
      expect(txn.points).to eq(19)
      expect(txn.source).to eq(order)
    end

    it 'reuses the same account across multiple orders instead of creating a new one' do
      first_account = described_class.call(order.reload)

      second_order = create(:order, user: user, store: store, state: 'complete', completed_at: Time.current)
      create(:line_item, order: second_order, price: 5.00, quantity: 1)
      second_order.reload.update_with_updater!
      second_account = described_class.call(second_order.reload)

      expect(second_account.id).to eq(first_account.id)
      expect(second_account.reload.points_balance).to eq(19 + 5)
    end

    # OI-162 #15: order.completed handled twice (a retried subscriber job, a
    # re-published event) used to award the points twice.
    it 'awards an order once, however many times it is handled' do
      described_class.call(order.reload)
      account = described_class.call(order.reload)

      expect(account.reload.points_balance).to eq(19)
      expect(account.lifetime_points_earned).to eq(19)
      expect(account.transactions.earned.count).to eq(1)
    end

    it 'leaves the balance untouched when the database refuses a duplicate earned row' do
      account = described_class.call(order.reload)
      allow_any_instance_of(ActiveRecord::Associations::CollectionProxy).to receive(:exists?).and_return(false)
      allow_any_instance_of(SpreeLoyalty::Transaction).to receive(:valid?).and_return(true)

      result = described_class.call(order.reload)

      expect(result.id).to eq(account.id)
      expect(account.reload.points_balance).to eq(19)
      expect(SpreeLoyalty::Transaction.where(source: order, kind: 'earned').count).to eq(1)
    end

    it 'earns on item_total, not the order total (delivery fees excluded)' do
      order.update_column(:additional_tax_total, 0)
      shipment = create(:shipment, order: order)
      shipment.update_column(:cost, 9.75)

      account = described_class.call(order.reload)

      expect(order.reload.item_total).to eq(19.99)
      expect(account.points_balance).to eq(19)
    end
  end

  context 'with a guest checkout (no user)' do
    let(:order) { create(:order, user: nil, email: 'guest@example.com', store: store, state: 'complete', completed_at: Time.current) }

    before { create(:line_item, order: order, price: 50.00, quantity: 1) }

    it 'does not create an account or award any points' do
      expect { described_class.call(order.reload) }.not_to change(SpreeLoyalty::Account, :count)
    end

    it 'returns nil' do
      expect(described_class.call(order.reload)).to be_nil
    end
  end
end
