module SpreeLoyalty
  class Transaction < Spree.base_class
    self.table_name = 'spree_loyalty_transactions'

    EARNED = 'earned'.freeze
    REDEEMED = 'redeemed'.freeze
    ADJUSTED = 'adjusted'.freeze
    KINDS = [EARNED, REDEEMED, ADJUSTED].freeze

    belongs_to :account, class_name: 'SpreeLoyalty::Account'
    belongs_to :source, polymorphic: true, optional: true

    validates :kind, inclusion: { in: KINDS }
    # One row per (source, kind), backed by a unique index (0.1.3). Rows
    # without a source (manual adjustments) are not constrained.
    validates :kind, uniqueness: { scope: %i[source_type source_id] }, if: :source_id?
    validates :points, numericality: { other_than: 0 }
    validate :earned_points_are_positive
    validate :redeemed_or_adjusted_points_are_negative_or_positive_appropriately

    scope :earned, -> { where(kind: EARNED) }
    scope :redeemed, -> { where(kind: REDEEMED) }
    scope :adjusted, -> { where(kind: ADJUSTED) }

    private

    def earned_points_are_positive
      return unless kind == EARNED
      return if points.to_i.positive?

      errors.add(:points, 'must be positive for an earned transaction')
    end

    # Redemptions are always a deduction (negative); manual adjustments can
    # go either way (a comp is positive, a correction can be negative), so
    # only the sign of a redemption is actually constrained here.
    def redeemed_or_adjusted_points_are_negative_or_positive_appropriately
      return unless kind == REDEEMED
      return if points.to_i.negative?

      errors.add(:points, 'must be negative for a redeemed transaction')
    end
  end
end
