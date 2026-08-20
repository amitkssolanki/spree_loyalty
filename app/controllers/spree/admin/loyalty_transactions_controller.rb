module Spree
  module Admin
    # Read-only ledger view — the audit trail behind every account's
    # balance. No create/edit/destroy (config/routes.rb: only: [:index]);
    # adjustments are made via LoyaltyAccountsController#adjust_points,
    # which itself only ever creates rows here, never edits or removes one.
    class LoyaltyTransactionsController < ResourceController
      def model_class
        SpreeLoyalty::Transaction
      end
    end
  end
end
