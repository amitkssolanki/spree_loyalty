class CreateSpreeLoyaltyAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :spree_loyalty_accounts do |t|
      t.references :user, null: false, foreign_key: { to_table: Spree.user_class.table_name }
      t.references :store, null: false, foreign_key: { to_table: :spree_stores }

      t.integer :points_balance, null: false, default: 0
      t.integer :lifetime_points_earned, null: false, default: 0

      t.timestamps
    end

    # One account per user per store — accrual/redemption both
    # find_or_create_by! on [user, store], so this is the constraint that
    # actually keeps that safe under concurrent requests.
    add_index :spree_loyalty_accounts, %i[user_id store_id], unique: true
  end
end
