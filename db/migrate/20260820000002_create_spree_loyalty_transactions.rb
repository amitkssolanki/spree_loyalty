class CreateSpreeLoyaltyTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :spree_loyalty_transactions do |t|
      t.references :account, null: false, foreign_key: { to_table: :spree_loyalty_accounts }

      # Signed — positive for an earn, negative for a redemption or a
      # manual deduction. The running Account#points_balance is a cache of
      # summing this column; this table is the real source of truth (same
      # "keep a real audit trail, don't just mutate a running total"
      # precedent as SpreeSquare::WebhookEvent/OrderMapping).
      t.integer :points, null: false

      # 'earned' | 'redeemed' | 'adjusted' — a plain string, not a Rails
      # enum backed by an integer column: this table is read directly in
      # the admin ledger view and in support queries, and a string reads
      # there without a lookup table, same rationale already used for
      # SpreeSquare::OrderMapping#last_status and
      # SpreeDoordash::DeliveryMapping#last_status.
      t.string :kind, null: false

      # Polymorphic source of the transaction — Spree::Order for a real
      # earn event, nil for a manual admin adjustment (kind: 'adjusted').
      # Redemptions ('redeemed') point at the Spree::StoreCredit they
      # granted, so the ledger and the spendable balance are directly
      # traceable to each other.
      t.references :source, polymorphic: true, null: true

      # Free-text note — populated for admin-initiated adjustments (why a
      # staff member comped points), blank for order-driven earn/redeem
      # rows where the source association already explains itself.
      t.text :note

      t.timestamps
    end

    add_index :spree_loyalty_transactions, :kind
  end
end
