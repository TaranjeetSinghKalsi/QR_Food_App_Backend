class MenuItemsController < ApplicationController
    before_action :set_restaurant
  
    def index
      render json: @restaurant.menu_items
    end
  
    def create
      item = @restaurant.menu_items.create(menu_item_params)
      render json: item
    end
  
    private
  
    def set_restaurant
      @restaurant = Restaurant.find(params[:restaurant_id])
    end
  
    def menu_item_params
      params.permit(:name, :price, :quantity)
    end
  end
  