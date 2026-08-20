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
end
