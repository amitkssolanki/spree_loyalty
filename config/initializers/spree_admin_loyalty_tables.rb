Rails.application.config.after_initialize do
  # new_resource: false — read-only support/diagnostic tables (no
  # `:new`/`:create` route; only: [:index] in config/routes.rb). Without
  # this the empty-state partial builds a `new_object_url` link
  # unconditionally and 500s the moment the table is ever empty — the exact
  # bug spree_square and spree_doordash each hit live on their first real
  # Postgres run and fixed in their own spree_admin_*_tables.rb. Copying
  # their already-fixed pattern here instead of rediscovering it a third
  # time.
  Spree.admin.tables.register(:loyalty_accounts, model_class: SpreeLoyalty::Account,
                                                   search_param: :user_email_cont, new_resource: false)

  Spree.admin.tables.loyalty_accounts.add :id,
    label: :id,
    type: :string,
    sortable: true,
    filterable: false,
    default: true,
    position: 5

  Spree.admin.tables.loyalty_accounts.add :user_email,
    label: :customer,
    type: :string,
    sortable: false,
    filterable: false,
    default: true,
    position: 10,
    method: ->(account) { account.user&.email }

  Spree.admin.tables.loyalty_accounts.add :points_balance,
    label: :points_balance,
    type: :string,
    sortable: true,
    filterable: false,
    default: true,
    position: 20

  Spree.admin.tables.loyalty_accounts.add :lifetime_points_earned,
    label: :lifetime_points_earned,
    type: :string,
    sortable: true,
    filterable: false,
    default: true,
    position: 30

  Spree.admin.tables.loyalty_accounts.add :created_at,
    label: :member_since,
    type: :datetime,
    sortable: true,
    filterable: false,
    default: true,
    position: 40

  Spree.admin.tables.register(:loyalty_transactions, model_class: SpreeLoyalty::Transaction,
                                                       search_param: :kind_cont, new_resource: false)

  Spree.admin.tables.loyalty_transactions.add :account_id,
    label: :account_id,
    type: :string,
    sortable: true,
    filterable: true,
    default: true,
    position: 10

  Spree.admin.tables.loyalty_transactions.add :kind,
    label: :kind,
    type: :string,
    sortable: true,
    filterable: true,
    default: true,
    position: 20

  Spree.admin.tables.loyalty_transactions.add :points,
    label: :points,
    type: :string,
    sortable: true,
    filterable: false,
    default: true,
    position: 30

  Spree.admin.tables.loyalty_transactions.add :note,
    label: :note,
    type: :string,
    sortable: false,
    filterable: false,
    default: true,
    position: 40

  Spree.admin.tables.loyalty_transactions.add :created_at,
    label: :created_at,
    type: :datetime,
    sortable: true,
    filterable: false,
    default: true,
    position: 50
end
