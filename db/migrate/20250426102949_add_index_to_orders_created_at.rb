class AddIndexToOrdersCreatedAt < ActiveRecord::Migration[8.0]
  def change
    add_index :orders, :created_at
  end
end
