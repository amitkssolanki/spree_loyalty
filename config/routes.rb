Spree::Core::Engine.add_routes do
  namespace :admin do
    resources :loyalty_accounts, only: [:index] do
      collection do
        post :adjust_points
      end
    end
    resources :loyalty_transactions, only: [:index]
  end

  # Small custom Store API surface (same "extend spree_api with just what
  # the storefront needs" pattern spree_square already uses for modifier
  # lists) — the storefront never touches SpreeLoyalty::Account/Transaction
  # directly, only through these two endpoints.
  namespace :api, defaults: { format: 'json' } do
    namespace :v3 do
      namespace :store do
        get 'loyalty_account', to: '/spree_loyalty/loyalty_account#show'
        post 'loyalty_account/redeem', to: '/spree_loyalty/loyalty_account#redeem'
      end
    end
  end
end
