module SpreeLoyalty
  class Account < Spree.base_class
    self.table_name = 'spree_loyalty_accounts'

    belongs_to :user, class_name: "::#{Spree.user_class}"
    belongs_to :store, class_name: 'Spree::Store'

    has_many :transactions, class_name: 'SpreeLoyalty::Transaction', foreign_key: :account_id, dependent: :destroy

    validates :user_id, uniqueness: { scope: :store_id }
    validates :points_balance, :lifetime_points_earned, numericality: { greater_than_or_equal_to: 0 }
  end
end
