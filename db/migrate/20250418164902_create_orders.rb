class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.string :customer_name
      t.string :customer_phone
      t.string :table_number
      t.references :restaurant, null: false, foreign_key: true

      t.timestamps
    end
  end
end
