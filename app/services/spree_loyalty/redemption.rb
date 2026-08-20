module SpreeLoyalty
  # Converts points into a real Spree::StoreCredit grant, spendable
  # immediately through the store's existing Store Credit payment method —
  # deliberately no bespoke discount/coupon engine. Returns the created
  # Spree::StoreCredit on success; raises SpreeLoyalty::Redemption::Error
  # (with a message meant to be shown to the customer) on failure.
  class Redemption
    class Error < StandardError; end

    # Lazily created once per store on first redemption, not seeded — a
    # store that never runs loyalty never gets an unused category cluttering
    # its Store Credit admin.
    CATEGORY_NAME = 'Loyalty Rewards'.freeze

    def self.call(...) = new.call(...)

    def call(account:, points:)
      points = points.to_i
      validate!(account, points)

      dollars = points_to_dollars(points)

      SpreeLoyalty::Account.transaction do
        store_credit = Spree::StoreCredit.create!(
          user: account.user,
          store: account.store,
          amount: dollars,
          currency: account.store.default_currency,
          category: loyalty_category,
          memo: "Redeemed #{points} loyalty points"
        )
        account.transactions.create!(
          points: -points,
          kind: SpreeLoyalty::Transaction::REDEEMED,
          source: store_credit
        )
        account.update!(points_balance: account.points_balance - points)

        store_credit
      end
    end

    private

    def validate!(account, points)
      minimum = SpreeLoyalty::Config.minimum_redemption_points

      raise Error, 'Enter a number of points to redeem' unless points.positive?
      raise Error, "You need at least #{minimum} points to redeem" if points < minimum
      raise Error, "You only have #{account.points_balance} points" if points > account.points_balance
    end

    def points_to_dollars(points)
      (points * SpreeLoyalty::Config.point_value_cents) / 100.0
    end

    def loyalty_category
      Spree::StoreCreditCategory.find_or_create_by!(name: CATEGORY_NAME)
    end
  end
end
