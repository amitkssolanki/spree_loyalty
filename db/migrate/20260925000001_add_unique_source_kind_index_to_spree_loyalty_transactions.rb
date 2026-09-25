class AddUniqueSourceKindIndexToSpreeLoyaltyTransactions < ActiveRecord::Migration[8.1]
  # One ledger row per (source, kind): an order earns once, a store credit is
  # redeemed once (0.1.3, OI-162 #15). Manual adjustments have no source, and
  # NULLs never collide in a unique index, so any number of them stay allowed.
  #
  # Checked before it is added, and never guessed around: if the table already
  # holds a duplicate, the migration stops with the rows to look at rather
  # than failing half-way on the index, and it deletes nothing. Verified
  # read-only on both production databases before release (2026-09-25):
  # 0 loyalty transactions, 0 duplicates.
  INDEX_NAME = 'index_spree_loyalty_transactions_on_source_and_kind'.freeze

  def up
    return if index_exists?(:spree_loyalty_transactions, %i[source_type source_id kind], name: INDEX_NAME)

    duplicates = select_rows(<<~SQL.squish)
      SELECT source_type, source_id, kind, COUNT(*) FROM spree_loyalty_transactions
      WHERE source_id IS NOT NULL GROUP BY source_type, source_id, kind HAVING COUNT(*) > 1
    SQL
    if duplicates.any?
      raise "ABORTED: spree_loyalty_transactions holds #{duplicates.size} duplicated (source, kind) group(s), " \
            "e.g. #{duplicates.first(5).inspect}. Nothing was changed. Reconcile them by hand (a double-awarded " \
            'order needs its extra earned row reversed and the account balance corrected), then re-run.'
    end

    add_index :spree_loyalty_transactions, %i[source_type source_id kind], unique: true, name: INDEX_NAME
  end

  def down
    remove_index :spree_loyalty_transactions, name: INDEX_NAME, if_exists: true
  end
end
