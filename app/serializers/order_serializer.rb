class OrderSerializer < ActiveModel::Serializer
  attributes :id, :customer_name, :customer_phone, :table_number, :status, :created_at

  has_many :order_items
end
