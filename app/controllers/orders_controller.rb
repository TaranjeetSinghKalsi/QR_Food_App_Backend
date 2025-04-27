class OrdersController < ApplicationController
  before_action :set_restaurant

    def create
      Rails.logger.info "Incoming Order Params: #{params.inspect}"
      order = Order.create(order_params)
      if order.persisted?
        OrdersChannel.broadcast_to("restaurant_#{order.restaurant_id}", {
          order: ActiveModelSerializers::SerializableResource.new(order).as_json
        })
        render json: order.as_json(
          only: [:id, :customer_name, :customer_phone, :table_number, :restaurant_id, :status, :created_at],
          include: {
            order_items: {
              only: [:id, :name, :price, :quantity]
            }
          }
        ), status: :created
      else
        render json: { error: order.errors.full_messages }, status: :unprocessable_entity
      end
    end
    
    def index
      filters = params.slice(:status, :range)
      # Apply date range and status filters based on user input
      orders = @restaurant.orders.includes(:order_items)
                           .filter_by(filters)
                           .order(created_at: :desc)
    Rails.logger.info "Found Orders Count: #{orders.count}"
  Rails.logger.info "First Order (if any): #{orders.first.inspect}"
      # Pagination
      page = params[:page].to_i > 0 ? params[:page].to_i : 1
      per_page = params[:per_page].to_i > 0 ? params[:per_page].to_i : 25
      paginated_orders = orders.offset((page - 1) * per_page).limit(per_page)
    
      render json: {
        orders: paginated_orders.as_json(
          only: [:id, :customer_name, :customer_phone, :table_number, :restaurant_id, :status, :created_at],
          include: { order_items: { only: [:id, :name, :price, :quantity] } }
        ),
        total_count: orders.count # Optimized to count only filtered orders!
      }
    end

    def update
      order = Order.find(params[:id])
      if order.update(status: params[:status])
        render json: { message: 'Order status updated successfully' }
      else
        render json: { error: 'Failed to update order' }, status: :unprocessable_entity
      end
    end
  
    private
  
    def order_params
      params.permit(:customer_name, :customer_phone, :table_number, :restaurant_id,
                    items: [:name, :price, :quantity]).tap do |p|
        p[:order_items_attributes] = p.delete(:items)
      end
    end

    def filters_params
      params.permit(:status, :range, :page, :all)
    end

    def set_restaurant
      @restaurant = Restaurant.find(params[:restaurant_id])
    end
  end
  