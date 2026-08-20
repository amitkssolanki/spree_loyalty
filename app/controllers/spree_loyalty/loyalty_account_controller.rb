module SpreeLoyalty
  # Small custom Store API surface (mirrors Spree::Api::V3::Store::WishlistsController's
  # own require_authentication!/current_user shape — a loyalty account is a
  # user-scoped resource the same way a wishlist is). The storefront never
  # touches SpreeLoyalty::Account/Transaction directly, only through these
  # two actions.
  class LoyaltyAccountController < Spree::Api::V3::Store::BaseController
    prepend_before_action :require_authentication!

    # GET /api/v3/store/loyalty_account
    def show
      account = find_or_initialize_account
      render json: account_json(account)
    end

    # POST /api/v3/store/loyalty_account/redeem
    def redeem
      account = find_or_initialize_account
      account.save! if account.new_record?

      store_credit = SpreeLoyalty::Redemption.call(account: account, points: params[:points])
      render json: account_json(account.reload).merge(
        store_credit: { amount: store_credit.amount, currency: store_credit.currency }
      )
    rescue SpreeLoyalty::Redemption::Error => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    private

    def find_or_initialize_account
      SpreeLoyalty::Account.find_or_initialize_by(user: current_user, store: current_store)
    end

    def account_json(account)
      {
        points_balance: account.points_balance,
        lifetime_points_earned: account.lifetime_points_earned,
        minimum_redemption_points: SpreeLoyalty::Config.minimum_redemption_points,
        point_value_cents: SpreeLoyalty::Config.point_value_cents,
        points_per_dollar: SpreeLoyalty::Config.points_per_dollar
      }
    end
  end
end
