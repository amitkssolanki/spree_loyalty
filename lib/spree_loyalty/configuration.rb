module SpreeLoyalty
  class Configuration < Spree::Preferences::Configuration
    # Points earned per whole dollar of an order's item_total (delivery
    # fees excluded — see Accrual for why order.item_total, not
    # order.total). 1 point per $1 is the plain, easy-to-explain default;
    # store owners tune it from here without a code change.
    preference :points_per_dollar, :integer, default: 1

    # Cents of Spree::StoreCredit granted per point redeemed. Default
    # 1 -> 100 points = $1.00, i.e. the same 1-point-per-cent-of-a-dollar
    # rate as the earn side, so "100 points" reads the same as "$1" in both
    # directions without the store owner having to do math.
    preference :point_value_cents, :integer, default: 1

    # Floor on a single redemption — prevents a $0.01 store-credit grant
    # (and the matching tiny StoreCredit row) for a 1-point redemption.
    preference :minimum_redemption_points, :integer, default: 100
  end
end
