module SpreeLoyalty
  # Awards loyalty points for a completed order. Guest checkouts (no
  # order.user) don't earn — loyalty requires an account, same reasoning
  # Square Loyalty itself uses (it identifies customers by phone number to
  # accrue points; an anonymous sale earns nothing there either). No
  # retroactive guest-to-account linking in this version — a guest who
  # creates an account later doesn't get past orders' points backfilled.
  #
  # Points accrue on order.item_total, not order.total — a restaurant
  # loyalty program crediting points for the DoorDash delivery fee would be
  # an unstated, arguably wrong default; this makes the choice explicit.
  class Accrual
    def self.call(...) = new.call(...)

    def call(order)
      return if order.user.blank?

      points = (order.item_total * SpreeLoyalty::Config.points_per_dollar).floor
      return unless points.positive?

      account = SpreeLoyalty::Account.find_or_create_by!(user: order.user, store: order.store)

      SpreeLoyalty::Account.transaction do
        account.transactions.create!(
          points: points,
          kind: SpreeLoyalty::Transaction::EARNED,
          source: order
        )
        account.update!(
          points_balance: account.points_balance + points,
          lifetime_points_earned: account.lifetime_points_earned + points
        )
      end

      account
    end
  end
end
