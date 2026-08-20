Rails.application.config.after_initialize do
  # Positions 73-74 — right after spree_menu_chat's own entries (71-72), so
  # every extension's nav items sit together without colliding. (spree_square:
  # 65-67, spree_doordash: 68-70, spree_menu_chat: 71-72.)
  Spree.admin.navigation.sidebar.add :loyalty_accounts,
    label: 'Loyalty Accounts',
    url: :admin_loyalty_accounts_path,
    icon: 'award',
    position: 73,
    active: -> { controller_name == 'loyalty_accounts' },
    if: -> { can?(:manage, SpreeLoyalty::Account) }

  Spree.admin.navigation.sidebar.add :loyalty_transactions,
    label: 'Loyalty Transactions',
    url: :admin_loyalty_transactions_path,
    icon: 'list-details',
    position: 74,
    active: -> { controller_name == 'loyalty_transactions' },
    if: -> { can?(:manage, SpreeLoyalty::Transaction) }
end
