FactoryBot.define do
  factory :loyalty_account, class: 'SpreeLoyalty::Account' do
    user
    store
    points_balance { 0 }
    lifetime_points_earned { 0 }
  end

  factory :loyalty_transaction, class: 'SpreeLoyalty::Transaction' do
    association :account, factory: :loyalty_account
    points { 10 }
    kind { SpreeLoyalty::Transaction::EARNED }
  end
end
