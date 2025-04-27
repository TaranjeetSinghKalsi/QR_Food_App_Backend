class OrdersChannel < ApplicationCable::Channel
  def subscribed
    stream_for "restaurant_#{params[:restaurant_id]}"
  end
end
