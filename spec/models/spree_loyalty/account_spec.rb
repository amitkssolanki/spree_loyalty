RSpec.describe SpreeLoyalty::Account do
  it 'is valid with a user, store, and default balances' do
    expect(build(:loyalty_account)).to be_valid
  end

  it 'is unique per user per store' do
    account = create(:loyalty_account)
    dup = build(:loyalty_account, user: account.user, store: account.store)
    expect(dup).not_to be_valid
  end

  it 'allows the same user to have an account in a different store' do
    account = create(:loyalty_account)
    other_store = create(:store)
    dup = build(:loyalty_account, user: account.user, store: other_store)
    expect(dup).to be_valid
  end

  it 'rejects a negative points_balance' do
    account = build(:loyalty_account, points_balance: -1)
    expect(account).not_to be_valid
  end
end
