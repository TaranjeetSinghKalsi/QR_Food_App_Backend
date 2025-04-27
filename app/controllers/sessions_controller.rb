# app/controllers/sessions_controller.rb
class SessionsController < ApplicationController
    def create
      restaurant = Restaurant.find_by(email: params[:email])
      if restaurant&.authenticate(params[:password])
        session[:restaurant_id] = restaurant.id
        render json: { id: restaurant.id, name: restaurant.name }, status: :ok
      else
        render json: { error: 'Invalid email or password' }, status: :unauthorized
      end
    end
  
    def destroy
      session[:restaurant_id] = nil
      head :no_content
    end
  end
  