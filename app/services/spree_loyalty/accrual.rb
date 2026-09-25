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

      account = find_or_create_account(order)

      # Idempotent (0.1.3, OI-162 #15). order.completed can be handled more
      # than once (a subscriber job retried after a partial write, a
      # re-published event), and each run used to award the points again.
      # Under the account's row lock, an order that already earned is a
      # no-op; the unique (source, kind) index is the backstop if two runs
      # ever get past the check together, and the loser's whole transaction
      # (ledger row and balance) rolls back.
      SpreeLoyalty::Account.transaction do
        account.lock!
        next if account.transactions.exists?(kind: SpreeLoyalty::Transaction::EARNED, source: order)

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
    rescue ActiveRecord::RecordNotUnique
      account&.reload
    end

    private

    # The unique (user, store) index already makes a duplicate account
    # impossible; a concurrent first order for the same customer lost the
    # race to create it, so the row exists now.
    def find_or_create_account(order)
      SpreeLoyalty::Account.find_or_create_by!(user: order.user, store: order.store)
    rescue ActiveRecord::RecordNotUnique
      SpreeLoyalty::Account.find_by!(user: order.user, store: order.store)
    end
  end
end
