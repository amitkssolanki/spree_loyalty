RSpec.describe SpreeLoyalty::Redemption do
  let(:account) { create(:loyalty_account, points_balance: 250) }

  it 'creates a Spree::StoreCredit for the account holder worth points * point_value_cents' do
    store_credit = described_class.call(account: account, points: 200)

    expect(store_credit).to be_a(Spree::StoreCredit)
    expect(store_credit.user).to eq(account.user)
    expect(store_credit.store).to eq(account.store)
    expect(store_credit.amount).to eq(2.0)
    expect(store_credit.category.name).to eq('Loyalty Rewards')
  end

  it 'creates a redeemed ledger transaction pointing at the store credit' do
    store_credit = described_class.call(account: account, points: 200)

    txn = account.transactions.where(kind: 'redeemed').last
    expect(txn.points).to eq(-200)
    expect(txn.source).to eq(store_credit)
  end

  it 'decrements the account balance' do
    described_class.call(account: account, points: 200)
    expect(account.reload.points_balance).to eq(50)
  end

  it 'does not change lifetime_points_earned' do
    expect { described_class.call(account: account, points: 200) }
      .not_to change { account.reload.lifetime_points_earned }
  end

  it 'rejects a redemption below the minimum' do
    expect { described_class.call(account: account, points: 10) }
      .to raise_error(described_class::Error, /at least/)
  end

  it 'rejects a redemption exceeding the balance' do
    expect { described_class.call(account: account, points: 10_000) }
      .to raise_error(described_class::Error, /only have/)
  end

  it 'rejects zero or negative points' do
    expect { described_class.call(account: account, points: 0) }
      .to raise_error(described_class::Error)
  end

  it 'does not mutate the balance when the redemption is rejected' do
    expect do
      begin
        described_class.call(account: account, points: 10_000)
      rescue described_class::Error
        nil
      end
    end.not_to change { account.reload.points_balance }
  end
end
