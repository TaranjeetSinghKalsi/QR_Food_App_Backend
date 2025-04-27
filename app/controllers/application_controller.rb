# app/controllers/application_controller.rb
class ApplicationController < ActionController::API
    def current_restaurant
      header = request.headers['Authorization']
      token = header.split(' ').last if header
      decoded = JWT.decode(token, Rails.application.secret_key_base)[0]
      @current_restaurant ||= Restaurant.find(decoded['restaurant_id'])
    rescue
      nil
    end
  
    def authorize!
      render json: { error: "Unauthorized" }, status: :unauthorized unless current_restaurant
    end
  end
  