class RestaurantsController < ApplicationController
    def create
      restaurant = Restaurant.create(restaurant_params)
      if restaurant.save
        render json: { token: jwt_token(restaurant.id), restaurant_id: restaurant.id }
      else
        render json: { errors: restaurant.errors.full_messages }, status: :unprocessable_entity
      end
    end
  
    def login
      restaurant = Restaurant.find_by(email: params[:email])
      if restaurant&.authenticate(params[:password])
        render json: { token: jwt_token(restaurant.id), restaurant_id: restaurant.id }
      else
        render json: { error: 'Invalid credentials' }, status: :unauthorized
      end
    end
  
    private
  
    def restaurant_params
      params.permit(:name, :email, :password)
    end
  
    def jwt_token(id)
      JWT.encode({ restaurant_id: id }, Rails.application.secret_key_base)
    end
  end
  