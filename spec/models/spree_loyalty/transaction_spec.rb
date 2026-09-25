RSpec.describe SpreeLoyalty::Transaction do
  it 'is valid with an account, positive points, and kind earned' do
    expect(build(:loyalty_transaction)).to be_valid
  end

  it 'rejects zero points' do
    txn = build(:loyalty_transaction, points: 0)
    expect(txn).not_to be_valid
  end

  it 'rejects a non-positive points value for an earned transaction' do
    txn = build(:loyalty_transaction, kind: described_class::EARNED, points: -5)
    expect(txn).not_to be_valid
  end

  it 'rejects a non-negative points value for a redeemed transaction' do
    txn = build(:loyalty_transaction, kind: described_class::REDEEMED, points: 5)
    expect(txn).not_to be_valid
  end

  it 'accepts a negative points value for a redeemed transaction' do
    txn = build(:loyalty_transaction, kind: described_class::REDEEMED, points: -5)
    expect(txn).to be_valid
  end

  it 'allows either sign for an adjusted transaction' do
    positive = build(:loyalty_transaction, kind: described_class::ADJUSTED, points: 5)
    negative = build(:loyalty_transaction, kind: described_class::ADJUSTED, points: -5)
    expect(positive).to be_valid
    expect(negative).to be_valid
  end

  it 'rejects an unrecognized kind' do
    txn = build(:loyalty_transaction, kind: 'bogus')
    expect(txn).not_to be_valid
  end

  describe 'one row per (source, kind) (0.1.3)' do
    let(:account) { create_account }
    let(:order) { create(:order) }

    def create_account
      SpreeLoyalty::Account.create!(user: create(:user), store: Spree::Store.default || create(:store))
    end

    it 'refuses a second earned row for the same order' do
      account.transactions.create!(points: 10, kind: 'earned', source: order)

      duplicate = account.transactions.build(points: 10, kind: 'earned', source: order)
      expect(duplicate).not_to be_valid
    end

    it 'is enforced by the database, not only the validation' do
      account.transactions.create!(points: 10, kind: 'earned', source: order)
      duplicate = account.transactions.build(points: 10, kind: 'earned', source: order)

      expect { duplicate.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end

    it 'still allows any number of manual adjustments without a source' do
      2.times { account.transactions.create!(points: 5, kind: 'adjusted', note: 'comp') }

      expect(account.transactions.adjusted.count).to eq(2)
    end
  end
end
